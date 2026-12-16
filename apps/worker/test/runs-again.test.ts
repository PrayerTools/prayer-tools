import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { claimEmailChannel, consentState, primaryEmailOf, PURPOSE_SITE_UPDATES, setConsent, upsertContact } from '@prayertools/shared/crm'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { suppress } from '@prayertools/shared/email/suppression'
import { ptMarketingHost, WAITING_AUDIENCE_PREFIX } from '@prayertools/shared/marketing-host'
import { campaignById } from '@prayertools/shared/campaigns'
import { accountById, createAnonymousAccount, type Account } from '@prayertools/shared/accounts'
import { confirmNotify, nextRun, notifyOffer, reissueNotifyTokens, requestNotify, requestNotifyAsAccount, requestNotifyInApp, appNotifyWaiting, unconfirmedRequestCount, waitingCounts } from '@prayertools/shared/notify-requests'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { announceRunsAgain } from '../src/daily/runs-again'
import type { PushMessage } from '../src/push'
import { cleanup, closeEnv, createCampaign, createSite, mailsTo, testCtx, testEmail, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const today = todayIn('America/New_York')
// The request that opens a confirm link, as its consent is recorded.
const opened = { surface: 'notify_form', source: 'site.test', ip: '203.0.113.7', userAgent: 'test' }

async function endedCampaign(orgId: string, name = 'Lent 2026') {
  return await createCampaign(env, orgId, { name, startDate: addDays(today, -40), endDate: addDays(today, -10) })
}

// The form as the public server handles it: a contact and a request, then the emailed link.
async function askToHear(orgId: string, campaignId: string, opts: { confirm?: boolean, email?: string } = {}) {
  const email = opts.email ?? testEmail(env, 'notify')
  return await withOrg(env.admin, orgId, async (tx) => {
    const contact = await upsertContact(tx, { email, source: 'test' })
    const token = await requestNotify(tx, { contactId: contact.contactId, campaignId, language: 'en', email })
    if (opts.confirm !== false) expect(await confirmNotify(tx, token!, opened)).toEqual({ campaignId })
    return { email, channelId: contact.channelId, contactId: contact.contactId, token }
  })
}

// The site's team gives the contact another address, as a CRM edit does.
async function changeAddress(orgId: string, contactId: string, email: string) {
  await withOrg(env.admin, orgId, async (tx) => {
    const channel = await claimEmailChannel(tx, email)
    await tx.updateTable('crm_contact_channels').set({ channel_id: channel.id }).where('record_id', '=', contactId).execute()
  })
}

async function publish(orgId: string, campaignId: string) {
  await withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({ published_at: new Date() }).where('id', '=', campaignId).execute())
}

// What the campaign's ended page offers, read as the public server reads it.
async function offerOn(orgId: string, campaignId: string) {
  return await withOrg(env.app, orgId, async (tx) => {
    const site = await tx.selectFrom('pt_site').select('status').executeTakeFirstOrThrow()
    const campaign = (await campaignById(tx, campaignId, { drafts: true }))!
    const offer = await notifyOffer(tx, site, campaign)
    return { form: offer.form, running: offer.running?.id ?? null }
  })
}

async function requestOf(orgId: string, email: string) {
  return await withOrg(env.admin, orgId, tx => tx
    .selectFrom('pt_notify_request as n')
    .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'n.contact_id')
    .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
    .select(['n.confirmed_at', 'n.notified_at', 'n.notified_campaign_id'])
    .where('ch.normalized_value', '=', email.toLowerCase())
    .executeTakeFirstOrThrow())
}

