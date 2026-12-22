// "Download my data" and "Delete my data everywhere" for one account, as My
// prayer on the web and the app's Settings offer them. One site per
// transaction; the account itself goes last, unless it is still in use.
import { withOrg, withPerson } from '@prayertools/shared/db/scope'
import { appNotifySites } from '@prayertools/shared/notify-requests'
import { detachSubscription, personData } from '@prayertools/shared/subscriptions'
import { deleteChannelIfUnused, withdrawNewsForRemoval } from '@prayertools/shared/crm'
import { accountById, accountUse, deleteAccountOnRequest, type AccountKeptReason } from '@prayertools/shared/accounts'
import { useDb } from './db'
import { accountSiteIds, personSubscriptions } from './my'
import { withdrawNewsForAccountRemoval } from './staff'

// Everything the person's account holds, across every site.
export async function accountExport(userId: string) {
  const person = await useDb().selectFrom('users').select(['email', 'display_name', 'created']).where('id', '=', userId).executeTakeFirst()
  const sites = []
  for (const s of await personSubscriptions(userId)) {
    const org = await useDb().selectFrom('orgs').select(['name', 'slug']).where('id', '=', s.org_id).executeTakeFirst()
    sites.push({ site: org?.name ?? null, ...(await withOrg(useDb(), s.org_id, tx => personData(tx, s.id))) })
  }
  const notify = []
  for (const orgId of await withPerson(useDb(), userId, tx => appNotifySites(tx, userId))) {
    notify.push(...await withOrg(useDb(), orgId, tx => tx
      .selectFrom('pt_app_notify_request as a')
      .innerJoin('pt_campaign as k', 'k.id', 'a.campaign_id')
      .select(['k.name as campaign', 'a.created_at as asked', 'a.notified_at as told'])
      .where('a.user_id', '=', userId)
      .execute()))
  }
  const reports = await useDb()
    .selectFrom('pt_site_report as r')
    .innerJoin('orgs as o', 'o.id', 'r.org_id')
    .select(['o.name as site', 'r.reason', 'r.details', 'r.reporter_email as email', 'r.created_at as sent'])
    .where('r.user_id', '=', userId)
    .execute()
  return { email: person?.email ?? null, name: person?.display_name || null, since: person?.created ?? null, sites, notify_when_runs_again: notify, reports }
}

// The names of the sites the person is on the team of (a champion's).
export async function teamSiteNames(userId: string): Promise<string[]> {
  const rows = await useDb()
    .selectFrom('memberships as m')
    .innerJoin('orgs as o', 'o.id', 'm.org_id')
    .select('o.name')
    .where('m.user_id', '=', userId)
    .where('o.suspended_at', 'is', null)
    .where('o.slug', '!=', 'staff')
    .orderBy('o.name')
    .execute()
  return rows.map(r => r.name)
}

// What deleting would keep, before the person confirms: the reason the
// account would stay (null when it goes), with the sites they are a
// champion of. The app's own devices don't keep it: deleting from the app
// signs out every phone of the account.
export async function accountDeletionPreview(userId: string): Promise<{ keeps: AccountKeptReason | null, championOf: string[] }> {
  const keeps = await accountUse(useDb(), userId, { except: ['app'] })
  return { keeps, championOf: keeps === 'team' ? await teamSiteNames(userId) : [] }
}

// Takes the person off their prayers on every site (detachSubscription: the
// prayers stay in the campaigns' history) and deletes their contacts, then
// the account unless it is still in use; the reply says why it stays.
// [beforeAccount] runs just before the account goes (ending the web session,
// or removing the account's phones).
export async function deleteAccountData(userId: string, surface: string, beforeAccount?: () => Promise<unknown>): Promise<{ deleted: true } | { deleted: false, reason: AccountKeptReason }> {
  const notifySites = await withPerson(useDb(), userId, tx => appNotifySites(tx, userId))
  // A request to hear by email makes a contact on a site without a subscription there.
  const orgIds = new Set([...await accountSiteIds(userId), ...notifySites])
  const account = await accountById(useDb(), userId)
  await withdrawNewsForAccountRemoval(userId, account?.email ?? null, { surface, source: 'account_deleted' })
  for (const s of await personSubscriptions(userId)) {
    await withOrg(useDb(), s.org_id, tx => detachSubscription(tx, s.id))
  }
  for (const orgId of notifySites) {
    await withOrg(useDb(), orgId, tx => tx.deleteFrom('pt_app_notify_request').where('user_id', '=', userId).execute())
  }
  // What was reported stays for operators, without the reporter.
  await useDb().updateTable('pt_site_report').set({ user_id: null, reporter_email: null }).where('user_id', '=', userId).execute()
  // Contacts without a subscription here (the staff org's News from Prayer.Tools).
  for (const orgId of orgIds) {
    await withOrg(useDb(), orgId, async (tx) => {
      const contacts = await tx.selectFrom('records_entries').select('id').where('user_id', '=', userId).execute()
      for (const c of contacts) {
        const channels = await tx.selectFrom('crm_contact_channels').select('channel_id').where('record_id', '=', c.id).execute()
        // The Gospel Ambition CRM unsubscribes the address from the news lists.
        for (const ch of channels) await withdrawNewsForRemoval(tx, ch.channel_id, { surface, source: 'account_deleted' })
        await tx.deleteFrom('records_entries').where('id', '=', c.id).execute()
        for (const ch of channels) await deleteChannelIfUnused(tx, ch.channel_id)
      }
    })
  }
  await beforeAccount?.()
  return await deleteAccountOnRequest(useDb(), userId)
}
