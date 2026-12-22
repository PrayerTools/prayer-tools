// The person's user account (Nuxtinator `users`). A web signup finds or
// creates the account for its address once the address is verified, and
// links the subscription and the site's CRM contact to it; the contact from
// then on shows the account's name and email. App
// installs get an account without an address. `users` has no RLS: every
// lookup here is by an explicit id or address.
import { sql } from 'kysely'
import { withOrg, type Db, type Tx } from './db/scope'
import { IDENTITY_LINK_MINUTES, IDENTITY_LINKS_PER_HOUR, issueAuthCode, takeAuthCode, type AuthCode } from './auth-codes'
import { CHAMPION_TAG, normalizeEmail, primaryEmailOf, PURPOSE_CHAMPION_UPDATES, replaceContactEmail, setConsent, setContactName, upsertContact } from './crm'
import { jsonb } from './db/json'
import { isLanguage } from './languages'
import { accountSubscriptionId, mergeSubscriptionInto } from './subscription-merge'

export interface Account {
  id: string
  email: string | null
  display_name: string
  verified: boolean
  avatar: string
  language: string | null
}

const COLUMNS = ['id', 'email', 'display_name', 'verified', 'avatar', 'language'] as const

export async function accountById(db: Db | Tx, userId: string): Promise<Account | null> {
  return await db.selectFrom('users').select(COLUMNS).where('id', '=', userId).executeTakeFirst() ?? null
}

export async function accountByEmail(db: Db | Tx, email: string): Promise<Account | null> {
  const { normalized } = normalizeEmail(email)
  return await db.selectFrom('users').select(COLUMNS).where(sql`lower(email)`, '=', normalized).executeTakeFirst() ?? null
}

// Platform operators sign in on the admin app itself: a sign-in made on the
// public server never opens it for them, and their address changes only there.
export async function isOperator(db: Db | Tx, userId: string): Promise<boolean> {
  const row = await db.selectFrom('users').select('is_admin').where('id', '=', userId).executeTakeFirst()
  return !!row?.is_admin
}

const knownLanguage = (language: string | null | undefined): string | null => isLanguage(language) ? language : null

// The account for an address, created unverified and nameless when there is
// none. It takes a name once a verified subscription links its contact, and
// `language` when it has none yet.
export async function ensureAccount(db: Db | Tx, email: string, language?: string | null): Promise<Account> {
  const { normalized } = normalizeEmail(email)
  const existing = await accountByEmail(db, normalized)
  if (existing) return await withAccountLanguage(db, existing, language)
  await db
    .insertInto('users')
    .values({ email: normalized, display_name: '', verified: false, language: knownLanguage(language) })
    .onConflict(oc => oc.doNothing())
    .execute()
  return (await accountByEmail(db, normalized))!
}

// Records `language` on an account that has none; a language already there
// is the person's and stays.
export async function withAccountLanguage(db: Db | Tx, account: Account, language: string | null | undefined): Promise<Account> {
  const code = knownLanguage(language)
  if (account.language || !code) return account
  await db.updateTable('users').set({ language: code }).where('id', '=', account.id).where('language', 'is', null).execute()
  return (await accountById(db, account.id)) ?? account
}

// An account with no address, for an app install.
export async function createAnonymousAccount(db: Db | Tx, language?: string | null): Promise<string> {
  const row = await db.insertInto('users').values({ email: null, display_name: '', language: knownLanguage(language) }).returning('id').executeTakeFirstOrThrow()
  return row.id
}

// Someone proved they hold the account's address. Whatever was set up on it
// before then came from whoever registered the address, who may not own it,
// so its admin access is reset.
export async function markAccountVerified(db: Db | Tx, userId: string): Promise<void> {
  const res = await db.updateTable('users').set({ verified: true, updated: new Date() }).where('id', '=', userId).where('verified', '=', false).executeTakeFirst()
  if (Number(res.numUpdatedRows)) await resetAdminAccess(db, userId)
}