describe('notify me when a campaign runs again', () => {
  it('emails each confirmed request once when the next run is published, and never an unconfirmed one', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const confirmed = await askToHear(orgId, first)
    const unconfirmed = await askToHear(orgId, first, { confirm: false })
    const ctx = testCtx(env)

    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    const next = await createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40), published: false })
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    expect(ctx.mails).toHaveLength(0)

    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({ published_at: new Date() }).where('id', '=', next).execute())
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 1 })
    const mails = mailsTo(ctx.mails, confirmed.email)
    expect(mails).toHaveLength(1)
    expect(mails[0]!.subject).toBe('Lent 2027 is running again')
    expect(mails[0]!.text).toMatch(/\/signup\b/)
    expect(mailsTo(ctx.mails, unconfirmed.email)).toHaveLength(0)
    expect(await requestOf(orgId, confirmed.email)).toMatchObject({ notified_campaign_id: next })

    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    expect(ctx.mails).toHaveLength(1)
    expect((await requestOf(orgId, unconfirmed.email)).notified_at).toBeNull()
  })

  it('confirms a link once, and a confirmed request asked again sends no new link', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const { token, email } = await askToHear(orgId, first)
    await withOrg(env.admin, orgId, async (tx) => {
      expect(await confirmNotify(tx, token!, opened)).toBeNull()
      const contact = await upsertContact(tx, { email })
      expect(await requestNotify(tx, { contactId: contact.contactId, campaignId: first, language: 'en', email })).toBeNull()
    })
  })

  it('leaves suppressed and opted-out addresses waiting, and retries a failed send without sending twice', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const flaky = await askToHear(orgId, first)
    const bounced = await askToHear(orgId, first)
    const optedOut = await askToHear(orgId, first)
    await suppress(env.admin, bounced.email, 'hard_bounce', null, 'test')
    await withOrg(env.admin, orgId, tx => setConsent(tx, optedOut.channelId, PURPOSE_SITE_UPDATES, false, { wording: {}, surface: 'test', source: 'test' }))
    await createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, -1), endDate: addDays(today, 30) })

    let fail = true
    const ctx = testCtx(env, {
      sendMail: async () => {
        if (fail) throw new Error('smtp down')
        return { status: 'queued' as const, outboxId: 'test' }
      }
    })
    expect(await announceRunsAgain(ctx, ctx.log)).toEqual({ sent: 0, skipped: 2, failed: 1 })
    expect((await requestOf(orgId, flaky.email)).notified_at).toBeNull()

    fail = false
    const ok = testCtx(env)
    expect(await announceRunsAgain(ok, ok.log)).toEqual({ sent: 1, skipped: 2, failed: 0 })
    expect(mailsTo(ok.mails, flaky.email)).toHaveLength(1)
    expect(ok.mails).toHaveLength(1)
    expect(await announceRunsAgain(ok, ok.log)).toEqual({ sent: 0, skipped: 2, failed: 0 })
    expect(ok.mails).toHaveLength(1)
  })

  it('offers site email an audience of the people still waiting', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const waiting = await askToHear(orgId, first)
    await askToHear(orgId, first, { confirm: false })
    const key = `${WAITING_AUDIENCE_PREFIX}${first}`

    await withOrg(env.app, orgId, async (tx) => {
      const audiences = await ptMarketingHost.listAudiences(tx, orgId)
      expect(audiences.find(a => a.key === key)).toMatchObject({ label: 'Waiting for Lent 2026 to run again', purpose: PURPOSE_SITE_UPDATES })
      const members = await ptMarketingHost.resolveAudience(tx, orgId, key)
      expect(members.map(m => m.address)).toEqual([waiting.email])
    })

    await createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40) })
    const ctx = testCtx(env)
    await announceRunsAgain(ctx, ctx.log)
    await withOrg(env.app, orgId, async (tx) => {
      expect(await ptMarketingHost.resolveAudience(tx, orgId, key)).toEqual([])
      expect((await ptMarketingHost.listAudiences(tx, orgId)).some(a => a.key === key)).toBe(false)
    })
  })

  it('offers the form on an ended campaign only while no run of its series is open', async () => {
    const { orgId } = await createSite(env)
    const running = await createCampaign(env, orgId, { name: 'Pray for France', startDate: addDays(today, -5), endMode: 'none' })
    const first = await createCampaign(env, orgId, { name: 'Ramadan 2026', kind: 'side', startDate: addDays(today, -40), endDate: addDays(today, -10) })
    const draft = await createCampaign(env, orgId, { name: 'Old draft', kind: 'side', startDate: addDays(today, -40), endDate: addDays(today, -10), published: false })

    expect(await offerOn(orgId, first)).toEqual({ form: true, running: null })
    expect(await offerOn(orgId, running)).toEqual({ form: false, running: null })
    expect(await offerOn(orgId, draft)).toEqual({ form: false, running: null })

    const next = await createCampaign(env, orgId, { name: 'Ramadan 2027', kind: 'side', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40), published: false })
    expect(await offerOn(orgId, first)).toEqual({ form: true, running: null })
    await publish(orgId, next)
    expect(await offerOn(orgId, first)).toEqual({ form: false, running: next })
    expect(await offerOn(orgId, next)).toEqual({ form: false, running: null })

    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({ ended_at: new Date() }).where('id', '=', next).execute())
    expect(await offerOn(orgId, first)).toEqual({ form: true, running: null })
    expect(await offerOn(orgId, next)).toEqual({ form: true, running: null })

    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_site').set({ status: 'archived' }).execute())
    expect(await offerOn(orgId, first)).toEqual({ form: false, running: null })
  })

  it('answers with the run after the latest one when the later runs have ended too', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId, 'Ramadan 2025')
    const second = await createCampaign(env, orgId, { name: 'Ramadan 2026', relaunchOf: first, startDate: addDays(today, -30), endDate: addDays(today, -5) })
    await createCampaign(env, orgId, { name: 'Advent', startDate: addDays(today, -1), endDate: addDays(today, 20) })
    const onFirst = await askToHear(orgId, first)
    const onSecond = await askToHear(orgId, second)
    const ctx = testCtx(env)

    expect(await announceRunsAgain(ctx, ctx.log)).toEqual({ sent: 0, skipped: 0, failed: 0 })
    expect((await requestOf(orgId, onFirst.email)).notified_at).toBeNull()

    const third = await createCampaign(env, orgId, { name: 'Ramadan 2027', relaunchOf: second, startDate: addDays(today, 10), endDate: addDays(today, 40), published: false })
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    await publish(orgId, third)
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 2 })
    for (const asked of [onFirst, onSecond]) {
      expect(mailsTo(ctx.mails, asked.email).map(m => m.subject)).toEqual(['Ramadan 2027 is running again'])
      expect(await requestOf(orgId, asked.email)).toMatchObject({ notified_campaign_id: third })
    }
  })

  it('answers with a run that was set up before the campaign asked on and published after it', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId, 'Ramadan 2025')
    const shelved = await createCampaign(env, orgId, { name: 'Ramadan 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40), published: false })
    const second = await createCampaign(env, orgId, { name: 'Ramadan 2026', relaunchOf: first, startDate: addDays(today, -30), endDate: addDays(today, -5) })
    const asked = await askToHear(orgId, second)
    const ctx = testCtx(env)

    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    await publish(orgId, shelved)
    expect(await withOrg(env.app, orgId, async tx => (await nextRun(tx, second))?.id)).toBe(shelved)
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 1 })
    expect(await requestOf(orgId, asked.email)).toMatchObject({ notified_campaign_id: shelved })
  })

  it('emails a person once who asked on two runs of the series', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId, 'Ramadan 2025')
    const second = await createCampaign(env, orgId, { name: 'Ramadan 2026', relaunchOf: first, startDate: addDays(today, -30), endDate: addDays(today, -5) })
    const { email } = await askToHear(orgId, first)
    await askToHear(orgId, second, { email })
    await createCampaign(env, orgId, { name: 'Ramadan 2027', relaunchOf: second, startDate: addDays(today, 10), endDate: addDays(today, 40) })
    const ctx = testCtx(env)

    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 1 })
    expect(mailsTo(ctx.mails, email)).toHaveLength(1)
    expect(await withOrg(env.admin, orgId, tx => waitingCounts(tx))).toEqual(new Map())
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    expect(ctx.mails).toHaveLength(1)
  })

  it('counts the confirmed requests still waiting on each campaign', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId, 'Ramadan 2025')
    const other = await endedCampaign(orgId, 'Advent 2025')
    await askToHear(orgId, first)
    await askToHear(orgId, first)
    await askToHear(orgId, first, { confirm: false })
    await askToHear(orgId, other, { confirm: false })
    expect(await withOrg(env.app, orgId, tx => waitingCounts(tx))).toEqual(new Map([[first, 2]]))

    await createCampaign(env, orgId, { name: 'Ramadan 2026', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40) })
    const ctx = testCtx(env)
    await announceRunsAgain(ctx, ctx.log)
    expect(await withOrg(env.app, orgId, tx => waitingCounts(tx))).toEqual(new Map())
  })
})

