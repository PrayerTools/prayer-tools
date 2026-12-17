import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { endCampaign } from '@prayertools/shared/campaign-end'
import { createAnonymousAccount } from '@prayertools/shared/accounts'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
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
async function phone(o: { quietDays?: number, email?: string, push?: boolean, cadence?: 'daily' | 'monthly', site?: { orgId: string, slug: string }, campaignId?: string, settings?: Record<string, unknown> } = {}) {
  const userId = await createAnonymousAccount(env.admin)
  env.users.push(userId)
  if (o.email) await env.admin.updateTable('users').set({ email: o.email, verified: true }).where('id', '=', userId).execute()
  const pushId = uid()
  await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: hashToken(randomToken(32)), push_id: o.push === false ? null : pushId }).execute()
  const site = o.site ?? await createSite(env, { settings: o.settings })
  const campaignId = o.campaignId ?? await createCampaign(env, site.orgId, { startDate: addDays(today, -200), endMode: 'none', cadence: o.cadence })
  const since = new Date(Date.now() - (o.quietDays ?? 31) * DAY)
  const sub = await withOrg(env.admin, site.orgId, tx => tx.insertInto('pt_subscription').values({
    user_id: userId, delivery: 'app', language: 'en', timezone: 'UTC', referral_code: uid(), created_at: since, last_activity_at: since, checkin_cycle_started_at: since
  }).returning('id').executeTakeFirstOrThrow())
  await addCommitment(env, site.orgId, sub.id, campaignId, { startsOn: addDays(today, -200) })
  return { ...site, userId, pushId, campaignId, subscriptionId: sub.id }
}

describe('the end-of-campaign thank-you for app users', () => {
  it('emails a signed-in app user once, also when they signed up on the web too', async () => {
    const site = await createSite(env)
    const campaignId = await createCampaign(env, site.orgId, { startDate: addDays(today, -200), endMode: 'none' })
    const appOnly = testEmail(env)
    const p = await phone({ email: appOnly, site, campaignId })
    const anonymous = await phone({ site, campaignId })
    const both = await createSubscriber(env, site.orgId, campaignId)
    await addCommitment(env, site.orgId, both.subscriptionId, campaignId, { startsOn: addDays(today, -200) })
    const account = await env.admin.selectFrom('users').select('id').where('email', '=', both.email).executeTakeFirstOrThrow()
    const second = await withOrg(env.admin, site.orgId, tx => tx.insertInto('pt_subscription').values({ user_id: account.id, delivery: 'app', language: 'en', timezone: 'UTC', referral_code: uid() }).returning('id').executeTakeFirstOrThrow())
    await addCommitment(env, site.orgId, second.id, campaignId, { startsOn: addDays(today, -200) })
    await withOrg(env.app, site.orgId, tx => endCampaign(tx, campaignId))
    const { ctx, pushes } = pushCtx()
    await drainJobs(ctx, ctx.log)
    expect(mailsTo(ctx.mails, appOnly)).toHaveLength(1)
    expect(mailsTo(ctx.mails, both.email)).toHaveLength(1)
    const pushed = pushes.flatMap(m => m.pushIds)
    expect(pushed).toContain(p.pushId)
    expect(pushed).toContain(anonymous.pushId)
  })
})
