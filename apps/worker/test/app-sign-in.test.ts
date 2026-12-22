import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail, createAnonymousAccount, type Account } from '@prayertools/shared/accounts'
import { appEmailSignIn, appSignIn, joinAppAccount, nameAppSubscription } from '@prayertools/shared/app-sign-in'
import { APP_EMAIL_ATTEMPTS, APP_EMAILS_PER_HOUR, issueAppEmailCode, takeAppEmailCode } from '@prayertools/shared/auth-codes'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

// A phone as `POST /v1/devices` registers it: an anonymous account and its device.
async function phone(): Promise<{ userId: string, deviceId: string }> {
  const userId = await createAnonymousAccount(env.admin)
  env.users.push(userId)
  const device = await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: hashToken(randomToken(32)) }).returning('id').executeTakeFirstOrThrow()
  return { userId, deviceId: device.id }
}

// The phone's app subscription on a new site, with a prayer time in a campaign there.
async function joinSite(userId: string): Promise<{ orgId: string, subscriptionId: string }> {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
  const sub = await withOrg(env.admin, orgId, tx => tx.insertInto('pt_subscription').values({
    user_id: userId, email: false, app_synced_at: new Date(), language: 'en', timezone: 'UTC', referral_code: uid()
  }).returning('id').executeTakeFirstOrThrow())
  await addCommitment(env, orgId, sub.id, campaignId, { startsOn: '2026-01-01' })
  return { orgId, subscriptionId: sub.id }
}

async function createAccount(values: { password?: string } = {}): Promise<Account> {
  const email = testEmail(env)
  await env.admin.insertInto('users').values({ email, display_name: 'Ruth', verified: true, ...values }).execute()
  return (await accountByEmail(env.admin, email))!
}

const profileFor = (email: string) => ({ subject: `sub-${uid()}`, email, name: 'Ruth', picture: null })

const ownerOf = async (orgId: string, subscriptionId: string) =>
  (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('user_id').where('id', '=', subscriptionId).executeTakeFirst()))?.user_id
const deviceUser = async (deviceId: string) =>
  (await env.admin.selectFrom('pt_user_device').select('user_id').where('id', '=', deviceId).executeTakeFirstOrThrow()).user_id
const userExists = async (id: string) => !!(await env.admin.selectFrom('users').select('id').where('id', '=', id).executeTakeFirst())
const identitiesOf = async (id: string) => await env.admin.selectFrom('user_identities').select('provider').where('user_id', '=', id).execute()

