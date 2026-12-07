// Signup trusts only the address that was confirmed: contacts match by their
// primary email, a confirmed subscription vouches for its own address only,
// links to an account are never moved, and mail goes to the plain address.
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail, accountById, linkContactToAccount, linkSubscriptionToAccount } from '@prayertools/shared/accounts'
import { claimEmailChannel, contactsByEmail, findContactByEmail, markChannelVerified, primaryEmailOf, replaceContactEmail, upsertContact } from '@prayertools/shared/crm'
import { suppress } from '@prayertools/shared/email/suppression'
import { CAMPAIGN_AUDIENCE_PREFIX, ptMarketingHost } from '@prayertools/shared/marketing-host'
import { createWebSignup, reissueVerifyToken, signupTarget, VERIFY_TOKEN_DAYS, verifySubscription } from '@prayertools/shared/subscriptions'
import { runReminderSweep } from '../src/reminders'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, testCtx, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

// A web signup on the RLS connection, as the public server makes it.
async function signUp(orgId: string, campaignId: string, email: string, opts: { preVerified?: boolean, language?: string } = {}) {
  return await withOrg(env.app, orgId, async (tx) => {
    const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
    return await createWebSignup(tx, { campaign, email, name: 'Ruth', language: opts.language ?? 'en', timezone: 'UTC', commitments: [], consents: {}, preVerified: opts.preVerified, capture: { surface: 'test', source: 'test' } })
  })
}

// The site's team adds a second address to a contact, as a CRM edit could.
async function addSecondEmail(orgId: string, contactId: string, email: string) {
  await withOrg(env.app, orgId, async (tx) => {
    const channel = await claimEmailChannel(tx, email)
    await tx.insertInto('crm_contact_channels').values({ record_id: contactId, channel_id: channel.id, field_key: 'contact_email', is_primary: false, sort_order: 1 }).execute()
  })
}

// The contact's address becomes another one, as a CRM edit or a copy that failed leaves it.
async function changeAddress(orgId: string, contactId: string, email: string) {
  await withOrg(env.app, orgId, async (tx) => {
    const channel = await claimEmailChannel(tx, email)
    await tx.updateTable('crm_contact_channels').set({ channel_id: channel.id }).where('record_id', '=', contactId).execute()
  })
}

async function emailsOf(orgId: string, contactId: string) {
  return await withOrg(env.app, orgId, tx => tx
    .selectFrom('crm_contact_channels as cc')
    .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
    .select(['ch.normalized_value as email', 'cc.is_primary as primary'])
    .where('cc.record_id', '=', contactId)
    .where('ch.channel_type', '=', 'email')
    .orderBy('ch.normalized_value')
    .execute())
}

async function subscription(orgId: string, id: string) {
  return await withOrg(env.app, orgId, tx => tx.selectFrom('pt_subscription').selectAll().where('id', '=', id).executeTakeFirstOrThrow())
}

async function linkedAccount(orgId: string, contactId: string) {
  return (await withOrg(env.app, orgId, tx => tx.selectFrom('records_entries').select('user_id').where('id', '=', contactId).executeTakeFirstOrThrow())).user_id
}

