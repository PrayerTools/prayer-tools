// Delete my prayer data on every site, then the account itself with its
// Google / Apple links and sign-ins, unless it is still in use (see
// deleteAccountOnRequest); the reply then says why it stays.
import { withOrg } from '@prayertools/shared/db/scope'
import { deleteSubscriptionData } from '@prayertools/shared/subscriptions'
import { deleteChannelIfUnused, withdrawNewsForRemoval } from '@prayertools/shared/crm'
import { accountById, deleteAccountOnRequest } from '@prayertools/shared/accounts'
import { useDb } from '../../utils/db'
import { limit } from '../../utils/request'
import { accountSiteIds, personSubscriptions } from '../../utils/my'
import { endAccountSession, requireSessionUser } from '../../utils/account-session'
import { withdrawNewsForAccountRemoval } from '../../utils/staff'

export default defineEventHandler(async (event) => {
  limit(event, 'my-delete', 3, 60_000)
  const userId = await requireSessionUser(event)
  const orgIds = await accountSiteIds(userId)
  const account = await accountById(useDb(), userId)
  await withdrawNewsForAccountRemoval(userId, account?.email ?? null, { surface: 'my_prayer', source: 'account_deleted' })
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
        for (const ch of channels) await withdrawNewsForRemoval(tx, ch.channel_id, { surface: 'my_prayer', source: 'account_deleted' })
        await tx.deleteFrom('records_entries').where('id', '=', c.id).execute()
        for (const ch of channels) await deleteChannelIfUnused(tx, ch.channel_id)
      }
    })
  }
  await endAccountSession(event)
  const res = await deleteAccountOnRequest(useDb(), userId)
  return res.deleted ? { ok: true, account_deleted: true } : { ok: true, account_deleted: false, kept_reason: res.reason }
})
