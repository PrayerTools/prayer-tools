import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { addDays, todayIn, toIsoDate, zonedInstant } from '@prayertools/shared/dates'
import { enqueue } from '@prayertools/shared/jobs'
import { parseLink } from '@prayertools/shared/links'
import { prayingIn } from '@prayertools/shared/next-step'
import { goalProgress, minutesCommitted } from '@prayertools/shared/stats'
import { insertCommitment, leaveCampaign, setSubscriptionStatus, stopCommitment } from '@prayertools/shared/subscriptions'
import { ptMarketingHost, CAMPAIGN_AUDIENCE_PREFIX } from '@prayertools/shared/marketing-host'
import { closeEndedCampaigns, completePersonalStart } from '../src/daily/campaigns'
import { drainJobs } from '../src/jobs/processor'
import { runReminderSweep } from '../src/reminders'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, mailsTo, testCtx, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const TZ = 'America/New_York'

async function commitmentRow(orgId: string, id: string) {
  return await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').selectAll().where('id', '=', id).executeTakeFirstOrThrow())
}

describe('leaving one campaign', () => {
  it('ends that campaign\'s commitments today, stops their reminders and leaves the other campaign alone', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const main = await createCampaign(env, orgId, { startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const side = await createCampaign(env, orgId, { kind: 'side', startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const { subscriptionId, email } = await createSubscriber(env, orgId, main)
    const soon = new Date(Date.now() + 3600_000)
    const left = await addCommitment(env, orgId, subscriptionId, main, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), next: soon })
    const kept = await addCommitment(env, orgId, subscriptionId, side, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), next: soon })

    const ended = await withOrg(env.app, orgId, tx => leaveCampaign(tx, subscriptionId, main, zonedInstant(today, '12:00', TZ)))
    expect(ended).toBe(1)
    const l = await commitmentRow(orgId, left)
    expect(toIsoDate(l.ends_on)).toBe(today)
    expect(l.left_at).not.toBeNull()
    expect(l.next_reminder_utc).toBeNull()
    const k = await commitmentRow(orgId, kept)
    expect(toIsoDate(k.ends_on)).toBe(addDays(today, 20))
    expect(k.left_at).toBeNull()
    expect(k.next_reminder_utc?.toISOString()).toBe(soon.toISOString())

    const ctx = testCtx(env)
    ctx.setNow(new Date(soon.getTime() + 30_000))
    await runReminderSweep(ctx, ctx.log)
    const mails = mailsTo(ctx.mails, email)
    expect(mails).toHaveLength(1)
    expect(parseLink(mails[0]!.unsubscribeUrl!.split('/l/')[1], 'l')).toMatchObject({ subscriptionId, orgId, campaignId: side })

    // A status change recomputes reminders without bringing the left one back.
    await withOrg(env.app, orgId, tx => setSubscriptionStatus(tx, subscriptionId, 'active'))
    expect((await commitmentRow(orgId, left)).next_reminder_utc).toBeNull()
    expect((await commitmentRow(orgId, kept)).next_reminder_utc).not.toBeNull()
    const sub = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('status').where('id', '=', subscriptionId).executeTakeFirstOrThrow())
    expect(sub.status).toBe('active')
  })

  it('drops the date picks still ahead and keeps the past ones', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { goal: 'coverage', startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const { subscriptionId } = await createSubscriber(env, orgId, campaignId)
    const past = new Date(Date.now() - 2 * 86_400_000)
    const future = new Date(Date.now() + 2 * 86_400_000)
    const row = await withOrg(env.admin, orgId, tx => tx.insertInto('pt_commitment').values({
      subscription_id: subscriptionId,
      campaign_id: campaignId,
      kind: 'dates',
      frequency: null,
      time: '07:00',
      timezone: TZ,
      duration_min: 15,
      dates: sql`${[past, future]}::timestamptz[]`,
      starts_on: addDays(today, -5),
      ends_on: addDays(today, 20),
      next_reminder_utc: future
    }).returning('id').executeTakeFirstOrThrow())

    await withOrg(env.app, orgId, tx => leaveCampaign(tx, subscriptionId, campaignId))
    const c = await commitmentRow(orgId, row.id)
    expect(c.dates.map(d => new Date(d).toISOString())).toEqual([past.toISOString()])
    expect(c.next_reminder_utc).toBeNull()
  })

  it('sends no end-of-campaign thank-you to people who left it', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -20), endDate: addDays(today, -1) })
    const stayed = await createSubscriber(env, orgId, campaignId)
    const leaver = await createSubscriber(env, orgId, campaignId)
    for (const s of [stayed, leaver]) {
      await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -20), endsOn: addDays(today, -1) })
    }
    await withOrg(env.app, orgId, tx => leaveCampaign(tx, leaver.subscriptionId, campaignId))

    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)
    await drainJobs(ctx, ctx.log)
    expect(mailsTo(ctx.mails, stayed.email)).toHaveLength(1)
    expect(mailsTo(ctx.mails, leaver.email)).toHaveLength(0)
  })

  it('a person who left a personal-start campaign is neither thanked nor completed', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 3 })
    const person = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, person.subscriptionId, campaignId, { startsOn: addDays(today, -5), entriesDone: 3 })
    await withOrg(env.app, orgId, tx => leaveCampaign(tx, person.subscriptionId, campaignId))

    const ctx = testCtx(env)
    expect((await completePersonalStart(ctx, ctx.log)).queued).toBe(0)
    const sub = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('status').where('id', '=', person.subscriptionId).executeTakeFirstOrThrow())
    expect(sub.status).toBe('active')

    // A thank-you queued before they left is skipped.
    await withOrg(env.app, orgId, tx => enqueue(tx, 'thank_you_person', { subscriptionId: person.subscriptionId, campaignId }, { orgId }))
    await drainJobs(ctx, ctx.log)
    expect(mailsTo(ctx.mails, person.email)).toHaveLength(0)
  })

  it('joining again starts a fresh commitment and keeps the left one as it was', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'none' })
    const person = await createSubscriber(env, orgId, campaignId)
    const old = await addCommitment(env, orgId, person.subscriptionId, campaignId, { startsOn: addDays(today, -5), entriesDone: 2 })
    await withOrg(env.app, orgId, tx => leaveCampaign(tx, person.subscriptionId, campaignId))
    const before = await commitmentRow(orgId, old)

    const fresh = await withOrg(env.app, orgId, async (tx) => {
      const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', person.subscriptionId).executeTakeFirstOrThrow()
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      return await insertCommitment(tx, sub, campaign, { time: '08:00', timezone: TZ })
    })
    expect(fresh.id).not.toBe(old)
    expect(fresh.left_at).toBeNull()
    expect(fresh.entries_done).toBe(0)
    expect(toIsoDate(fresh.starts_on)).toBe(today)
    expect(fresh.next_reminder_utc).not.toBeNull()
    expect(await commitmentRow(orgId, old)).toEqual(before)
  })

  it('drops out of that campaign\'s email audience', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const stayed = await createSubscriber(env, orgId, campaignId)
    const leaver = await createSubscriber(env, orgId, campaignId)
    for (const s of [stayed, leaver]) {
      await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20) })
    }
    await withOrg(env.app, orgId, tx => leaveCampaign(tx, leaver.subscriptionId, campaignId))
    const members = await withOrg(env.app, orgId, tx => ptMarketingHost.resolveAudience(tx, orgId, `${CAMPAIGN_AUDIENCE_PREFIX}${campaignId}`))
    expect(members.map(m => m.address)).toEqual([stayed.email])
  })
})