describe('a notify request and the address that confirmed it', () => {
  async function consentOf(orgId: string, channelId: string) {
    return await withOrg(env.app, orgId, async tx => (await consentState(tx, channelId))[PURPOSE_SITE_UPDATES])
  }

  it('records the site-updates consent when the link is used, not when the form is sent', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const asked = await askToHear(orgId, first, { confirm: false })
    expect(await consentOf(orgId, asked.channelId)).toBeUndefined()
    const channel = () => withOrg(env.app, orgId, tx => tx.selectFrom('crm_channels').select('verified').where('id', '=', asked.channelId).executeTakeFirstOrThrow())
    expect((await channel()).verified).toBe(false)

    expect(await withOrg(env.app, orgId, tx => confirmNotify(tx, asked.token!, opened))).toEqual({ campaignId: first })
    expect(await consentOf(orgId, asked.channelId)).toBe(true)
    expect((await channel()).verified).toBe(true)
    const event = await withOrg(env.app, orgId, tx => tx.selectFrom('crm_consent_events').select(['event', 'source', 'ip', 'meta']).where('channel_id', '=', asked.channelId).executeTakeFirstOrThrow())
    expect(event).toMatchObject({ event: 'grant', source: 'site.test', ip: '203.0.113.7', meta: { wording_key: 'between.notify_title', surface: 'notify_form', language: 'en' } })
  })

  it('leaves an opt-out as it is when someone sends the form for that address', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const email = testEmail(env, 'optout')
    const channelId = await withOrg(env.admin, orgId, async (tx) => {
      const contact = await upsertContact(tx, { email, source: 'test' })
      await setConsent(tx, contact.channelId, PURPOSE_SITE_UPDATES, true, { wording: {}, surface: 'test', source: 'test' })
      await setConsent(tx, contact.channelId, PURPOSE_SITE_UPDATES, false, { wording: {}, surface: 'test', source: 'test' })
      return contact.channelId
    })

    const asked = await askToHear(orgId, first, { email, confirm: false })
    expect(await consentOf(orgId, channelId)).toBe(false)
    // The address's own confirmation opts it back in.
    await withOrg(env.app, orgId, tx => confirmNotify(tx, asked.token!, opened))
    expect(await consentOf(orgId, channelId)).toBe(true)
  })

  it('refuses the link once the contact has another address than the one it was mailed to', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const asked = await askToHear(orgId, first, { confirm: false })
    const other = testEmail(env, 'other')
    await changeAddress(orgId, asked.contactId, other)

    expect(await withOrg(env.app, orgId, tx => confirmNotify(tx, asked.token!, opened))).toBeNull()
    const row = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_notify_request').select(['confirmed_at', 'confirmed_email', 'mailed_email']).where('contact_id', '=', asked.contactId).executeTakeFirstOrThrow())
    expect(row).toEqual({ confirmed_at: null, confirmed_email: null, mailed_email: asked.email })
    const otherChannel = await withOrg(env.app, orgId, tx => primaryEmailOf(tx, asked.contactId))
    expect(otherChannel).toMatchObject({ email: other, verified: false })
    expect(await consentOf(orgId, otherChannel!.channelId)).toBeUndefined()
  })

  it('stops counting a confirmed request when the address changes, until the new address confirms', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const asked = await askToHear(orgId, first)
    const key = `${WAITING_AUDIENCE_PREFIX}${first}`
    const audience = () => withOrg(env.app, orgId, async tx => (await ptMarketingHost.resolveAudience(tx, orgId, key)).map(m => m.address))
    expect(await audience()).toEqual([asked.email])
    expect(await withOrg(env.app, orgId, tx => unconfirmedRequestCount(tx, asked.contactId))).toBe(0)

    const next = testEmail(env, 'corrected')
    await changeAddress(orgId, asked.contactId, next)
    expect(await audience()).toEqual([])
    expect(await withOrg(env.app, orgId, tx => waitingCounts(tx))).toEqual(new Map())
    expect(await withOrg(env.app, orgId, async tx => (await ptMarketingHost.listAudiences(tx, orgId)).some(a => a.key === key))).toBe(false)
    expect(await withOrg(env.app, orgId, tx => unconfirmedRequestCount(tx, asked.contactId))).toBe(1)

    await createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40) })
    const ctx = testCtx(env)
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 0 })
    expect(ctx.mails).toHaveLength(0)

    // "Send confirmation again": a new link, bound to the address the contact has now.
    const links = await withOrg(env.app, orgId, tx => reissueNotifyTokens(tx, asked.contactId))
    expect(links).toHaveLength(1)
    expect(links[0]).toMatchObject({ email: next, campaignId: first, language: 'en' })
    expect(await audience()).toEqual([])
    expect(await withOrg(env.app, orgId, tx => confirmNotify(tx, links[0]!.token, opened))).toEqual({ campaignId: first })
    expect(await audience()).toEqual([next])
    expect(await withOrg(env.app, orgId, tx => reissueNotifyTokens(tx, asked.contactId))).toEqual([])

    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 1 })
    expect(ctx.mails.map(m => m.to)).toEqual([next])
  })

  it('sends a fresh link to the corrected address of a request that was never confirmed', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const asked = await askToHear(orgId, first, { confirm: false })
    const next = testEmail(env, 'corrected')
    await changeAddress(orgId, asked.contactId, next)

    const links = await withOrg(env.app, orgId, tx => reissueNotifyTokens(tx, asked.contactId))
    expect(links.map(l => l.email)).toEqual([next])
    expect(await withOrg(env.app, orgId, tx => confirmNotify(tx, asked.token!, opened))).toBeNull()
    expect(await withOrg(env.app, orgId, tx => confirmNotify(tx, links[0]!.token, opened))).toEqual({ campaignId: first })
    expect(await withOrg(env.app, orgId, tx => waitingCounts(tx))).toEqual(new Map([[first, 1]]))
  })
})