describe('the address a signup is matched and trusted by', () => {
  it('matches a contact by its primary email, never by a second address', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const owner = testEmail(env, 'owner')
    const second = testEmail(env, 'second')
    const first = await signUp(orgId, campaignId, owner, { preVerified: true })
    await addSecondEmail(orgId, first.contactId, second)

    await withOrg(env.app, orgId, async (tx) => {
      expect((await findContactByEmail(tx, owner))?.contactId).toBe(first.contactId)
      expect(await findContactByEmail(tx, second)).toBeNull()
      const other = await upsertContact(tx, { email: second, source: 'test' })
      expect(other.created).toBe(true)
      expect(other.contactId).not.toBe(first.contactId)
    })
  })

  it('signs up a confirmed contact\'s second address as new and unconfirmed, with a confirmation link', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const owner = testEmail(env, 'owner')
    const victim = testEmail(env, 'victim')
    const first = await signUp(orgId, campaignId, owner, { preVerified: true })
    const account = (await accountByEmail(env.admin, owner))!
    await addSecondEmail(orgId, first.contactId, victim)

    expect((await withOrg(env.app, orgId, tx => signupTarget(tx, victim))).subscription).toBeNull()
    const res = await signUp(orgId, campaignId, victim, { language: 'fr' })
    expect(res.newSubscription).toBe(true)
    expect(res.verifyToken).toBeTruthy()
    expect(res.verifiedNow).toBe(false)
    expect(res.userId).toBeNull()
    expect(res.subscription).toMatchObject({ verified_at: null, user_id: null, verify_email: victim })
    expect(res.subscription.id).not.toBe(first.subscription.id)
    expect(res.contactId).not.toBe(first.contactId)
    expect(await accountByEmail(env.admin, victim)).toBeNull()

    expect(await subscription(orgId, first.subscription.id)).toMatchObject({ user_id: account.id, language: 'en' })
    expect(await linkedAccount(orgId, first.contactId)).toBe(account.id)
  })

  it('does not let a confirmed subscription vouch for an address its account does not have', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const owner = testEmail(env, 'owner')
    const other = testEmail(env, 'other')
    const first = await signUp(orgId, campaignId, owner, { preVerified: true })
    const account = (await accountByEmail(env.admin, owner))!
    await changeAddress(orgId, first.contactId, other)

    // The contact belongs to an account with another address, so the address has no contact here.
    expect(await withOrg(env.app, orgId, tx => contactsByEmail(tx, other))).toEqual([])
    const res = await signUp(orgId, campaignId, other, { language: 'fr' })
    expect(res.verifyToken).toBeTruthy()
    expect(res.subscription).toMatchObject({ verified_at: null, user_id: null })
    expect(res.subscription.id).not.toBe(first.subscription.id)
    expect(await accountByEmail(env.admin, other)).toBeNull()
    expect(await subscription(orgId, first.subscription.id)).toMatchObject({ user_id: account.id, language: 'en' })

    // Confirming the new signup gives the address its own account and leaves the first alone.
    const verified = await withOrg(env.app, orgId, tx => verifySubscription(tx, res.verifyToken!))
    const otherAccount = (await accountByEmail(env.admin, other))!
    expect(verified!.user_id).toBe(otherAccount.id)
    expect(otherAccount.id).not.toBe(account.id)
    expect((await subscription(orgId, first.subscription.id)).user_id).toBe(account.id)
    expect(await linkedAccount(orgId, first.contactId)).toBe(account.id)
  })

  it('passes over a contact whose subscription answers for another address', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const owner = testEmail(env, 'owner')
    const other = testEmail(env, 'other')
    const first = await signUp(orgId, campaignId, owner, { preVerified: true })
    const account = (await accountByEmail(env.admin, owner))!
    // The subscription keeps its account while its contact has no link and another address.
    await withOrg(env.admin, orgId, tx => tx.updateTable('records_entries').set({ user_id: null }).where('id', '=', first.contactId).execute())
    await changeAddress(orgId, first.contactId, other)

    const target = await withOrg(env.app, orgId, tx => signupTarget(tx, other))
    expect(target).toEqual({ contactId: null, subscription: null, passed: [first.contactId] })
    const res = await signUp(orgId, campaignId, other)
    expect(res.verifyToken).toBeTruthy()
    expect(res.contactId).not.toBe(first.contactId)
    expect(res.subscription.verified_at).toBeNull()
    expect((await subscription(orgId, first.subscription.id)).user_id).toBe(account.id)

    // The next signup with the address finds the contact made for it.
    const again = await withOrg(env.app, orgId, tx => signupTarget(tx, other))
    expect(again.subscription?.id).toBe(res.subscription.id)
  })

  // A confirmed subscription with no account, whose contact's address became one nobody confirmed.
  async function unlinkedAt(orgId: string, campaignId: string, address: string) {
    const first = await signUp(orgId, campaignId, testEmail(env, 'owner'), { preVerified: true })
    await withOrg(env.admin, orgId, async (tx) => {
      await tx.updateTable('pt_subscription').set({ user_id: null }).where('id', '=', first.subscription.id).execute()
      await tx.updateTable('records_entries').set({ user_id: null }).where('id', '=', first.contactId).execute()
    })
    await changeAddress(orgId, first.contactId, address)
    return first
  }

  it('does not let a confirmed subscription with no account vouch for an address that is not flagged verified', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const other = testEmail(env, 'other')
    const first = await unlinkedAt(orgId, campaignId, other)

    const target = await withOrg(env.app, orgId, tx => signupTarget(tx, other))
    expect(target).toEqual({ contactId: null, subscription: null, passed: [first.contactId] })
    const res = await signUp(orgId, campaignId, other)
    expect(res.newSubscription).toBe(true)
    expect(res.verifyToken).toBeTruthy()
    expect(res.contactId).not.toBe(first.contactId)
    expect(res.subscription).toMatchObject({ verified_at: null, user_id: null, verify_email: other })
    expect(await accountByEmail(env.admin, other)).toBeNull()
    expect(await withOrg(env.app, orgId, tx => primaryEmailOf(tx, first.contactId))).toMatchObject({ email: other, verified: false })
    expect((await subscription(orgId, first.subscription.id)).user_id).toBeNull()

    // The unconfirmed signup is found again, not passed over in turn.
    const again = await withOrg(env.app, orgId, tx => signupTarget(tx, other))
    expect(again.subscription?.id).toBe(res.subscription.id)
  })

  it('lets a confirmed subscription with no account vouch for an address flagged verified on the site', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const other = testEmail(env, 'other')
    const first = await unlinkedAt(orgId, campaignId, other)
    await withOrg(env.app, orgId, async tx => markChannelVerified(tx, (await claimEmailChannel(tx, other)).id))

    const target = await withOrg(env.app, orgId, tx => signupTarget(tx, other))
    expect(target.subscription?.id).toBe(first.subscription.id)
    const res = await signUp(orgId, campaignId, other)
    expect(res.subscription.id).toBe(first.subscription.id)
    expect(res.verifyToken).toBeNull()
  })

  it('still vouches for its own address: a confirmed subscription signs up again without a new link', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const owner = testEmail(env, 'owner')
    const first = await signUp(orgId, campaignId, owner, { preVerified: true })

    const target = await withOrg(env.app, orgId, tx => signupTarget(tx, owner))
    expect(target.subscription?.id).toBe(first.subscription.id)
    const res = await signUp(orgId, campaignId, owner)
    expect(res.subscription.id).toBe(first.subscription.id)
    expect(res.verifyToken).toBeNull()
    expect(res.userId).toBe(first.userId)
  })

  it('keeps skipping the confirmation email for an address already flagged verified on the site', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const email = testEmail(env)
    await withOrg(env.app, orgId, async (tx) => {
      const contact = await upsertContact(tx, { email, source: 'test' })
      await markChannelVerified(tx, contact.channelId)
    })

    const res = await signUp(orgId, campaignId, email)
    expect(res.verifyToken).toBeNull()
    expect(res.verifiedNow).toBe(true)
    expect(res.subscription.verified_at).not.toBeNull()
  })
})