describe('signing in with Google or Apple in the app', () => {
  it('moves everything on the phone into the account and deletes the anonymous one', async () => {
    const p = await phone()
    const a = await joinSite(p.userId)
    const b = await joinSite(p.userId)
    const account = await createAccount()
    const res = await appSignIn(env.app, p.userId, 'google', profileFor(account.email!), null)
    expect(res).toMatchObject({ refused: null, account: { id: account.id } })
    expect(await ownerOf(a.orgId, a.subscriptionId)).toBe(account.id)
    expect(await ownerOf(b.orgId, b.subscriptionId)).toBe(account.id)
    expect(await deviceUser(p.deviceId)).toBe(account.id)
    expect(await userExists(p.userId)).toBe(false)
    expect(await identitiesOf(account.id)).toHaveLength(1)
  })

  it('refuses an account with admin access the login isn\'t linked to, and moves nothing', async () => {
    const p = await phone()
    const a = await joinSite(p.userId)
    const admin = await createAccount({ password: 'hash' })
    const res = await appSignIn(env.app, p.userId, 'google', profileFor(admin.email!), null)
    expect(res).toEqual({ account: null, refused: 'confirm_on_web' })
    expect(await ownerOf(a.orgId, a.subscriptionId)).toBe(p.userId)
    expect(await deviceUser(p.deviceId)).toBe(p.userId)
    expect(await identitiesOf(admin.id)).toHaveLength(0)
  })

  it('signs in to an account with admin access once the login is linked to it on the web', async () => {
    const p = await phone()
    const a = await joinSite(p.userId)
    const admin = await createAccount({ password: 'hash' })
    const profile = profileFor(admin.email!)
    await env.admin.insertInto('user_identities').values({ user_id: admin.id, provider: 'google', subject: profile.subject, email: admin.email! }).execute()
    const res = await appSignIn(env.app, p.userId, 'google', profile, null)
    expect(res).toMatchObject({ refused: null, account: { id: admin.id } })
    expect(await ownerOf(a.orgId, a.subscriptionId)).toBe(admin.id)
    expect(await deviceUser(p.deviceId)).toBe(admin.id)
  })

  it('refuses a phone already signed in to another account, and leaves it on that one', async () => {
    const p = await phone()
    const first = await createAccount()
    await appSignIn(env.app, p.userId, 'google', profileFor(first.email!), null)
    const second = await createAccount()
    const res = await appSignIn(env.app, first.id, 'apple', profileFor(second.email!), null)
    expect(res).toEqual({ account: null, refused: 'signed_in_elsewhere' })
    expect(await deviceUser(p.deviceId)).toBe(first.id)
  })

  it('writes nothing when it refuses a phone already signed in', async () => {
    const p = await phone()
    const first = await createAccount()
    await appSignIn(env.app, p.userId, 'google', profileFor(first.email!), null)
    // A login with no account yet: none is made for it.
    const newcomer = profileFor(testEmail(env))
    expect(await appSignIn(env.app, first.id, 'google', newcomer, null)).toEqual({ account: null, refused: 'signed_in_elsewhere' })
    expect(await accountByEmail(env.admin, newcomer.email)).toBeNull()
    expect(await env.admin.selectFrom('user_identities').select('id').where('subject', '=', newcomer.subject).execute()).toHaveLength(0)
    // A login for another account by its address: it isn't linked to it.
    const other = await createAccount()
    expect(await appSignIn(env.app, first.id, 'apple', profileFor(other.email!), null)).toEqual({ account: null, refused: 'signed_in_elsewhere' })
    expect(await identitiesOf(other.id)).toHaveLength(0)
  })

  it('links a second provider to the account the phone is signed in to', async () => {
    const p = await phone()
    const account = await createAccount()
    await appSignIn(env.app, p.userId, 'google', profileFor(account.email!), null)
    const res = await appSignIn(env.app, account.id, 'apple', profileFor(account.email!), null)
    expect(res).toMatchObject({ refused: null, account: { id: account.id } })
    expect((await identitiesOf(account.id)).map(i => i.provider).sort()).toEqual(['apple', 'google'])
  })

  it('lets a phone sign in again to the account it already acts for', async () => {
    const p = await phone()
    const account = await createAccount()
    const profile = profileFor(account.email!)
    await appSignIn(env.app, p.userId, 'google', profile, null)
    const res = await appSignIn(env.app, account.id, 'google', profile, null)
    expect(res).toMatchObject({ refused: null, account: { id: account.id } })
    expect(await deviceUser(p.deviceId)).toBe(account.id)
  })

  it('finishes a sign-in that stopped partway when it is repeated', async () => {
    const p = await phone()
    const a = await joinSite(p.userId)
    const b = await joinSite(p.userId)
    const account = await createAccount()
    // As a failure on site b leaves it: site a moved, the phone still anonymous.
    await withOrg(env.admin, a.orgId, tx => tx.updateTable('pt_subscription').set({ user_id: account.id }).where('id', '=', a.subscriptionId).execute())
    await joinAppAccount(env.app, p.userId, account)
    expect(await ownerOf(a.orgId, a.subscriptionId)).toBe(account.id)
    expect(await ownerOf(b.orgId, b.subscriptionId)).toBe(account.id)
    expect(await deviceUser(p.deviceId)).toBe(account.id)
    expect(await userExists(p.userId)).toBe(false)
  })
})

describe('a site joined in the app after signing in', () => {
  const contactOf = async (orgId: string, subscriptionId: string) =>
    (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('contact_id').where('id', '=', subscriptionId).executeTakeFirstOrThrow())).contact_id

  it('gives the subscription a contact linked to the account', async () => {
    const account = await createAccount()
    const site = await joinSite(account.id)
    const named = await withOrg(env.app, site.orgId, tx => nameAppSubscription(tx, site.subscriptionId, account.id))
    expect(named).toBe(true)
    const contactId = await contactOf(site.orgId, site.subscriptionId)
    expect(contactId).not.toBeNull()
    const contact = await withOrg(env.admin, site.orgId, tx => tx.selectFrom('records_entries').select('user_id').where('id', '=', contactId!).executeTakeFirstOrThrow())
    expect(contact.user_id).toBe(account.id)
  })

  it('leaves an anonymous phone\'s subscription without a contact', async () => {
    const p = await phone()
    const site = await joinSite(p.userId)
    const named = await withOrg(env.app, site.orgId, tx => nameAppSubscription(tx, site.subscriptionId, p.userId))
    expect(named).toBe(false)
    expect(await contactOf(site.orgId, site.subscriptionId)).toBeNull()
  })
})

