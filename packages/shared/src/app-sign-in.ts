// Google / Apple sign-in in the app. A phone starts on an anonymous account
// (`POST /v1/devices`); signing in moves everything on it into the account
// the identity belongs to, and the phone acts for that account from then on.
//
// One site per transaction: the phone's subscriptions are found in person
// scope and each is moved inside its own site's org.
import { sql } from 'kysely'
import type { Db, Tx } from './db/scope'
import { withOrg, withPerson } from './db/scope'
import type { Account } from './accounts'
import { linkContactToAccount } from './accounts'
import { upsertContact } from './crm'

// Moves the phone's anonymous account `fromUserId` into `account`: its app
// subscriptions with their prayer times, prayers and totals, and its
// devices. Where `account` already has an app subscription on a site (from
// another phone), the phone's prayer times and totals join that one. The
// account's own web subscriptions stay as they are. The anonymous account is
// then deleted. Does nothing when the phone already acts for `account`, or
// when `fromUserId` has an email (it isn't a phone's anonymous account).
export async function joinAppAccount(db: Db, fromUserId: string, account: Account): Promise<void> {
  if (fromUserId === account.id) return
  const from = await db.selectFrom('users').select(['id', 'email']).where('id', '=', fromUserId).executeTakeFirst()
  if (!from || from.email) return
  const subs = await withPerson(db, fromUserId, tx => tx
    .selectFrom('pt_subscription')
    .select(['id', 'org_id'])
    .where('user_id', '=', fromUserId)
    .execute())
  for (const s of subs) {
    await withOrg(db, s.org_id, tx => moveAppSubscription(tx, s.id, fromUserId, account))
  }
  await db.updateTable('pt_user_device').set({ user_id: account.id }).where('user_id', '=', fromUserId).execute()
  await db.deleteFrom('users').where('id', '=', fromUserId).where('email', 'is', null).execute()
}

// Inside the site's org: subscription `subId` of `fromUserId` becomes the
// account's, or joins the account's own app subscription on the site.
async function moveAppSubscription(tx: Tx, subId: string, fromUserId: string, account: Account): Promise<void> {
  const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subId).executeTakeFirst()
  if (!sub) return
  const target = await tx
    .selectFrom('pt_subscription')
    .selectAll()
    .where('user_id', '=', account.id)
    .where('delivery', '=', 'app')
    .executeTakeFirst()
  if (!target || sub.delivery !== 'app') {
    await tx.updateTable('pt_subscription').set({ user_id: account.id, updated_at: new Date() }).where('id', '=', sub.id).execute()
    await tx.updateTable('pt_prayer_session').set({ user_id: account.id }).where('subscription_id', '=', sub.id).execute()
    await nameOnSite(tx, sub.id, account)
    return
  }
  await tx.updateTable('pt_commitment').set({ subscription_id: target.id, updated_at: new Date() }).where('subscription_id', '=', sub.id).execute()
  await sql`
    INSERT INTO pt_person_total (campaign_id, subscription_id, prayers, seconds, last_prayed_at)
    SELECT campaign_id, ${target.id}::uuid, prayers, seconds, last_prayed_at
      FROM pt_person_total WHERE subscription_id = ${sub.id}
    ON CONFLICT (campaign_id, subscription_id) DO UPDATE
      SET prayers = pt_person_total.prayers + EXCLUDED.prayers,
          seconds = pt_person_total.seconds + EXCLUDED.seconds,
          last_prayed_at = GREATEST(pt_person_total.last_prayed_at, EXCLUDED.last_prayed_at)
  `.execute(tx)
  await tx.updateTable('pt_prayer_session').set({ subscription_id: target.id, user_id: account.id }).where('subscription_id', '=', sub.id).execute()
  // Still praying here from this phone: the account's subscription is too.
  if (sub.status === 'active' && target.status !== 'active') {
    await tx.updateTable('pt_subscription')
      .set({ status: 'active', unsubscribed_at: null, unsubscribed_by: null, inactive_at: null, completed_at: null, updated_at: new Date() })
      .where('id', '=', target.id)
      .execute()
  }
  await tx.deleteFrom('pt_subscription').where('id', '=', sub.id).execute()
  await tx.updateTable('pt_prayer_session').set({ user_id: account.id }).where('user_id', '=', fromUserId).execute()
  await nameOnSite(tx, target.id, account)
}

// Gives the site's champion the account's name and email for app
// subscription `subId`, as a web sign-up does: the account's contact on the
// site, created when it has none. A contact that already belongs to another
// of the account's subscriptions (its web one) is left there; it already
// names the person. Adding a contact never opts anyone in to anything.
async function nameOnSite(tx: Tx, subId: string, account: Account): Promise<void> {
  if (!account.email) return
  const sub = await tx.selectFrom('pt_subscription').select(['id', 'contact_id']).where('id', '=', subId).executeTakeFirstOrThrow()
  if (sub.contact_id) {
    await linkContactToAccount(tx, sub.contact_id, account)
    return
  }
  const held = await tx
    .selectFrom('records_entries')
    .select('id')
    .where('user_id', '=', account.id)
    .where('record_type', '=', 'contacts')
    .executeTakeFirst()
  const contactId = held?.id ?? (await upsertContact(tx, { email: account.email, name: account.display_name, source: 'app sign-in' })).contactId
  await linkContactToAccount(tx, contactId, account)
  const taken = await tx.selectFrom('pt_subscription').select('id').where('contact_id', '=', contactId).executeTakeFirst()
  if (!taken) await tx.updateTable('pt_subscription').set({ contact_id: contactId }).where('id', '=', sub.id).execute()
}
