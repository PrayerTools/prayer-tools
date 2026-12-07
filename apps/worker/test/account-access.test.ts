import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail, accountForIdentity, confirmIdentityLink, issueIdentityLink, resetAdminAccess, revokeOAuthConsents, type Account } from '@prayertools/shared/accounts'
import { IDENTITY_LINK_MINUTES, IDENTITY_LINKS_PER_HOUR, issueAuthCode, peekAuthCode, takeAuthCode } from '@prayertools/shared/auth-codes'
import { hashToken } from '@prayertools/shared/tokens'
import { DAY } from '../src/util'
import { cleanup, closeEnv, createSite, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
let clients: string[] = []
beforeAll(() => { env = testEnv() })
afterEach(async () => {
  await cleanup(env)
  if (clients.length) await sql`DELETE FROM oauth_clients WHERE client_id IN (${sql.join(clients)})`.execute(env.admin)
  clients = []
  await env.admin.deleteFrom('pt_job').where('type', '=', 'revoke_oauth_consents').execute()
})
afterAll(async () => { await closeEnv(env) })

async function createAccount(values: { password?: string | null, is_admin?: boolean, verified?: boolean } = {}): Promise<Account> {
  const email = testEmail(env)
  await env.admin.insertInto('users').values({ email, display_name: 'Ruth', verified: true, ...values }).execute()
  return (await accountByEmail(env.admin, email))!
}

const profileFor = (email: string) => ({ subject: `sub-${uid()}`, email, name: 'Ruth', picture: null })

async function identitiesOf(userId: string) {
  return await env.admin.selectFrom('user_identities').select(['provider', 'subject', 'email']).where('user_id', '=', userId).execute()
}

// Each way an account reaches more than its own prayer.
const ADMIN_ACCESS: [string, (userId: string) => Promise<unknown>][] = [
  ['a password', id => env.admin.updateTable('users').set({ password: 'hash' }).where('id', '=', id).execute()],
  ['a site team membership', async id => env.admin.insertInto('memberships').values({ user_id: id, org_id: (await createSite(env)).orgId }).execute()],
  ['the operator flag', id => env.admin.updateTable('users').set({ is_admin: true }).where('id', '=', id).execute()]
]

describe('Google / Apple sign-in on the public server', () => {
  it('links the identity and signs in at once when the account has only intercessor access', async () => {
    const account = await createAccount({ verified: false })
    const profile = profileFor(account.email!)
    const res = await accountForIdentity(env.app, 'google', profile)
    expect(res.confirm).toBe(false)
    expect(res.account).toMatchObject({ id: account.id, verified: true })
    expect(await identitiesOf(account.id)).toEqual([{ provider: 'google', subject: profile.subject, email: account.email }])
  })

  it('makes a new verified account for an address that has none', async () => {
    const profile = profileFor(testEmail(env))
    const res = await accountForIdentity(env.app, 'apple', profile)
    expect(res.confirm).toBe(false)
    expect(res.account).toMatchObject({ email: profile.email, verified: true })
    expect(await identitiesOf(res.account.id)).toEqual([{ provider: 'apple', subject: profile.subject, email: profile.email }])
  })

  for (const [what, grant] of ADMIN_ACCESS) {
    it(`asks for email confirmation, linking nothing, when the account has ${what}`, async () => {
      const account = await createAccount({ verified: false })
      await grant(account.id)
      const before = await env.admin.selectFrom('users').select(['verified', 'password', 'display_name', 'avatar', 'language']).where('id', '=', account.id).executeTakeFirstOrThrow()
      const res = await accountForIdentity(env.app, 'google', { ...profileFor(account.email!), picture: 'https://lh3.googleusercontent.com/a/x' }, 'fr')
      expect(res.confirm).toBe(true)
      expect(res.account.id).toBe(account.id)
      expect(await identitiesOf(account.id)).toEqual([])
      expect(await env.admin.selectFrom('users').select(['verified', 'password', 'display_name', 'avatar', 'language']).where('id', '=', account.id).executeTakeFirstOrThrow()).toEqual(before)
    })
  }

  it('signs in directly once the identity is linked, whatever access the account has', async () => {
    const account = await createAccount({ password: 'hash', is_admin: true })
    const profile = profileFor(account.email!)
    await env.admin.insertInto('user_identities').values({ user_id: account.id, provider: 'google', subject: profile.subject, email: account.email }).execute()
    const res = await accountForIdentity(env.app, 'google', profile)
    expect(res).toMatchObject({ confirm: false, account: { id: account.id } })
  })

  it('finishes the sign-in from the emailed link: the identity is linked and the next sign-in is direct', async () => {
    const account = await createAccount({ password: 'hash' })
    const profile = profileFor(account.email!)
    expect((await accountForIdentity(env.app, 'google', profile)).confirm).toBe(true)

    const code = (await issueIdentityLink(env.app, account, 'google', profile.subject, '/my/continue?host=a.example&return=%2Fpray'))!
    const stored = await env.admin.selectFrom('pt_auth_code').selectAll().where('user_id', '=', account.id).executeTakeFirstOrThrow()
    expect(stored).toMatchObject({ purpose: 'identity_link', code_hash: hashToken(code), provider: 'google', subject: profile.subject, email: account.email, used_at: null })
    expect(stored.code_hash).not.toContain(code)
    const minutes = (new Date(stored.expires_at).getTime() - Date.now()) / 60_000
    expect(minutes).toBeGreaterThan(IDENTITY_LINK_MINUTES - 1)
    expect(minutes).toBeLessThanOrEqual(IDENTITY_LINK_MINUTES)

    // Opening the page, as a mail scanner does, links nothing and leaves the code working.
    expect(await peekAuthCode(env.app, code, 'identity_link')).toMatchObject({ provider: 'google', used_at: null })
    expect(await peekAuthCode(env.app, code, 'identity_link')).not.toBeNull()
    expect(await peekAuthCode(env.app, code, 'sign_in')).toBeNull()
    expect(await identitiesOf(account.id)).toEqual([])

    const row = await confirmIdentityLink(env.app, code)
    expect(row).toMatchObject({ user_id: account.id, return_to: '/my/continue?host=a.example&return=%2Fpray' })
    expect(await identitiesOf(account.id)).toEqual([{ provider: 'google', subject: profile.subject, email: account.email }])
    expect(await confirmIdentityLink(env.app, code)).toBeNull()
    expect(await peekAuthCode(env.app, code, 'identity_link')).toBeNull()
    expect(await accountForIdentity(env.app, 'google', profile)).toMatchObject({ confirm: false, account: { id: account.id } })
    // The password someone verified stays: only an unproved account is reset.
    expect((await env.admin.selectFrom('users').select('password').where('id', '=', account.id).executeTakeFirstOrThrow()).password).toBe('hash')
  })

  it('resets what was set up on an unverified account before linking the confirmed identity', async () => {
    const account = await createAccount({ password: 'hash', verified: false })
    await env.admin.insertInto('user_identities').values({ user_id: account.id, provider: 'apple', subject: `squatter-${uid()}` }).execute()
    const profile = profileFor(account.email!)
    const code = (await issueIdentityLink(env.app, account, 'google', profile.subject, '/my'))!
    expect(await confirmIdentityLink(env.app, code)).not.toBeNull()
    expect(await env.admin.selectFrom('users').select(['verified', 'password']).where('id', '=', account.id).executeTakeFirstOrThrow()).toEqual({ verified: true, password: null })
    expect(await identitiesOf(account.id)).toEqual([{ provider: 'google', subject: profile.subject, email: account.email }])
  })

  it('takes the link only for its own purpose, and no other code in its place', async () => {
    const account = await createAccount({ password: 'hash' })
    const code = (await issueIdentityLink(env.app, account, 'google', `sub-${uid()}`, '/my'))!
    expect(await takeAuthCode(env.app, code, 'sign_in')).toBeNull()
    const signIn = await issueAuthCode(env.app, { userId: account.id, purpose: 'sign_in', ttlMs: 60_000 })
    expect(await confirmIdentityLink(env.app, signIn)).toBeNull()
    expect(await identitiesOf(account.id)).toEqual([])
    expect(await confirmIdentityLink(env.app, code)).not.toBeNull()
  })

  it('refuses an expired link', async () => {
    const account = await createAccount({ password: 'hash' })
    const code = (await issueIdentityLink(env.app, account, 'google', `sub-${uid()}`, '/my'))!
    await env.admin.updateTable('pt_auth_code').set({ expires_at: new Date(Date.now() - 1000) }).where('user_id', '=', account.id).execute()
    expect(await confirmIdentityLink(env.app, code)).toBeNull()
    expect(await identitiesOf(account.id)).toEqual([])
  })

  it('refuses the link once the account has another address than the one it was mailed to', async () => {
    const account = await createAccount({ password: 'hash' })
    const code = (await issueIdentityLink(env.app, account, 'google', `sub-${uid()}`, '/my'))!
    await env.admin.updateTable('users').set({ email: testEmail(env, 'moved') }).where('id', '=', account.id).execute()
    expect(await confirmIdentityLink(env.app, code)).toBeNull()
    expect(await identitiesOf(account.id)).toEqual([])
  })

  it('sends one account only so many links an hour', async () => {
    const account = await createAccount({ password: 'hash' })
    const other = await createAccount({ password: 'hash' })
    for (let i = 0; i < IDENTITY_LINKS_PER_HOUR; i++) expect(await issueIdentityLink(env.app, account, 'google', `sub-${uid()}`, '/my')).toBeTruthy()
    expect(await issueIdentityLink(env.app, account, 'google', `sub-${uid()}`, '/my')).toBeNull()
    expect(await issueIdentityLink(env.app, other, 'google', `sub-${uid()}`, '/my')).toBeTruthy()
    await env.admin.updateTable('pt_auth_code').set({ created_at: new Date(Date.now() - 3_700_000) }).where('user_id', '=', account.id).execute()
    expect(await issueIdentityLink(env.app, account, 'google', `sub-${uid()}`, '/my')).toBeTruthy()
  })
})

// A connected app of the oauth layer: a client the account consented to in a
// site, with a token family holding an access and a refresh token.
async function connectApp(userId: string, orgId: string) {
  const clientId = `client-${uid()}`
  clients.push(clientId)
  const later = new Date(Date.now() + DAY)
  await sql`INSERT INTO oauth_clients (client_id, client_name, redirect_uris) VALUES (${clientId}, 'Test app', ARRAY['https://app.example/cb'])`.execute(env.admin)
  const family = (await sql<{ family_id: string }>`INSERT INTO oauth_token_families (family_id, user_id, client_id) VALUES (gen_random_uuid(), ${userId}, ${clientId}) RETURNING family_id`.execute(env.admin)).rows[0]!.family_id
  await sql`INSERT INTO oauth_access_tokens (token_hash, client_id, user_id, scope, resource, family_id, expires) VALUES (${uid() + uid()}, ${clientId}, ${userId}, 'x', 'https://r.example', ${family}, ${later})`.execute(env.admin)
  await sql`INSERT INTO oauth_refresh_tokens (token_hash, client_id, user_id, scope, resource, family_id, expires) VALUES (${uid() + uid()}, ${clientId}, ${userId}, 'x', 'https://r.example', ${family}, ${later})`.execute(env.admin)
  await sql`INSERT INTO oauth_consents (client_id, user_id, resource, scope, org_id) VALUES (${clientId}, ${userId}, 'https://r.example', 'x', ${orgId})`.execute(env.admin)
  return { clientId, family }
}

// What the oauth layer's bearer check and token endpoint read.
async function appState(userId: string) {
  const live = async (table: string) => Number((await sql<{ n: string }>`SELECT count(*) AS n FROM ${sql.table(table)} WHERE user_id = ${userId} AND NOT revoked`.execute(env.admin)).rows[0]!.n)
  return { families: await live('oauth_token_families'), access: await live('oauth_access_tokens'), refresh: await live('oauth_refresh_tokens'), consents: await live('oauth_consents') }
}

describe('resetAdminAccess', () => {
  it('clears a pending change of address along with the password, sign-ins and links', async () => {
    const account = await createAccount({ password: 'hash' })
    const token = uid()
    await env.admin.updateTable('users').set({ pending_email: 'thief@test.example', email_change_token: token }).where('id', '=', account.id).execute()
    await env.admin.insertInto('sessions').values({ user_id: account.id, client: 'web', refresh_token_hash: uid(), expires_at: new Date(Date.now() + DAY) } as never).execute()
    await env.admin.insertInto('user_identities').values({ user_id: account.id, provider: 'google', subject: uid() }).execute()
    await resetAdminAccess(env.app, account.id)
    expect(await env.admin.selectFrom('users').select(['password', 'pending_email', 'email_change_token']).where('id', '=', account.id).executeTakeFirstOrThrow()).toEqual({ password: null, pending_email: null, email_change_token: null })
    expect(await env.admin.selectFrom('users').select('id').where('email_change_token', '=', token).execute()).toEqual([])
    expect(await env.admin.selectFrom('sessions').select('id').where('user_id', '=', account.id).execute()).toEqual([])
    expect(await identitiesOf(account.id)).toEqual([])
  })

  it('revokes every token of the account\'s connected apps on the plain request connection, and nobody else\'s', async () => {
    const { orgId } = await createSite(env)
    const account = await createAccount({ password: 'hash' })
    const bystander = await createAccount({ password: 'hash' })
    await connectApp(account.id, orgId)
    await connectApp(account.id, orgId)
    await connectApp(bystander.id, orgId)
    await resetAdminAccess(env.app, account.id)
    expect(await appState(account.id)).toMatchObject({ families: 0, access: 0, refresh: 0 })
    expect(await appState(bystander.id)).toEqual({ families: 1, access: 1, refresh: 1, consents: 1 })
    const reasons = await sql<{ revoked_reason: string }>`SELECT revoked_reason FROM oauth_token_families WHERE user_id = ${account.id}`.execute(env.admin)
    expect(reasons.rows.map(r => r.revoked_reason)).toEqual(['access_reset', 'access_reset'])
  })

  it('revokes them inside a site\'s transaction too, with the consent given in that site', async () => {
    const { orgId } = await createSite(env)
    const account = await createAccount({ password: 'hash' })
    await connectApp(account.id, orgId)
    await withOrg(env.app, orgId, tx => resetAdminAccess(tx, account.id))
    expect(await appState(account.id)).toEqual({ families: 0, access: 0, refresh: 0, consents: 0 })
  })

  it('leaves the worker no job for an account that never had a connected app', async () => {
    const account = await createAccount({ password: 'hash' })
    await resetAdminAccess(env.app, account.id)
    expect(await env.admin.selectFrom('pt_job').select('id').where('type', '=', 'revoke_oauth_consents').where(sql<boolean>`payload->>'userId' = ${account.id}`).execute()).toEqual([])
  })

  it('leaves the worker a job that revokes the consents given in other sites, but not one given since', async () => {
    const here = await createSite(env)
    const elsewhere = await createSite(env)
    const account = await createAccount({ password: 'hash' })
    await connectApp(account.id, here.orgId)
    const other = await connectApp(account.id, elsewhere.orgId)
    await withOrg(env.app, here.orgId, tx => resetAdminAccess(tx, account.id))
    expect(await appState(account.id)).toMatchObject({ families: 0, consents: 1 })

    const job = await env.admin.selectFrom('pt_job').select(['payload', 'status']).where('type', '=', 'revoke_oauth_consents').where(sql<boolean>`payload->>'userId' = ${account.id}`).executeTakeFirstOrThrow()
    expect(job.status).toBe('pending')
    const before = new Date((job.payload as { before: string }).before)
    const later = await connectApp(account.id, elsewhere.orgId)
    await sql`UPDATE oauth_consents SET updated = ${new Date(before.getTime() + 1000)} WHERE client_id = ${later.clientId}`.execute(env.admin)

    expect(await revokeOAuthConsents(env.admin, env.app, account.id, before)).toBe(1)
    const live = await sql<{ client_id: string }>`SELECT client_id FROM oauth_consents WHERE user_id = ${account.id} AND NOT revoked`.execute(env.admin)
    expect(live.rows.map(r => r.client_id)).toEqual([later.clientId])
    expect(other.clientId).not.toBe(later.clientId)
  })
})