describe('stopping one prayer time', () => {
  it('ends only that prayer time and keeps it, and refuses another person\'s', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const { subscriptionId } = await createSubscriber(env, orgId, campaignId)
    const other = await createSubscriber(env, orgId, campaignId)
    const soon = new Date(Date.now() + 3600_000)
    const stopped = await addCommitment(env, orgId, subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), next: soon })
    const kept = await addCommitment(env, orgId, subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), next: soon })
    const theirs = await addCommitment(env, orgId, other.subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), next: soon })

    expect(await withOrg(env.app, orgId, tx => stopCommitment(tx, subscriptionId, stopped, zonedInstant(today, '12:00', TZ)))).toBe(true)
    const s = await commitmentRow(orgId, stopped)
    expect(toIsoDate(s.ends_on)).toBe(today)
    expect(s.left_at).not.toBeNull()
    expect(s.next_reminder_utc).toBeNull()
    expect((await commitmentRow(orgId, kept)).left_at).toBeNull()

    expect(await withOrg(env.app, orgId, tx => stopCommitment(tx, subscriptionId, theirs))).toBe(false)
    expect(await withOrg(env.app, orgId, tx => stopCommitment(tx, subscriptionId, stopped))).toBe(false)
    expect(await withOrg(env.app, orgId, tx => stopCommitment(tx, subscriptionId, 'not-a-uuid'))).toBe(false)
    expect((await commitmentRow(orgId, theirs)).left_at).toBeNull()
  })

  it('frees today\'s slot when today\'s prayer time is still ahead, and keeps it once prayed', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { goal: 'coverage', startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const { subscriptionId } = await createSubscriber(env, orgId, campaignId)
    const noon = zonedInstant(today, '12:00', TZ)
    const morning = await addCommitment(env, orgId, subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), time: '07:00' })
    const evening = await addCommitment(env, orgId, subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), time: '20:00' })
    await withOrg(env.app, orgId, async (tx) => {
      await stopCommitment(tx, subscriptionId, morning, noon)
      await stopCommitment(tx, subscriptionId, evening, noon)
    })
    expect(toIsoDate((await commitmentRow(orgId, morning)).ends_on)).toBe(today)
    expect(toIsoDate((await commitmentRow(orgId, evening)).ends_on)).toBe(addDays(today, -1))
  })

  it('leaves the daily goal and the still-praying check at once, and keeps the time already committed', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { goal: 'prayer_time', startDate: addDays(today, -5), endDate: addDays(today, 20) })
    const { subscriptionId } = await createSubscriber(env, orgId, campaignId)
    const noon = zonedInstant(today, '12:00', TZ)
    const old = await addCommitment(env, orgId, subscriptionId, campaignId, { startsOn: addDays(today, -5), endsOn: addDays(today, 20), durationMin: 15 })
    const numbers = async () => await withOrg(env.app, orgId, async (tx) => {
      const c = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      return {
        perDay: (await goalProgress(tx, c, 15, noon)).value,
        committed: await minutesCommitted(tx, c, 15, noon),
        praying: (await prayingIn(tx, campaignId, [subscriptionId], noon)).has(subscriptionId)
      }
    })
    expect(await numbers()).toEqual({ perDay: 15, committed: 90, praying: true })

    await withOrg(env.app, orgId, tx => stopCommitment(tx, subscriptionId, old, noon))
    expect(await numbers()).toEqual({ perDay: 0, committed: 90, praying: false })

    await addCommitment(env, orgId, subscriptionId, campaignId, { startsOn: addDays(today, 1), endsOn: addDays(today, 20), durationMin: 15 })
    expect(await numbers()).toEqual({ perDay: 15, committed: 90, praying: true })
  })
})