describe('links to an account', () => {
  async function otherAccount() {
    const email = testEmail(env, 'intruder')
    const row = await env.admin.insertInto('users').values({ email, display_name: 'Someone Else', verified: true, created: new Date(), updated: new Date() }).returning('id').executeTakeFirstOrThrow()
    return (await accountById(env.admin, row.id))!
  }

  it('never move a subscription or its contact to another account', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const owner = testEmail(env, 'owner')
    const first = await signUp(orgId, campaignId, owner, { preVerified: true })
    const account = (await accountByEmail(env.admin, owner))!
    const intruder = await otherAccount()

    expect(await withOrg(env.app, orgId, tx => linkSubscriptionToAccount(tx, first.subscription.id, intruder))).toBe(false)
    await withOrg(env.app, orgId, tx => linkContactToAccount(tx, first.contactId, intruder))

    expect((await subscription(orgId, first.subscription.id)).user_id).toBe(account.id)
    expect(await linkedAccount(orgId, first.contactId)).toBe(account.id)
    expect(await emailsOf(orgId, first.contactId)).toEqual([{ email: owner, primary: true }])
    const contact = await withOrg(env.app, orgId, tx => tx.selectFrom('records_entries').select('name').where('id', '=', first.contactId).executeTakeFirstOrThrow())
    expect(contact.name).toBe('Ruth')
  })

  it('link a subscription that has no account, and say so', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const email = testEmail(env)
    const res = await signUp(orgId, campaignId, email)
    const account = await withOrg(env.app, orgId, async (tx) => {
      const row = await tx.insertInto('users').values({ email: `${uid()}-${email}`, display_name: '', verified: true, created: new Date(), updated: new Date() }).returning('id').executeTakeFirstOrThrow()
      return (await accountById(tx, row.id))!
    })
    env.users.push(account.id)

    expect(await withOrg(env.app, orgId, tx => linkSubscriptionToAccount(tx, res.subscription.id, account))).toBe(true)
    expect((await subscription(orgId, res.subscription.id)).user_id).toBe(account.id)
    expect(await linkedAccount(orgId, res.contactId)).toBe(account.id)
  })
})