describe('notify me when signed in', () => {
  async function signedIn(name = 'Signed In') {
    const email = testEmail(env, 'account')
    const row = await env.admin.insertInto('users').values({ email, display_name: name, verified: true, created: new Date(), updated: new Date() }).returning('id').executeTakeFirstOrThrow()
    return (await accountById(env.admin, row.id))!
  }

  // As the public server asks for a signed-in visitor.
  async function askAsAccount(orgId: string, campaignId: string, account: Account) {
    return await withOrg(env.app, orgId, async (tx) => {
      const site = await tx.selectFrom('pt_site').select('status').executeTakeFirstOrThrow()
      const campaign = (await campaignById(tx, campaignId, { drafts: true }))!
      return await requestNotifyAsAccount(tx, { site, campaign, account, language: 'en', consent: { wording: { key: 'between.notify_title' }, surface: 'notify_form', source: 'test', language: 'en' } })
    })
  }

  async function requestsOf(orgId: string, email: string) {
    return await withOrg(env.admin, orgId, tx => tx
      .selectFrom('pt_notify_request as n')
      .innerJoin('records_entries as r', 'r.id', 'n.contact_id')
      .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'n.contact_id')
      .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
      .leftJoin('crm_channel_consents as k', join => join.onRef('k.channel_id', '=', 'ch.id').on('k.purpose', '=', PURPOSE_SITE_UPDATES))
      .select(['n.confirmed_at', 'n.token_hash', 'r.user_id', 'ch.verified', 'k.status as consent'])
      .where('ch.normalized_value', '=', email.toLowerCase())
      .execute())
  }

  it('records a confirmed request on the contact linked to the account, and counts it as waiting', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const account = await signedIn()

    expect(await askAsAccount(orgId, first, account)).toBe('confirmed')
    const rows = await requestsOf(orgId, account.email!)
    expect(rows).toHaveLength(1)
    expect(rows[0]).toMatchObject({ token_hash: null, user_id: account.id, verified: true, consent: 'opt_in' })
    expect(rows[0]!.confirmed_at).not.toBeNull()
    expect(await withOrg(env.app, orgId, tx => waitingCounts(tx))).toEqual(new Map([[first, 1]]))
  })

  it('does nothing more when the account asks again', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const account = await signedIn()
    await askAsAccount(orgId, first, account)
    const before = await requestsOf(orgId, account.email!)

    expect(await askAsAccount(orgId, first, account)).toBe('already')
    expect(await requestsOf(orgId, account.email!)).toEqual(before)
  })

  it('confirms a request still waiting on its emailed link', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const account = await signedIn()
    const pending = await askToHear(orgId, first, { email: account.email!, confirm: false })

    expect(await askAsAccount(orgId, first, account)).toBe('confirmed')
    const rows = await requestsOf(orgId, account.email!)
    expect(rows).toHaveLength(1)
    expect(rows[0]!.confirmed_at).not.toBeNull()
    expect(await withOrg(env.app, orgId, tx => confirmNotify(tx, pending.token!, opened))).toBeNull()
    expect(await askAsAccount(orgId, first, account)).toBe('already')
  })

  it('answers a signed-in request when the next run is published', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const account = await signedIn()
    await askAsAccount(orgId, first, account)
    const next = await createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40) })
    const ctx = testCtx(env)

    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 1 })
    expect(mailsTo(ctx.mails, account.email!).map(m => m.subject)).toEqual(['Lent 2027 is running again'])
    expect(await requestOf(orgId, account.email!)).toMatchObject({ notified_campaign_id: next })
  })

  it('refuses a campaign whose page offers no request form', async () => {
    const { orgId } = await createSite(env)
    const running = await createCampaign(env, orgId, { name: 'Pray for France', startDate: addDays(today, -5), endMode: 'none' })
    const first = await endedCampaign(orgId)
    await createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40) })
    const account = await signedIn()

    expect(await askAsAccount(orgId, running, account)).toBe('closed')
    expect(await askAsAccount(orgId, first, account)).toBe('closed')
    expect(await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_notify_request').select('id').execute())).toEqual([])
  })
})

