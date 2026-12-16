// "Download my data" and "Delete my data everywhere" for one account, as My
// prayer on the web and the app's Settings offer them. One site per
// transaction; the account itself goes last, unless it is still in use.
import { withOrg } from '@prayertools/shared/db/scope'
import { deleteSubscriptionData, personData } from '@prayertools/shared/subscriptions'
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
  return { email: person?.email ?? null, name: person?.display_name || null, since: person?.created ?? null, sites }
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

// Deletes the person's prayer data on every site and their contacts, then
// the account unless it is still in use; the reply says why it stays.
// [beforeAccount] runs just before the account goes (ending the web session,
// or removing the account's phones).
export async function deleteAccountData(userId: string, surface: string, beforeAccount?: () => Promise<unknown>): Promise<{ deleted: true } | { deleted: false, reason: AccountKeptReason }> {
  const orgIds = await accountSiteIds(userId)
  const account = await accountById(useDb(), userId)
  await withdrawNewsForAccountRemoval(userId, account?.email ?? null, { surface, source: 'account_deleted' })
  for (const s of await personSubscriptions(userId)) {
    await withOrg(useDb(), s.org_id, tx => deleteSubscriptionData(tx, s.id))
  }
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