// Removes every way into the admin app someone else may have set up on the
// account: its password, admin sign-ins, Google / Apple links, pending
// password resets, a pending change of address and connected apps. The owner
// gets back in by email (forgot password, My prayer).
export async function resetAdminAccess(db: Db | Tx, userId: string): Promise<void> {
  await db.updateTable('users').set({ password: null, pending_email: null, email_change_token: null, updated: new Date() }).where('id', '=', userId).execute()
  await db.deleteFrom('sessions').where('user_id', '=', userId).execute()
  await db.deleteFrom('user_identities').where('user_id', '=', userId).execute()
  await sql`DELETE FROM password_reset_requests WHERE user_id = ${userId}`.execute(db)
  // Connected apps (the oauth layer): a revoked family refuses its tokens and issues no more.
  await sql`UPDATE oauth_token_families SET revoked = true, revoked_reason = 'access_reset', revoked_at = now() WHERE user_id = ${userId} AND NOT revoked`.execute(db)
  await sql`UPDATE oauth_access_tokens SET revoked = true, revoked_reason = 'access_reset' WHERE user_id = ${userId} AND NOT revoked`.execute(db)
  await sql`UPDATE oauth_refresh_tokens SET revoked = true, revoked_reason = 'access_reset' WHERE user_id = ${userId} AND NOT revoked`.execute(db)
  await sql`UPDATE oauth_consents SET revoked = true, updated = now() WHERE user_id = ${userId} AND NOT revoked`.execute(db)
}

export interface IdentityProfile {
  subject: string
  email: string
  name: string | null
  // A provider photo URL the caller has checked.
  picture: string | null
}

// What a Google / Apple sign-in comes to: the account it opens, or with
// `confirm` the account whose address must first open an emailed link.
export interface IdentitySignIn {
  account: Account
  confirm: boolean
}

// True when the account reaches more than its own prayer: it has a password,
// is on a site's team or is an operator.
async function hasAdminAccess(db: Db | Tx, userId: string): Promise<boolean> {
  const row = await sql<{ yes: boolean }>`
    SELECT (u.password IS NOT NULL OR ${USES.operator} OR ${USES.team}) AS yes FROM users u WHERE u.id = ${userId}
  `.execute(db)
  return !!row.rows[0]?.yes
}

// The account a Google / Apple sign-in with a provider-verified address
// opens: the one its identity is linked to, else the account for that
// address (now proved, so verified), else a new verified account. The
// identity is linked unless the account already has one from that provider;
// linking it fills an empty avatar with the provider's photo. `language`, the
// page's, goes on an account that has none. An account with admin access
// that the identity isn't linked to yet is returned untouched with `confirm`:
// the admin app takes a linked identity as a sign-in, so its address confirms first.
export async function accountForIdentity(db: Db, provider: 'google' | 'apple', profile: IdentityProfile, language?: string | null): Promise<IdentitySignIn> {
  return await db.transaction().execute(async (tx) => {
    const linked = await tx
      .updateTable('user_identities')
      .set({ last_used_at: new Date() })
      .where('provider', '=', provider)
      .where('subject', '=', profile.subject)
      .returning('user_id')
      .executeTakeFirst()
    if (linked) return { account: await withAccountLanguage(tx, (await accountById(tx, linked.user_id))!, language), confirm: false }
    const { normalized } = normalizeEmail(profile.email)
    const name = (profile.name ?? '').slice(0, 200)
    const existing = await accountByEmail(tx, normalized)
    if (existing && await hasAdminAccess(tx, existing.id)) return { account: existing, confirm: true }
    if (existing) {
      await markAccountVerified(tx, existing.id)
      if (!existing.display_name && name) await tx.updateTable('users').set({ display_name: name, updated: new Date() }).where('id', '=', existing.id).execute()
    } else {
      await tx.insertInto('users').values({ email: normalized, display_name: name, verified: true, language: knownLanguage(language) }).onConflict(oc => oc.doNothing()).execute()
    }
    const account = await withAccountLanguage(tx, (await accountByEmail(tx, normalized))!, language)
    const linkedNow = await tx.insertInto('user_identities').values({ user_id: account.id, provider, subject: profile.subject, email: normalized }).onConflict(oc => oc.doNothing()).returning('id').executeTakeFirst()
    if (linkedNow && profile.picture && !account.avatar) {
      await tx.updateTable('users').set({ avatar: profile.picture, updated: new Date() }).where('id', '=', account.id).where('avatar', '=', '').execute()
      return { account: { ...account, avatar: profile.picture }, confirm: false }
    }
    return { account, confirm: false }
  })
}

