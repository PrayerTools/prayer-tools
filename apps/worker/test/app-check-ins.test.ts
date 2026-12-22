import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { endCampaign } from '@prayertools/shared/campaign-end'
import { createAnonymousAccount } from '@prayertools/shared/accounts'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { runCheckins } from '../src/daily/checkins'
import { appInactivity } from '../src/daily/subscriptions'
import { drainJobs } from '../src/jobs/processor'
import type { PushMessage } from '../src/push'
import { DAY } from '../src/util'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, mailsTo, testCtx, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const today = todayIn('America/New_York')

function pushCtx() {
  const pushes: PushMessage[] = []
  return { pushes, ctx: testCtx(env, { push: async (m) => { pushes.push(m) } }) }
}

// A phone following an ongoing campaign, last active `quietDays` ago.
async function phone(o: { quietDays?: number, email?: string, emailOn?: boolean, push?: boolean, cadence?: 'daily' | 'monthly', site?: { orgId: string, slug: string }, campaignId?: string, settings?: Record<string, unknown> } = {}) {
  const userId = await createAnonymousAccount(env.admin)
  env.users.push(userId)
  if (o.email) await env.admin.updateTable('users').set({ email: o.email, verified: true }).where('id', '=', userId).execute()
  const pushId = uid()
  await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: hashToken(randomToken(32)), push_id: o.push === false ? null : pushId }).execute()
  const site = o.site ?? await createSite(env, { settings: o.settings })
  const campaignId = o.campaignId ?? await createCampaign(env, site.orgId, { startDate: addDays(today, -200), endMode: 'none', cadence: o.cadence })
  const since = new Date(Date.now() - (o.quietDays ?? 31) * DAY)
  const sub = await withOrg(env.admin, site.orgId, tx => tx.insertInto('pt_subscription').values({
    user_id: userId, email: !!o.emailOn, verified_at: o.emailOn ? since : null, app_synced_at: since, language: 'en', timezone: 'UTC', referral_code: uid(), created_at: since, last_activity_at: since, checkin_cycle_started_at: since
  }).returning('id').executeTakeFirstOrThrow())
  await addCommitment(env, site.orgId, sub.id, campaignId, { startsOn: addDays(today, -200) })
  return { ...site, userId, pushId, campaignId, subscriptionId: sub.id }
}

async function status(orgId: string, id: string) {
  return (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('status').where('id', '=', id).executeTakeFirstOrThrow())).status
}

async function sweep(ctx: ReturnType<typeof testCtx>) {
  await runCheckins(ctx, ctx.log)
  await drainJobs(ctx, ctx.log)
}

describe('"Are you still praying?" for app users', () => {
  it('pushes to an anonymous phone after 30 quiet days, again a week later, then goes inactive', async () => {
    const p = await phone()
    const { ctx, pushes } = pushCtx()
    const t0 = Date.now()
    await sweep(ctx)
    expect(pushes.filter(m => m.pushIds.includes(p.pushId))).toMatchObject([{ heading: 'Are you still praying?', data: { kind: 'checkin', site_slug: p.slug } }])
    expect(ctx.mails).toHaveLength(0)
    await appInactivity(ctx, ctx.log)
    expect(await status(p.orgId, p.subscriptionId)).toBe('active')
    ctx.setNow(new Date(t0 + 8 * DAY))
    await sweep(ctx)
    expect(pushes.filter(m => m.pushIds.includes(p.pushId))).toHaveLength(2)
    ctx.setNow(new Date(t0 + 16 * DAY))
    await sweep(ctx)
    expect(await status(p.orgId, p.subscriptionId)).toBe('inactive')
  })

  it('emails and pushes a signed-in phone with email on', async () => {
    const email = testEmail(env)
    const p = await phone({ email, emailOn: true })
    const { ctx, pushes } = pushCtx()
    await sweep(ctx)
    expect(mailsTo(ctx.mails, email)).toHaveLength(1)
    expect(pushes.filter(m => m.pushIds.includes(p.pushId))).toHaveLength(1)
  })

  it('only pushes a signed-in phone with email off', async () => {
    const email = testEmail(env)
    const p = await phone({ email })
    const { ctx, pushes } = pushCtx()
    await sweep(ctx)
    expect(mailsTo(ctx.mails, email)).toHaveLength(0)
    expect(pushes.filter(m => m.pushIds.includes(p.pushId))).toHaveLength(1)
  })

  it('does not push a phone with notifications turned off in the app', async () => {
    const p = await phone({ quietDays: 31 })
    await env.admin.updateTable('pt_user_device').set({ notifications: false }).where('user_id', '=', p.userId).execute()
    const { ctx, pushes } = pushCtx()
    await sweep(ctx)
    await appInactivity(ctx, ctx.log)
    expect(pushes.filter(m => m.pushIds.includes(p.pushId))).toHaveLength(0)
    expect(await status(p.orgId, p.subscriptionId)).toBe('inactive')
  })

  it('keeps the plain 30-day rule for a phone nothing can reach, and for a site with check-ins off', async () => {
    const silent = await phone({ push: false })
    const off = await phone({ settings: { checkins_enabled: false } })
    const { ctx, pushes } = pushCtx()
    await sweep(ctx)
    await appInactivity(ctx, ctx.log)
    expect(pushes.filter(m => m.pushIds.includes(off.pushId))).toHaveLength(0)
    expect(await status(silent.orgId, silent.subscriptionId)).toBe('inactive')
    expect(await status(off.orgId, off.subscriptionId)).toBe('inactive')
  })

  it('waits 100 days with a monthly campaign', async () => {
    const early = await phone({ quietDays: 60, cadence: 'monthly' })
    const late = await phone({ quietDays: 101, cadence: 'monthly' })
    const { ctx, pushes } = pushCtx()
    await sweep(ctx)
    expect(pushes.filter(m => m.pushIds.includes(early.pushId))).toHaveLength(0)
    expect(pushes.filter(m => m.pushIds.includes(late.pushId))).toHaveLength(1)
  })
})

describe('the end-of-campaign thank-you for app users', () => {
  it('emails the people with email on and pushes the phones that synced', async () => {
    const site = await createSite(env)
    const campaignId = await createCampaign(env, site.orgId, { startDate: addDays(today, -200), endMode: 'none' })
    const emailOff = testEmail(env)
    const emailOn = testEmail(env)
    const off = await phone({ email: emailOff, site, campaignId })
    const on = await phone({ email: emailOn, emailOn: true, site, campaignId })
    const anonymous = await phone({ site, campaignId })
    const web = await createSubscriber(env, site.orgId, campaignId)
    await addCommitment(env, site.orgId, web.subscriptionId, campaignId, { startsOn: addDays(today, -200) })
    await withOrg(env.app, site.orgId, tx => endCampaign(tx, campaignId))
    const { ctx, pushes } = pushCtx()
    await drainJobs(ctx, ctx.log)
    expect(mailsTo(ctx.mails, emailOff)).toHaveLength(0)
    expect(mailsTo(ctx.mails, emailOn)).toHaveLength(1)
    expect(mailsTo(ctx.mails, web.email)).toHaveLength(1)
    const pushed = pushes.flatMap(m => m.pushIds)
    expect(pushed).toContain(off.pushId)
    expect(pushed).toContain(on.pushId)
    expect(pushed).toContain(anonymous.pushId)
  })
})