describe('a contact\'s email address', () => {
  it('is the only one left wherever the adapter sets it', async () => {
    const { orgId } = await createSite(env)
    const [a, b, c] = [testEmail(env, 'a'), testEmail(env, 'b'), testEmail(env, 'c')]
    const contactId = await withOrg(env.app, orgId, async tx => (await upsertContact(tx, { email: a, source: 'test' })).contactId)
    await addSecondEmail(orgId, contactId, b)
    expect(await emailsOf(orgId, contactId)).toHaveLength(2)

    // Replaced by a third address: both earlier ones go.
    expect(await withOrg(env.app, orgId, tx => replaceContactEmail(tx, contactId, c, true))).toMatchObject({ changed: true })
    expect(await emailsOf(orgId, contactId)).toEqual([{ email: c, primary: true }])
    expect(await withOrg(env.app, orgId, tx => tx.selectFrom('crm_channels').select('id').where('normalized_value', 'in', [a, b]).execute())).toEqual([])

    // Set to the primary it already has: the second address goes.
    await addSecondEmail(orgId, contactId, a)
    expect(await withOrg(env.app, orgId, tx => replaceContactEmail(tx, contactId, c, true))).toMatchObject({ changed: false })
    expect(await emailsOf(orgId, contactId)).toEqual([{ email: c, primary: true }])

    // Set to its second address: that one becomes the primary and the only one.
    await addSecondEmail(orgId, contactId, b)
    await withOrg(env.app, orgId, tx => replaceContactEmail(tx, contactId, b, true))
    expect(await emailsOf(orgId, contactId)).toEqual([{ email: b, primary: true }])
  })

  it('is the only one left once a confirmed signup links the contact to its account', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const email = testEmail(env)
    const res = await signUp(orgId, campaignId, email)
    await addSecondEmail(orgId, res.contactId, testEmail(env, 'second'))

    await withOrg(env.app, orgId, tx => verifySubscription(tx, res.verifyToken!))
    expect(await emailsOf(orgId, res.contactId)).toEqual([{ email, primary: true }])
  })

  it('is stored as the plain address, however it was typed', async () => {
    const { orgId } = await createSite(env)
    const plain = testEmail(env, 'ruth')
    const typed = `Ruth Moabite <${plain.toUpperCase()}>`
    const channel = await withOrg(env.app, orgId, tx => claimEmailChannel(tx, typed))
    expect(channel).toMatchObject({ value: plain, normalized_value: plain })
  })

  it('gets its mail and its block-list check at the plain address, whatever the stored text', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { startDate: '2026-03-01', endDate: '2026-03-20' })
    const reminded = await createSubscriber(env, orgId, campaignId)
    const blocked = await createSubscriber(env, orgId, campaignId)
    // Addresses stored with the text someone typed.
    for (const s of [reminded, blocked]) {
      await withOrg(env.admin, orgId, tx => tx.updateTable('crm_channels').set({ value: `Typed Name <${s.email.toUpperCase()}>` }).where('normalized_value', '=', s.email).execute())
    }
    await suppress(env.admin, blocked.email, 'hard_bounce', null, 'test')
    for (const s of [reminded, blocked]) await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: '2026-03-01', endsOn: '2026-03-20', next: new Date('2026-03-07T12:00:00Z') })

    expect(await withOrg(env.app, orgId, tx => primaryEmailOf(tx, reminded.contactId))).toMatchObject({ email: reminded.email })
    const audience = await withOrg(env.app, orgId, tx => ptMarketingHost.resolveAudience(tx, orgId, `${CAMPAIGN_AUDIENCE_PREFIX}${campaignId}`))
    expect(audience.map(m => m.address).sort()).toEqual([reminded.email, blocked.email].sort())

    const ctx = testCtx(env)
    ctx.setNow(new Date('2026-03-07T12:00:30Z'))
    const sweep = await runReminderSweep(ctx, ctx.log)
    expect(sweep.outcomes).toMatchObject({ sent: 1, suppressed: 1 })
    expect(ctx.mails.map(m => m.to)).toEqual([reminded.email])
  })
})

