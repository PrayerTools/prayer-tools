// Google / Apple and email sign-in in the app. A phone starts on an anonymous account
// (`POST /v1/devices`); signing in moves everything on it into the account
// the identity or address belongs to, and the phone acts for that account from then on.
//
// One site per transaction: the phone's subscriptions are found in person
// scope and each is moved inside its own site's org.
import { sql } from 'kysely'
import type { Db, Tx } from './db/scope'
import { withOrg, withPerson } from './db/scope'
import type { Account, IdentityProfile } from './accounts'
import { accountByEmail, accountById, accountForIdentity, ensureAccount, linkContactToAccount, markAccountVerified } from './accounts'
import { appNotifySites } from './notify-requests'
import { accountSubscriptionId, mergeSubscriptionInto } from './subscription-merge'
import { normalizeEmail, upsertContact } from './crm'

// Why a sign-in was turned down, as `POST /v1/devices/me/identity` says it:
// - `signed_in_elsewhere`: the phone already acts for another account. What
//   switching accounts does is the sign-out card's to decide.
// - `confirm_on_web`: the account has admin access and this login isn't
//   linked to it yet. The web confirms that by email before linking; the
//   person signs in there once, then the app finds the account by the link.
export type AppSignInRefusal = 'signed_in_elsewhere' | 'confirm_on_web'

// A personal-start campaign where signing in left one of two prayer times:
// the site and campaign by slug, and the time kept (HH:MM).
export interface CombinedAppTime {
  site: string
  campaign: string
  time: string
}

export type AppSignIn = { account: Account, refused: null, combined: CombinedAppTime[] } | { account: null, refused: AppSignInRefusal }

// Signs the phone acting for `deviceUserId` in with a provider identity: the
// account is found as on the web (`accountForIdentity`), and the phone's
// anonymous account joins it. A refusal writes nothing: a phone already
// signed in is checked, read-only, before the account is looked up, since
// that lookup can create an account or link the identity.
export async function appSignIn(db: Db, deviceUserId: string, provider: 'google' | 'apple', profile: IdentityProfile, language: string | null): Promise<AppSignIn> {
  const device = await db.selectFrom('users').select('email').where('id', '=', deviceUserId).executeTakeFirst()
  if (device?.email && await identityOwner(db, provider, profile) !== deviceUserId) {
    return { account: null, refused: 'signed_in_elsewhere' }
  }
  const { account, confirm } = await accountForIdentity(db, provider, profile, language)
  if (account.id === deviceUserId) return { account, refused: null, combined: [] }
  if (confirm) return { account: null, refused: 'confirm_on_web' }
  return { account, refused: null, combined: await joinAppAccount(db, deviceUserId, account) }
}

// Signs the phone in with an address it just proved with an emailed code
// (`takeAppEmailCode`): the address's account, made when there is none, takes
// in the phone's anonymous one. Unlike a provider login, the code proves the
// person holds the address now, as My prayer's emailed link does, so an
// account with admin access needs no second confirmation; the phone only gets
// its prayer side. A phone already signed in to another account is refused.
export async function appEmailSignIn(db: Db, deviceUserId: string, email: string, language: string | null): Promise<AppSignIn> {
  if (await emailSignInRefused(db, deviceUserId, email)) return { account: null, refused: 'signed_in_elsewhere' }
  const { id } = await ensureAccount(db, email, language)
  await markAccountVerified(db, id)
  const account = (await accountById(db, id))!
  return { account, refused: null, combined: await joinAppAccount(db, deviceUserId, account) }
}

// True when the phone is already signed in with another address.
export async function emailSignInRefused(db: Db, deviceUserId: string, email: string): Promise<boolean> {
  const device = await accountById(db, deviceUserId)
  return !!device?.email && normalizeEmail(device.email).normalized !== normalizeEmail(email).normalized
}

// The account `accountForIdentity` would find for this identity, found
// without writing: the one it is linked to, else the one with its address.
// Null when it would make a new account.
async function identityOwner(db: Db, provider: 'google' | 'apple', profile: IdentityProfile): Promise<string | null> {
  const linked = await db
    .selectFrom('user_identities')
    .select('user_id')
    .where('provider', '=', provider)
    .where('subject', '=', profile.subject)
    .executeTakeFirst()
  if (linked) return linked.user_id
  return (await accountByEmail(db, profile.email))?.id ?? null
}