describe('signing in with an emailed code in the app', () => {
  const wrong = (code: string) => code === '000000' ? '111111' : '000000'

  it('moves the phone into the address\'s account, with its requests to hear when a campaign runs again', async () => {
    const p = await phone()
    const a = await joinSite(p.userId)
    const campaign = await createCampaign(env, a.orgId)
    const both = await createCampaign(env, a.orgId)
    const account = await createAccount({ password: 'hash' })
    await withOrg(env.app, a.orgId, tx => tx.insertInto('pt_app_notify_request').values([
      { user_id: p.userId, campaign_id: campaign, language: 'en' },
      { user_id: p.userId, campaign_id: both, language: 'en' },
      { user_id: account.id, campaign_id: both, language: 'en' }
    ]).execute())
    const code = (await issueAppEmailCode(env.app, p.userId, account.email!)).code!
    expect(code).toMatch(/^\d{6}$/)
    expect(await takeAppEmailCode(env.app, p.userId, account.email!, code)).toBe(true)
    expect(await appEmailSignIn(env.app, p.userId, account.email!, null)).toMatchObject({ refused: null, account: { id: account.id } })
    expect(await ownerOf(a.orgId, a.subscriptionId)).toBe(account.id)
    expect(await deviceUser(p.deviceId)).toBe(account.id)
    expect(await userExists(p.userId)).toBe(false)
    const requests = await withOrg(env.admin, a.orgId, tx => tx.selectFrom('pt_app_notify_request').select(['user_id', 'campaign_id']).where('org_id', '=', a.orgId).execute())
    expect(requests.map(r => r.user_id)).toEqual([account.id, account.id])
    expect(new Set(requests.map(r => r.campaign_id))).toEqual(new Set([campaign, both]))
  })

  it('makes a verified account for a new address, and refuses a second address after that', async () => {
    const p = await phone()
    const a = await joinSite(p.userId)
    const email = testEmail(env)
    const { account } = await appEmailSignIn(env.app, p.userId, email, 'fr')
    expect(account).toMatchObject({ email, verified: true })
    expect(await ownerOf(a.orgId, a.subscriptionId)).toBe(account!.id)
    expect(await appEmailSignIn(env.app, account!.id, testEmail(env), null)).toEqual({ account: null, refused: 'signed_in_elsewhere' })
  })

  it('takes a code once, only from the phone that asked, and not after too many wrong ones', async () => {
    const p = await phone()
    const other = await phone()
    const email = testEmail(env)
    const first = (await issueAppEmailCode(env.app, p.userId, email)).code!
    expect(await takeAppEmailCode(env.app, other.userId, email, first)).toBe(false)
    expect(await takeAppEmailCode(env.app, p.userId, testEmail(env), first)).toBe(false)
    expect(await takeAppEmailCode(env.app, p.userId, email, wrong(first))).toBe(false)
    expect(await takeAppEmailCode(env.app, p.userId, email, first)).toBe(true)
    expect(await takeAppEmailCode(env.app, p.userId, email, first)).toBe(false)
    const second = (await issueAppEmailCode(env.app, p.userId, email)).code!
    for (let i = 0; i < APP_EMAIL_ATTEMPTS; i++) expect(await takeAppEmailCode(env.app, p.userId, email, wrong(second))).toBe(false)
    expect(await takeAppEmailCode(env.app, p.userId, email, second)).toBe(false)
  })

  it('sends one address a limited number of codes, whichever phones ask', async () => {
    const email = testEmail(env)
    for (let i = 0; i < APP_EMAILS_PER_HOUR; i++) expect(await issueAppEmailCode(env.app, (await phone()).userId, email)).toMatchObject({ code: expect.any(String) })
    const sentAgo = (ms: number) => env.admin.updateTable('pt_auth_code').set({ created_at: new Date(Date.now() - ms) }).where('email', '=', email).execute()
    await sentAgo(20 * 60_000)
    const refused = await issueAppEmailCode(env.app, (await phone()).userId, email.toUpperCase())
    expect(refused.code).toBeNull()
    expect(refused.retryAfter).toBeGreaterThan(39 * 60)
    expect(refused.retryAfter).toBeLessThanOrEqual(40 * 60)
    await sentAgo(61 * 60_000)
    expect((await issueAppEmailCode(env.app, (await phone()).userId, email)).code).not.toBeNull()
  })

  it('still counts the codes of accounts deleted since they asked', async () => {
    const email = testEmail(env)
    const askers: string[] = []
    for (let i = 0; i < APP_EMAILS_PER_HOUR; i++) {
      const { userId } = await phone()
      askers.push(userId)
      expect((await issueAppEmailCode(env.app, userId, email)).code).not.toBeNull()
    }
    await env.admin.deleteFrom('users').where('id', 'in', askers).execute()
    expect((await issueAppEmailCode(env.app, (await phone()).userId, email)).code).toBeNull()
    await env.admin.deleteFrom('pt_auth_code').where('email', '=', email).execute()
  })
})