describe('sending the confirmation again', () => {
  it('binds a fresh link to the corrected address of an unconfirmed signup; the earlier link no longer works', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const mistyped = testEmail(env, 'mistyped')
    const corrected = testEmail(env, 'corrected')
    const res = await signUp(orgId, campaignId, mistyped)
    await changeAddress(orgId, res.contactId, corrected)
    expect(await withOrg(env.app, orgId, tx => verifySubscription(tx, res.verifyToken!))).toBeNull()

    const before = Date.now()
    const fresh = (await withOrg(env.app, orgId, tx => reissueVerifyToken(tx, res.subscription.id)))!
    expect(fresh.email).toBe(corrected)
    expect(fresh.token).not.toBe(res.verifyToken)
    expect(fresh.subscription.verify_email).toBe(corrected)
    const expires = new Date(fresh.subscription.verify_expires_at!).getTime()
    expect(expires).toBeGreaterThanOrEqual(before + VERIFY_TOKEN_DAYS * 86_400_000)
    expect(await withOrg(env.app, orgId, tx => verifySubscription(tx, res.verifyToken!))).toBeNull()

    const verified = await withOrg(env.app, orgId, tx => verifySubscription(tx, fresh.token))
    const account = (await accountByEmail(env.admin, corrected))!
    expect(verified).toMatchObject({ user_id: account.id })
    expect(verified!.verified_at).not.toBeNull()
    expect(await accountByEmail(env.admin, mistyped)).toBeNull()
  })

  it('has nothing to send for a subscription that is confirmed', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const res = await signUp(orgId, campaignId, testEmail(env), { preVerified: true })
    expect(await withOrg(env.app, orgId, tx => reissueVerifyToken(tx, res.subscription.id))).toBeNull()
    expect((await subscription(orgId, res.subscription.id)).verify_token_hash).toBeNull()
  })
})