// Moves the phone's anonymous account `fromUserId` into `account`: its app
// subscriptions with their prayer times, prayers and totals, its requests to
// hear when a campaign runs again, and its devices. Where `account` already
// has a subscription on a site (from the web or another phone), the phone's
// prayer times and totals join that one. The anonymous account is
// then deleted. Does nothing when the phone already acts for `account`, or
// when `fromUserId` has an email (it isn't a phone's anonymous account).
//
// One site per transaction means this can't be atomic, so it can be resumed:
// a site that fails stops it with the phone still on its anonymous account
// and the moved sites already in `account`, and signing in again moves the
// rest. The anonymous account is deleted only once nothing is left on it, so
// its cascade never takes a subscription with it. Returns the personal-start
// campaigns where one of two prayer times was kept.
export async function joinAppAccount(db: Db, fromUserId: string, account: Account): Promise<CombinedAppTime[]> {
  if (fromUserId === account.id) return []
  const from = await db.selectFrom('users').select(['id', 'email']).where('id', '=', fromUserId).executeTakeFirst()
  if (!from || from.email) return []
  const combined = await moveAppSubscriptions(db, fromUserId, account)
  await moveNotifyRequests(db, fromUserId, account.id)
  await db.updateTable('pt_site_report').set({ user_id: account.id }).where('user_id', '=', fromUserId).execute()
  await db.updateTable('pt_user_device').set({ user_id: account.id }).where('user_id', '=', fromUserId).execute()
  // A site the phone joined while the first pass ran, before the device
  // acted for the account.
  combined.push(...await moveAppSubscriptions(db, fromUserId, account))
  await moveNotifyRequests(db, fromUserId, account.id)
  await withPerson(db, fromUserId, tx => tx
    .deleteFrom('users')
    .where('id', '=', fromUserId)
    .where('email', 'is', null)
    .where(eb => eb.not(eb.exists(eb.selectFrom('pt_subscription').select('id').where('user_id', '=', fromUserId))))
    .execute())
  return combined
}

// The phone's requests to hear when a campaign runs again, one site at a
// time. One the account is already waiting on is dropped.
async function moveNotifyRequests(db: Db, fromUserId: string, toUserId: string): Promise<void> {
  for (const orgId of await withPerson(db, fromUserId, tx => appNotifySites(tx, fromUserId))) {
    await withOrg(db, orgId, async (tx) => {
      await sql`
        DELETE FROM pt_app_notify_request f
        WHERE f.user_id = ${fromUserId} AND f.notified_at IS NULL
          AND EXISTS (SELECT 1 FROM pt_app_notify_request t WHERE t.user_id = ${toUserId} AND t.campaign_id = f.campaign_id AND t.notified_at IS NULL)
      `.execute(tx)
      await tx.updateTable('pt_app_notify_request').set({ user_id: toUserId }).where('user_id', '=', fromUserId).execute()
    })
  }
}

// Each of `fromUserId`'s subscriptions into `account`, one site at a time.
async function moveAppSubscriptions(db: Db, fromUserId: string, account: Account): Promise<CombinedAppTime[]> {
  const subs = await withPerson(db, fromUserId, tx => tx
    .selectFrom('pt_subscription')
    .select(['id', 'org_id'])
    .where('user_id', '=', fromUserId)
    .execute())
  const combined: CombinedAppTime[] = []
  for (const s of subs) {
    const times = await withOrg(db, s.org_id, tx => moveAppSubscription(tx, s.id, fromUserId, account))
    if (!times.length) continue
    const org = await db.selectFrom('orgs').select('slug').where('id', '=', s.org_id).executeTakeFirstOrThrow()
    combined.push(...times.map(t => ({ ...t, site: org.slug })))
  }
  return combined
}

// Inside the site's org: subscription `subId` of `fromUserId` becomes the
// account's, or joins the account's own subscription on the site (web or
// another phone's), which keeps its email setting, links and contact.
// Returns the personal-start campaigns where one of two times was kept.
async function moveAppSubscription(tx: Tx, subId: string, fromUserId: string, account: Account): Promise<Omit<CombinedAppTime, 'site'>[]> {
  const sub = await tx.selectFrom('pt_subscription').select('id').where('id', '=', subId).executeTakeFirst()
  if (!sub) return []
  const target = await accountSubscriptionId(tx, account.id, sub.id)
  if (!target) {
    await tx.updateTable('pt_subscription').set({ user_id: account.id, updated_at: new Date() }).where('id', '=', sub.id).execute()
    await tx.updateTable('pt_prayer_session').set({ user_id: account.id }).where('subscription_id', '=', sub.id).execute()
    await nameOnSite(tx, sub.id, account)
    return []
  }
  const combined = await mergeSubscriptionInto(tx, target, sub.id)
  await tx.updateTable('pt_prayer_session').set({ user_id: account.id }).where('user_id', '=', fromUserId).execute()
  await nameOnSite(tx, target, account)
  if (!combined.length) return []
  const slugs = new Map((await tx.selectFrom('pt_campaign').select(['id', 'slug']).where('id', 'in', combined.map(c => c.campaign_id)).execute()).map(c => [c.id, c.slug]))
  return combined.map(c => ({ campaign: slugs.get(c.campaign_id)!, time: c.time }))
}

// Names a signed-in account's app subscription `subId` on its site, as
// signing in does for the subscriptions the phone already had: a site the
// account joins in the app after signing in gets its contact here. Returns
// whether the account could be named (it has an email); an anonymous
// account can't be.
export async function nameAppSubscription(tx: Tx, subId: string, userId: string): Promise<boolean> {
  const account = await accountById(tx, userId)
  if (!account?.email) return false
  await nameOnSite(tx, subId, account)
  return true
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