describe('notify me from the app', () => {
  // A phone as `POST /v1/devices` registers it, with a push id unless null.
  async function phone(pushId: string | null): Promise<string> {
    const userId = await createAnonymousAccount(env.admin)
    env.users.push(userId)
    await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: hashToken(randomToken(32)), push_id: pushId }).execute()
    return userId
  }

  async function ask(orgId: string, campaignId: string, userId: string) {
    return await withOrg(env.app, orgId, async (tx) => {
      const site = await tx.selectFrom('pt_site').select('status').executeTakeFirstOrThrow()
      const campaign = (await campaignById(tx, campaignId))!
      return await requestNotifyInApp(tx, { site, campaign, userId, language: 'en' })
    })
  }

  const relaunch = (orgId: string, first: string) =>
    createCampaign(env, orgId, { name: 'Lent 2027', relaunchOf: first, startDate: addDays(today, 10), endDate: addDays(today, 40) })

  it('pushes once when the next run opens, and leaves a phone without pushes waiting', async () => {
    const { orgId, slug } = await createSite(env)
    const first = await endedCampaign(orgId)
    const user = await phone('push-1')
    const silent = await phone(null)
    expect(await ask(orgId, first, user)).toBe('confirmed')
    expect(await ask(orgId, first, user)).toBe('already')
    expect(await ask(orgId, first, silent)).toBe('confirmed')
    expect((await withOrg(env.app, orgId, tx => waitingCounts(tx))).get(first)).toBe(2)

    expect(await withOrg(env.app, orgId, tx => appNotifyWaiting(tx, user))).toMatchObject([{ email: false }])
    const pushes: PushMessage[] = []
    const ctx = testCtx(env, { push: async (m) => { pushes.push(m) } })
    await announceRunsAgain(ctx, ctx.log)
    expect(pushes).toHaveLength(0)
    const next = await relaunch(orgId, first)
    expect(await ask(orgId, first, user)).toBe('closed')
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ pushed: 1, push_failed: 0 })
    expect(pushes).toHaveLength(1)
    expect(pushes[0]).toMatchObject({ pushIds: ['push-1'], heading: 'Lent 2027 is running again', data: { kind: 'runs_again', campaign: next, site_slug: slug } })
    await announceRunsAgain(ctx, ctx.log)
    expect(pushes).toHaveLength(1)
    expect((await withOrg(env.app, orgId, tx => waitingCounts(tx))).get(first)).toBe(1)
  })

  it('tries again after a push that failed', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    await ask(orgId, first, await phone('push-2'))
    await relaunch(orgId, first)
    const down = testCtx(env, { push: async () => { throw new Error('down') } })
    expect(await announceRunsAgain(down, down.log)).toMatchObject({ pushed: 0, push_failed: 1 })
    const up = testCtx(env, { push: async () => {} })
    expect(await announceRunsAgain(up, up.log)).toMatchObject({ pushed: 1 })
  })

  it('tells someone who also asked by email both ways, and counts them once', async () => {
    const { orgId } = await createSite(env)
    const first = await endedCampaign(orgId)
    const user = await phone('push-3')
    const email = testEmail(env, 'both')
    await env.admin.updateTable('users').set({ email, verified: true }).where('id', '=', user).execute()
    await ask(orgId, first, user)
    await withOrg(env.app, orgId, async (tx) => {
      const site = await tx.selectFrom('pt_site').select('status').executeTakeFirstOrThrow()
      const account = (await accountById(tx, user))!
      await requestNotifyAsAccount(tx, { site, campaign: (await campaignById(tx, first))!, account, language: 'en', consent: { wording: { key: 'between.notify_title' }, surface: 'app_notify', source: 'app' } })
      expect((await waitingCounts(tx)).get(first)).toBe(1)
      expect(await appNotifyWaiting(tx, user)).toMatchObject([{ email: true }])
    })
    await relaunch(orgId, first)
    const ctx = testCtx(env, { push: async () => {} })
    expect(await announceRunsAgain(ctx, ctx.log)).toMatchObject({ sent: 1, pushed: 1 })
    expect(mailsTo(ctx.mails, email)).toHaveLength(1)
  })
})