// The code for the link that confirms a Google / Apple sign-in to `account`,
// carrying the identity to link and the address the link is mailed to. Null
// once the account was sent its share of these links for the hour.
export async function issueIdentityLink(db: Db, account: Account, provider: 'google' | 'apple', subject: string, returnTo: string): Promise<string | null> {
  if (!account.email) return null
  const email = normalizeEmail(account.email).normalized
  return await db.transaction().execute(async (tx) => {
    // Holds the account's row so sign-ins arriving together count each other's codes.
    await tx.selectFrom('users').select('id').where('id', '=', account.id).forUpdate().execute()
    const sent = await tx
      .selectFrom('pt_auth_code')
      .select(eb => eb.fn.countAll<string>().as('n'))
      .where('user_id', '=', account.id)
      .where('purpose', '=', 'identity_link')
      .where('created_at', '>', new Date(Date.now() - 3_600_000))
      .executeTakeFirstOrThrow()
    if (Number(sent.n) >= IDENTITY_LINKS_PER_HOUR) return null
    return await issueAuthCode(tx, { userId: account.id, purpose: 'identity_link', ttlMs: IDENTITY_LINK_MINUTES * 60_000, email, provider, subject, returnTo })
  })
}

// Uses up the emailed code: its account's address is proved, the identity it
// carries is linked, and the code's row comes back for the sign-in. Null for
// a code that doesn't work, or once the account has another address than the
// one the link was mailed to.
export async function confirmIdentityLink(db: Db, code: string): Promise<AuthCode | null> {
  return await db.transaction().execute(async (tx) => {
    const row = await takeAuthCode(tx, code, 'identity_link')
    if (!row?.provider || !row.subject || !row.email) return null
    const account = await accountById(tx, row.user_id)
    if (!account?.email || normalizeEmail(account.email).normalized !== row.email) return null
    await markAccountVerified(tx, account.id)
    await tx.insertInto('user_identities').values({ user_id: account.id, provider: row.provider, subject: row.subject, email: row.email }).onConflict(oc => oc.doNothing()).execute()
    return row
  })
}

// The contact shows the account's name and address. A nameless account
// takes the contact's name instead.
export async function syncContactFromAccount(tx: Tx, contactId: string, account: Account): Promise<void> {
  if (account.display_name) {
    await setContactName(tx, contactId, account.display_name)
  } else {
    const contact = await tx.selectFrom('records_entries').select('name').where('id', '=', contactId).executeTakeFirst()
    const email = await primaryEmailOf(tx, contactId)
    const name = contact?.name.trim() ?? ''
    if (name && name !== email?.email.split('@')[0]) {
      await tx.updateTable('users').set({ display_name: name.slice(0, 200), updated: new Date() }).where('id', '=', account.id).where('display_name', '=', '').execute()
    }
  }
  if (account.email) await replaceContactEmail(tx, contactId, account.email, account.verified)
}

// Links a verified subscription, and its contact, to the account. A
// subscription linked to another account stays there: false, nothing changes.
// The account's other subscription on the site (from the app) joins this one.
export async function linkSubscriptionToAccount(tx: Tx, subscriptionId: string, account: Account): Promise<boolean> {
  const sub = await tx.selectFrom('pt_subscription').select(['id', 'user_id', 'contact_id']).where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub || (sub.user_id && sub.user_id !== account.id)) return false
  if (!sub.user_id) {
    const other = await accountSubscriptionId(tx, account.id, sub.id)
    if (other) await mergeSubscriptionInto(tx, sub.id, other)
    await tx.updateTable('pt_subscription').set({ user_id: account.id, updated_at: new Date() }).where('id', '=', sub.id).where('user_id', 'is', null).execute()
  }
  if (sub.contact_id) await linkContactToAccount(tx, sub.contact_id, account)
  return true
}

