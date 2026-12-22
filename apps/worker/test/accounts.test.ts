import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail, deleteAccountIfUnused, deleteAccountOnRequest, syncAccountContacts } from '@prayertools/shared/accounts'
import { claimEmailChannel, primaryEmailOf, setConsent, upsertContact } from '@prayertools/shared/crm'
import { createWebSignup, verifySubscription } from '@prayertools/shared/subscriptions'
import { syncLinkedContacts } from '../src/daily/accounts'
import { deleteUnusedAccounts, expireIdleDevices } from '../src/daily/retention'
import { DAY } from '../src/util'
import { cleanup, closeEnv, createCampaign, createSite, createSubscriber, testCtx, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

// A verified web signup on the RLS connection, as the public server makes it.
async function signUp(orgId: string, campaignId: string, email: string, language = 'en') {
  return await withOrg(env.app, orgId, async (tx) => {
    const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
    const res = await createWebSignup(tx, { campaign, email, name: 'Ruth', language, timezone: 'UTC', commitments: [], consents: {}, preVerified: true, capture: { surface: 'test', source: 'test' } })
    return { subscriptionId: res.subscription.id, contactId: res.contactId }
  })
}

async function contactOf(orgId: string, contactId: string) {
  return await withOrg(env.app, orgId, async tx => ({
    row: await tx.selectFrom('records_entries').select(['name', 'user_id']).where('id', '=', contactId).executeTakeFirstOrThrow(),
    email: await primaryEmailOf(tx, contactId)
  }))
}

describe('accounts', () => {
  it('creates the account only once the address is verified, then links the subscription and contact', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const email = testEmail(env)
    const res = await withOrg(env.app, orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      return await createWebSignup(tx, { campaign, email, name: 'Ruth', language: 'en', timezone: 'UTC', commitments: [], consents: {}, capture: { surface: 'test', source: 'test' } })
    })
    let account = await accountByEmail(env.admin, email)
    expect(account).toBeNull()
    expect(res.userId).toBeNull()
    expect(res.subscription.user_id).toBeNull()
    expect((await contactOf(orgId, res.contactId)).row.user_id).toBeNull()

    const verified = await withOrg(env.app, orgId, tx => verifySubscription(tx, res.verifyToken!))
    account = await accountByEmail(env.admin, email)
    expect(account).toMatchObject({ verified: true, display_name: 'Ruth', language: 'en' })
    expect(verified!.user_id).toBe(account!.id)
    expect((await contactOf(orgId, res.contactId)).row.user_id).toBe(account!.id)
  })

  it('keeps the language of the signup that created the account', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    const email = testEmail(env)
    await signUp(a.orgId, await createCampaign(env, a.orgId, { endMode: 'none' }), email, 'fr')
    await signUp(b.orgId, await createCampaign(env, b.orgId, { endMode: 'none' }), email, 'de')
    expect((await accountByEmail(env.admin, email))!.language).toBe('fr')
  })

  it('refuses a confirmation link once the contact has another address than the one it was mailed to', async () => {
    const other = await createSite(env)
    const owner = testEmail(env, 'owner')
    await signUp(other.orgId, await createCampaign(env, other.orgId, { endMode: 'none' }), owner)
    const account = (await accountByEmail(env.admin, owner))!

    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const res = await withOrg(env.app, orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      return await createWebSignup(tx, { campaign, email: testEmail(env), name: 'Ruth', language: 'en', timezone: 'UTC', commitments: [], consents: {}, capture: { surface: 'test', source: 'test' } })
    })
    // The site's team gives the unverified contact the owner's address, as a CRM edit does.
    await withOrg(env.app, orgId, async (tx) => {
      const channel = await claimEmailChannel(tx, owner)
      await tx.updateTable('crm_contact_channels').set({ channel_id: channel.id }).where('record_id', '=', res.contactId).execute()
    })

    expect(await withOrg(env.app, orgId, tx => verifySubscription(tx, res.verifyToken!))).toBeNull()
    const sub = await withOrg(env.app, orgId, tx => tx.selectFrom('pt_subscription').select(['verified_at', 'user_id']).where('id', '=', res.subscription.id).executeTakeFirstOrThrow())
    expect(sub).toEqual({ verified_at: null, user_id: null })
    expect(await env.admin.selectFrom('pt_subscription').select('id').where('user_id', '=', account.id).where('org_id', '=', orgId).execute()).toEqual([])
  })

  it('gives the same address one account across sites and copies its name and address to every contact', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    const email = testEmail(env)
    const subA = await signUp(a.orgId, await createCampaign(env, a.orgId, { endMode: 'none' }), email)
    const subB = await signUp(b.orgId, await createCampaign(env, b.orgId, { endMode: 'none' }), email)
    const account = (await accountByEmail(env.admin, email))!
    expect((await contactOf(a.orgId, subA.contactId)).row.user_id).toBe(account.id)
    expect((await contactOf(b.orgId, subB.contactId)).row.user_id).toBe(account.id)

    await withOrg(env.app, a.orgId, async (tx) => {
      const ch = await primaryEmailOf(tx, subA.contactId)
      await setConsent(tx, ch!.channelId, 'site_updates', true, { wording: { key: 'consent.site_updates' }, surface: 'test', source: 'test' })
    })
    const next = `n-${uid()}@test.example`
    env.emails.push(next)
    await env.admin.updateTable('users').set({ display_name: 'Ruth Moabite', email: next }).where('id', '=', account.id).execute()
    await syncAccountContacts(env.app, [a.orgId, b.orgId], { ...account, display_name: 'Ruth Moabite', email: next })

    for (const [orgId, contactId] of [[a.orgId, subA.contactId], [b.orgId, subB.contactId]] as const) {
      const c = await contactOf(orgId, contactId)
      expect(c.row.name).toBe('Ruth Moabite')
      expect(c.email?.email).toBe(next)
      expect(c.email?.verified).toBe(true)
    }
    const consent = await withOrg(env.app, a.orgId, async (tx) => {
      const ch = await primaryEmailOf(tx, subA.contactId)
      const old = await tx.selectFrom('crm_channels').select('id').where('normalized_value', '=', email).execute()
      return { granted: await tx.selectFrom('crm_channel_consents').select('status').where('channel_id', '=', ch!.channelId).where('purpose', '=', 'site_updates').executeTakeFirst(), old }
    })
    expect(consent.granted?.status).toBe('opt_in')
    expect(consent.old).toHaveLength(0)
  })

  it('clears a password nobody proved once the address is proved through prayer.tools', async () => {
    const { orgId } = await createSite(env)
    const email = testEmail(env)
    const created = await env.admin.insertInto('users').values({ email, display_name: 'Squatter', password: 'hash', verified: false }).returning('id').executeTakeFirstOrThrow()
    await env.admin.insertInto('sessions').values({ user_id: created.id, client: 'web', refresh_token_hash: uid(), expires_at: new Date(Date.now() + DAY) } as never).execute()
    await env.admin.insertInto('user_identities').values({ user_id: created.id, provider: 'google', subject: uid() }).execute()
    await createSubscriber(env, orgId, await createCampaign(env, orgId, { endMode: 'none' }), { email })
    const row = await env.admin.selectFrom('users').select(['verified', 'password']).where('id', '=', created.id).executeTakeFirstOrThrow()
    expect(row).toEqual({ verified: true, password: null })
    expect(await env.admin.selectFrom('sessions').select('id').where('user_id', '=', created.id).execute()).toHaveLength(0)
    expect(await env.admin.selectFrom('user_identities').select('id').where('user_id', '=', created.id).execute()).toHaveLength(0)
  })

  it('does not name an account from an unverified signup', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const email = testEmail(env)
    await withOrg(env.app, orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      await createWebSignup(tx, { campaign, email, name: '', language: 'en', timezone: 'UTC', commitments: [], consents: {}, preVerified: true, capture: { surface: 'test', source: 'test' } })
    })
    const other = await createSite(env)
    const otherCampaignId = await createCampaign(env, other.orgId, { endMode: 'none' })
    await withOrg(env.app, other.orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', otherCampaignId).executeTakeFirstOrThrow()
      await createWebSignup(tx, { campaign, email, name: 'Impostor', language: 'en', timezone: 'UTC', commitments: [], consents: {}, capture: { surface: 'test', source: 'test' } })
    })
    expect((await accountByEmail(env.admin, email))!.display_name).toBe('')
  })

  it('catches up contacts whose account changed elsewhere', async () => {
    const { orgId } = await createSite(env)
    const email = testEmail(env)
    const sub = await createSubscriber(env, orgId, await createCampaign(env, orgId, { endMode: 'none' }), { email })
    const account = (await accountByEmail(env.admin, email))!
    await env.admin.updateTable('users').set({ display_name: 'Naomi' }).where('id', '=', account.id).execute()
    const ctx = testCtx(env)
    expect((await syncLinkedContacts(ctx, ctx.log)).synced).toBeGreaterThanOrEqual(1)
    expect((await contactOf(orgId, sub.contactId)).row.name).toBe('Naomi')
  })

  it('does not count a contact as due again once its trimmed name matches', async () => {
    const { orgId } = await createSite(env)
    const email = testEmail(env)
    const sub = await createSubscriber(env, orgId, await createCampaign(env, orgId, { endMode: 'none' }), { email })
    const account = (await accountByEmail(env.admin, email))!
    await env.admin.updateTable('users').set({ display_name: `  ${'N'.repeat(250)}  ` }).where('id', '=', account.id).execute()
    const ctx = testCtx(env)
    await syncLinkedContacts(ctx, ctx.log)
    expect((await contactOf(orgId, sub.contactId)).row.name).toBe('N'.repeat(200))
    expect((await syncLinkedContacts(ctx, ctx.log)).synced).toBe(0)
  })

  it('expires idle app devices and removes the anonymous account they leave, keeping its subscription', async () => {
    const { orgId } = await createSite(env)
    const old = new Date(Date.now() - 400 * DAY)
    const install = async (lastSeen: Date) => {
      const user = await env.admin.insertInto('users').values({ email: null, display_name: '', created: old }).returning('id').executeTakeFirstOrThrow()
      env.accounts.push(user.id)
      await env.admin.insertInto('pt_user_device').values({ user_id: user.id, credential_hash: uid(), created_at: old, last_seen_at: lastSeen }).execute()
      const sub = await withOrg(env.admin, orgId, tx => tx.insertInto('pt_subscription').values({ user_id: user.id, email: false, app_synced_at: new Date(), language: 'en', timezone: 'UTC', referral_code: uid().slice(0, 6) }).returning('id').executeTakeFirstOrThrow())
      return { userId: user.id, subscriptionId: sub.id }
    }
    const gone = await install(old)
    const kept = await install(new Date())
    const ctx = testCtx(env)
    expect(await expireIdleDevices(ctx, ctx.log)).toMatchObject({ devices: 1, released: 1 })
    await deleteUnusedAccounts(ctx)
    const users = await env.admin.selectFrom('users').select('id').where('id', 'in', [gone.userId, kept.userId]).execute()
    expect(users.map(u => u.id)).toEqual([kept.userId])
    const subs = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select(['id', 'user_id']).where('id', 'in', [gone.subscriptionId, kept.subscriptionId]).orderBy('created_at').execute())
    expect(subs).toHaveLength(2)
    expect(subs.find(r => r.id === gone.subscriptionId)!.user_id).toBeNull()
    expect(subs.find(r => r.id === kept.subscriptionId)!.user_id).toBe(kept.userId)
  })

  it('deletes an account only when nothing uses it', async () => {
    const { orgId } = await createSite(env)
    const email = testEmail(env)
    const sub = await createSubscriber(env, orgId, await createCampaign(env, orgId, { endMode: 'none' }), { email })
    const account = (await accountByEmail(env.admin, email))!
    expect(await env.admin.transaction().execute(tx => deleteAccountIfUnused(tx, account.id))).toBe(false)
    await withOrg(env.admin, orgId, async (tx) => {
      await tx.deleteFrom('pt_subscription').where('id', '=', sub.subscriptionId).execute()
      await tx.updateTable('records_entries').set({ user_id: null }).where('id', '=', sub.contactId).execute()
    })
    await env.admin.insertInto('memberships').values({ user_id: account.id, org_id: orgId }).execute()
    expect(await env.admin.transaction().execute(tx => deleteAccountIfUnused(tx, account.id))).toBe(false)
    await env.admin.deleteFrom('memberships').where('user_id', '=', account.id).execute()
    await env.admin.insertInto('user_identities').values({ user_id: account.id, provider: 'google', subject: uid() }).execute()
    expect(await env.admin.transaction().execute(tx => deleteAccountIfUnused(tx, account.id))).toBe(false)
    await env.admin.deleteFrom('user_identities').where('user_id', '=', account.id).execute()
    expect(await env.admin.transaction().execute(tx => deleteAccountIfUnused(tx, account.id))).toBe(true)
  })

  // An account a public Google / Apple sign-in made.
  async function socialAccount(created = new Date()) {
    const email = testEmail(env)
    const user = await env.admin.insertInto('users').values({ email, display_name: 'Ruth', verified: true, created }).returning('id').executeTakeFirstOrThrow()
    await env.admin.insertInto('user_identities').values({ user_id: user.id, provider: 'google', subject: uid(), email }).execute()
    await env.admin.insertInto('user_identities').values({ user_id: user.id, provider: 'apple', subject: uid(), email }).execute()
    return user.id
  }

  it('sweeps an old account with nothing, but keeps one with only a Google identity', async () => {
    const created = new Date(Date.now() - 2 * DAY)
    const email = testEmail(env)
    const bare = await env.admin.insertInto('users').values({ email, display_name: '', verified: true, created }).returning('id').executeTakeFirstOrThrow()
    const linked = await env.admin.insertInto('users').values({ email: testEmail(env), display_name: 'Ruth', verified: true, created }).returning('id').executeTakeFirstOrThrow()
    await env.admin.insertInto('user_identities').values({ user_id: linked.id, provider: 'google', subject: uid() }).execute()
    await deleteUnusedAccounts(testCtx(env))
    const users = await env.admin.selectFrom('users').select('id').where('id', 'in', [bare.id, linked.id]).execute()
    expect(users.map(u => u.id)).toEqual([linked.id])
    expect(await env.admin.selectFrom('user_identities').select('id').where('user_id', '=', linked.id).execute()).toHaveLength(1)
  })

  it('deletes an account signed in with Google / Apple on request, with its links, sign-ins and codes', async () => {
    const userId = await socialAccount()
    const later = new Date(Date.now() + DAY)
    await env.admin.insertInto('pt_account_session').values([
      { user_id: userId, host: '.localhost', token_hash: uid(), expires_at: later },
      { user_id: userId, host: 'custom.example', token_hash: uid(), expires_at: later }
    ]).execute()
    await env.admin.insertInto('pt_auth_code').values({ user_id: userId, purpose: 'sign_in', code_hash: uid(), expires_at: later }).execute()
    await env.admin.insertInto('sessions').values({ user_id: userId, client: 'web', refresh_token_hash: uid(), expires_at: later } as never).execute()
    expect(await deleteAccountOnRequest(env.app, userId)).toEqual({ deleted: true })
    expect(await env.admin.selectFrom('users').select('id').where('id', '=', userId).execute()).toHaveLength(0)
    for (const table of ['user_identities', 'pt_account_session', 'pt_auth_code', 'sessions'] as const) {
      expect(await env.admin.selectFrom(table).select('id').where('user_id', '=', userId).execute()).toHaveLength(0)
    }
  })

  it('keeps an account asked to be deleted while it is in use, and says why', async () => {
    const { orgId } = await createSite(env)
    const cases: [string, (userId: string) => Promise<unknown>][] = [
      ['operator', id => env.admin.updateTable('users').set({ is_admin: true }).where('id', '=', id).execute()],
      ['team', id => env.admin.insertInto('memberships').values({ user_id: id, org_id: orgId }).execute()],
      ['app', id => env.admin.insertInto('pt_user_device').values({ user_id: id, credential_hash: uid() }).execute()],
      ['admin_sign_in', id => env.admin.updateTable('users').set({ password: 'hash' }).where('id', '=', id).execute()],
      ['admin_sign_in', id => sql`UPDATE user_identities SET refresh_token_enc = 'enc' WHERE user_id = ${id} AND provider = 'apple'`.execute(env.admin)],
      ['records', id => withOrg(env.admin, orgId, tx => tx.insertInto('records_entries').values({ record_type: 'contacts', name: 'Boaz', created_by: id }).execute())]
    ]
    for (const [reason, use] of cases) {
      const userId = await socialAccount()
      await use(userId)
      expect(await deleteAccountOnRequest(env.app, userId)).toEqual({ deleted: false, reason })
      expect(await env.admin.selectFrom('users').select('id').where('id', '=', userId).execute()).toHaveLength(1)
    }
  })
})

describe('address lookups', () => {
  it('stay in the current site on the admin connection too', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    const email = testEmail(env)
    const inA = await withOrg(env.admin, a.orgId, tx => upsertContact(tx, { email, name: 'Ruth' }))
    const inB = await withOrg(env.admin, b.orgId, tx => upsertContact(tx, { email, name: 'Ruth' }))
    expect(inB.created).toBe(true)
    expect(inB.contactId).not.toBe(inA.contactId)
    expect(inB.channelId).not.toBe(inA.channelId)
    const channels = await env.admin.selectFrom('crm_channels').select(['id', 'org_id']).where('id', 'in', [inA.channelId, inB.channelId]).execute()
    expect(Object.fromEntries(channels.map(c => [c.id, c.org_id]))).toEqual({ [inA.channelId]: a.orgId, [inB.channelId]: b.orgId })
    expect((await withOrg(env.admin, b.orgId, tx => claimEmailChannel(tx, email))).id).toBe(inB.channelId)
  })
})