export async function linkContactToAccount(tx: Tx, contactId: string, account: Account): Promise<void> {
  // A contact linked to another account stays that account's.
  const contact = await tx.selectFrom('records_entries').select('user_id').where('id', '=', contactId).executeTakeFirst()
  if (!contact || (contact.user_id && contact.user_id !== account.id)) return
  // One linked contact per account in a site: another contact holding the link keeps it.
  const holder = await tx
    .selectFrom('records_entries')
    .select('id')
    .where('user_id', '=', account.id)
    .where('record_type', '=', 'contacts')
    .where('org_id', '=', eb => eb.selectFrom('records_entries as c').select('c.org_id').where('c.id', '=', contactId))
    .executeTakeFirst()
  if (holder && holder.id !== contactId) return
  if (!holder) await tx.updateTable('records_entries').set({ user_id: account.id }).where('id', '=', contactId).where('user_id', 'is', null).execute()
  await syncContactFromAccount(tx, contactId, account)
}

// Champions are contacts in the staff org's CRM, tagged for platform mailings
// and opted into updates for champions. Runs inside the staff org.
export async function tagChampion(tx: Tx, account: Account & { email: string }, source: string): Promise<void> {
  const { contactId, channelId } = await upsertContact(tx, { email: account.email, name: account.display_name, data: { pt_role: 'champion' }, source, actorLabel: 'prayer.tools' })
  await linkContactToAccount(tx, contactId, account)
  await tx.insertInto('records_field_entries' as never).values({ record_id: contactId, field_key: 'tags', payload: jsonb({ value: CHAMPION_TAG }), normalized_value: CHAMPION_TAG } as never)
    .onConflict(oc => oc.doNothing()).execute()
  await optInChampion(tx, channelId, source)
}

// Opts a champion's address into updates for champions, unless it already
// holds a choice: an earlier opt-out stays.
export async function optInChampion(tx: Tx, channelId: string, source: string): Promise<boolean> {
  const existing = await tx.selectFrom('crm_channel_consents').select('id').where('channel_id', '=', channelId).where('purpose', '=', PURPOSE_CHAMPION_UPDATES).executeTakeFirst()
  if (existing) return false
  return await setConsent(tx, channelId, PURPOSE_CHAMPION_UPDATES, true, { wording: { key: 'consent.champion_updates' }, surface: 'site_creation', source })
}

// Copies the account's name and address onto its contact in each of the
// given sites, one site per transaction.
export async function syncAccountContacts(db: Db, orgIds: Iterable<string>, account: Account): Promise<void> {
  for (const orgId of new Set(orgIds)) {
    await withOrg(db, orgId, async (tx) => {
      const contacts = await tx.selectFrom('records_entries').select('id').where('user_id', '=', account.id).execute()
      for (const c of contacts) await syncContactFromAccount(tx, c.id, account)
    })
  }
}

// The org ids of every site whose contact or subscription is linked to the
// account. Runs on the admin connection: it spans every site.
export async function accountOrgIds(admin: Db, userId: string): Promise<string[]> {
  const rows = await sql<{ org_id: string }>`
    SELECT org_id::text AS org_id FROM pt_subscription WHERE user_id = ${userId}
    UNION
    SELECT org_id::text AS org_id FROM records_entries WHERE user_id = ${userId}
  `.execute(admin)
  return rows.rows.map(r => r.org_id)
}

// Why an account stays when its owner asks to delete it. A Google / Apple link
// alone keeps nothing; an Apple link holding a refresh token is an admin sign-in,
// since only the admin app stores one and its account deletion revokes it at Apple.
export type AccountKeptReason = 'operator' | 'team' | 'app' | 'admin_sign_in' | 'records'

// Each use, as a condition on `users u`, in the order reasons are reported.
const USES = {
  operator: sql<boolean>`u.is_admin`,
  team: sql<boolean>`EXISTS (SELECT 1 FROM memberships m WHERE m.user_id = u.id)`,
  app: sql<boolean>`EXISTS (SELECT 1 FROM pt_user_device d WHERE d.user_id = u.id)`,
  admin_sign_in: sql<boolean>`(u.password IS NOT NULL OR EXISTS (SELECT 1 FROM user_identities i WHERE i.user_id = u.id AND i.refresh_token_enc IS NOT NULL))`
}
type Use = keyof typeof USES

// True when the account `users u` is still in use beyond its prayer data.
export const accountInUse = sql<boolean>`(${sql.join(Object.values(USES), sql` OR `)})`

// What keeps the account in use beyond its prayer data, before anything is
// deleted: the first use found, leaving out [except]; null when nothing
// does. A record the account created on a site's team ('records') only shows
// when deleting.
export async function accountUse(db: Db, userId: string, opts: { except?: AccountKeptReason[] } = {}): Promise<AccountKeptReason | null> {
  const row = (await sql<Record<Use, boolean>>`
    SELECT ${USES.operator} AS operator, ${USES.team} AS team, ${USES.app} AS app, ${USES.admin_sign_in} AS admin_sign_in
    FROM users u WHERE u.id = ${userId}
  `.execute(db)).rows[0]
  if (!row) return null
  return (Object.keys(USES) as Use[]).find(k => row[k] && !opts.except?.includes(k)) ?? null
}

// How long a phone removed by its account's deletion is told so.
export const REMOVED_DEVICE_DAYS = 365

// Removes every phone of the account, because its owner deleted their data:
// each credential is kept, hashed, so the phone hears its account was
// deleted and clears itself, rather than registering again and sending its
// prayer times, name and email back.
export async function removeDevicesForDeletion(db: Db, userId: string): Promise<void> {
  await sql`
    INSERT INTO pt_removed_device (credential_hash)
    SELECT credential_hash FROM pt_user_device WHERE user_id = ${userId}
    ON CONFLICT (credential_hash) DO NOTHING
  `.execute(db)
  await db.deleteFrom('pt_user_device').where('user_id', '=', userId).execute()
}

// Whether a credential the server doesn't know belonged to a phone removed
// by its account's deletion.
export async function removedByDeletion(db: Db, credentialHash: string): Promise<boolean> {
  return !!(await db.selectFrom('pt_removed_device').select('credential_hash').where('credential_hash', '=', credentialHash).executeTakeFirst())
}

// Deletes the account its owner asked to delete, with its sign-ins, codes and
// Google / Apple links, unless it is still in use.
export async function deleteAccountOnRequest(db: Db, userId: string): Promise<{ deleted: true } | { deleted: false, reason: AccountKeptReason }> {
  let rows: (Record<Use, boolean> & { deleted: boolean })[]
  try {
    rows = (await sql<Record<Use, boolean> & { deleted: boolean }>`
      WITH gone AS (DELETE FROM users u WHERE u.id = ${userId} AND NOT ${accountInUse} RETURNING u.id)
      SELECT ${USES.operator} AS operator, ${USES.team} AS team, ${USES.app} AS app, ${USES.admin_sign_in} AS admin_sign_in,
        EXISTS (SELECT 1 FROM gone) AS deleted
      FROM users u WHERE u.id = ${userId}
    `.execute(db)).rows
  } catch (err) {
    // A record it created in a site's CRM (`records_entries.created_by`) keeps it.
    if ((err as { code?: string }).code !== '23503') throw err
    return { deleted: false, reason: 'records' }
  }
  const use = rows[0]
  if (!use || use.deleted) return { deleted: true }
  const reason = (Object.keys(USES) as Use[]).find(k => use[k])
  if (!reason) throw new Error('account kept without a use')
  return { deleted: false, reason }
}

// Removes an account nothing uses any more: not in use as above, and with no
// subscription, contact, Google / Apple link or live admin session, since
// nobody asked for it to go. Runs on the admin connection, since use spans
// every site.
export async function deleteAccountIfUnused(tx: Tx, userId: string): Promise<boolean> {
  const res = await sql<{ id: string }>`
    DELETE FROM users u
    WHERE u.id = ${userId} AND NOT ${accountInUse}
      AND NOT EXISTS (SELECT 1 FROM pt_subscription s WHERE s.user_id = u.id)
      AND NOT EXISTS (SELECT 1 FROM records_entries r WHERE r.user_id = u.id)
      AND NOT EXISTS (SELECT 1 FROM user_identities i WHERE i.user_id = u.id)
      AND NOT EXISTS (SELECT 1 FROM sessions se WHERE se.user_id = u.id AND se.expires_at > now())
    RETURNING u.id
  `.execute(tx)
  return res.rows.length > 0
}
