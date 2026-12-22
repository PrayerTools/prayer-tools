// "Delete my data": the person goes, the prayer that happened stays.
import { randomUUID } from 'node:crypto'
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { normalizeCampaign } from '@prayertools/shared/campaigns'
import { addDays, todayIn, toIsoDate, zonedInstant } from '@prayertools/shared/dates'
import { liveStatTotals } from '@prayertools/shared/prayer-stats'
import { dailyGoalPercents, minutesCommitted, peopleCount } from '@prayertools/shared/stats'
import { detachSubscription } from '@prayertools/shared/subscriptions'
import { startIntercessorSeries } from '@prayertools/shared/email/series-enroll'
import { appInactivity } from '../src/daily/subscriptions'
import { purgeRemovedDevices } from '../src/daily/retention'
import { createAnonymousAccount, removeDevicesForDeletion, removedByDeletion, REMOVED_DEVICE_DAYS } from '@prayertools/shared/accounts'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { DAY } from '../src/util'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, testCtx, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const TZ = 'America/New_York'
const today = todayIn(TZ)

async function prayed(orgId: string, campaignId: string, subscriptionId: string) {
  await withOrg(env.admin, orgId, async (tx) => {
    const sub = await tx.selectFrom('pt_subscription').select('user_id').where('id', '=', subscriptionId).executeTakeFirstOrThrow()
    await tx.insertInto('pt_prayer_session').values({ id: randomUUID(), campaign_id: campaignId, subscription_id: subscriptionId, user_id: sub.user_id, source: 'app', seconds: 600, completed: true }).execute()
    await tx.insertInto('pt_person_total').values({ campaign_id: campaignId, subscription_id: subscriptionId, prayers: 1, seconds: 600 }).execute()
  })
}

// What the campaign shows for the days up to today.
async function history(orgId: string, campaignId: string) {
  return await withOrg(env.app, orgId, async (tx) => {
    const c = normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow())
    const { totals } = await liveStatTotals(tx, c)
    return {
      people: await peopleCount(tx, c),
      minutes: await minutesCommitted(tx, c),
      days: await dailyGoalPercents(tx, c, addDays(today, -5), addDays(today, -1)),
      prayers: totals.prayers,
      seconds: totals.prayer_seconds
    }
  })
}

const rows = (orgId: string, s: { subscriptionId: string, contactId: string, email: string }) => withOrg(env.admin, orgId, async tx => ({
  sub: await tx.selectFrom('pt_subscription').selectAll().where('id', '=', s.subscriptionId).executeTakeFirst(),
  commitments: await tx.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', s.subscriptionId).execute(),
  sessions: await tx.selectFrom('pt_prayer_session').select(['user_id', 'seconds']).where('subscription_id', '=', s.subscriptionId).execute(),
  totals: await tx.selectFrom('pt_person_total').select('prayers').where('subscription_id', '=', s.subscriptionId).execute(),
  contact: await tx.selectFrom('records_entries').select('id').where('id', '=', s.contactId).execute(),
  address: await tx.selectFrom('crm_channels').select('id').where('normalized_value', '=', s.email).execute()
}))

describe('deleting my data', () => {
  it('keeps the campaign\'s history and nothing that says who prayed', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -10), endDate: addDays(today, 10), goal: 'coverage' })
    const s = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -10), durationMin: 60, next: new Date(Date.now() + DAY) })
    await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -10), endsOn: addDays(today, -7), time: '12:00', durationMin: 60 })
    await prayed(orgId, campaignId, s.subscriptionId)
    const before = await history(orgId, campaignId)
    expect(before).toMatchObject({ people: 1, prayers: 1, seconds: 600 })
    expect(before.minutes).toBeGreaterThan(0)
    expect(before.days!.every(d => d > 0)).toBe(true)

    await withOrg(env.app, orgId, tx => detachSubscription(tx, s.subscriptionId))

    // A prayer time still ahead today ends yesterday (as stopping one does),
    // so only today's hour can leave the total.
    const aheadToday = zonedInstant(today, '07:00', TZ) > new Date()
    expect(await history(orgId, campaignId)).toEqual({ ...before, minutes: before.minutes - (aheadToday ? 60 : 0) })
    const after = await rows(orgId, s)
    expect(after.sub).toMatchObject({ user_id: null, contact_id: null })
    expect(after.sub!.anonymized_at).not.toBeNull()
    expect(after.contact).toHaveLength(0)
    expect(after.address).toHaveLength(0)
    expect(after.sessions).toEqual([{ user_id: null, seconds: 600 }])
    expect(after.totals).toEqual([{ prayers: 1 }])
    // The running time ends today, or yesterday if today's is still ahead; the
    // one that had ended keeps its last day.
    expect(after.commitments.map(c => toIsoDate(c.ends_on as never)).sort()).toEqual([addDays(today, -7), aheadToday ? addDays(today, -1) : today])
    expect(after.commitments.every(c => c.next_reminder_utc === null)).toBe(true)
  })

  it('leaves an ended campaign\'s final numbers alone', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -10), endDate: addDays(today, -1) })
    const s = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -10), durationMin: 60 })
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({ ended_at: new Date() }).where('id', '=', campaignId).execute())
    await prayed(orgId, campaignId, s.subscriptionId)
    const before = await history(orgId, campaignId)
    expect(before.people).toBe(1)
    await withOrg(env.app, orgId, tx => detachSubscription(tx, s.subscriptionId))
    expect(await history(orgId, campaignId)).toEqual(before)
  })

  it('is not later marked inactive, which would drop its days from the coverage', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -60), endDate: addDays(today, 10) })
    const s = await createSubscriber(env, orgId, campaignId)
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_subscription').set({ email: false, app_synced_at: new Date(), last_activity_at: new Date(Date.now() - 200 * DAY) }).where('id', '=', s.subscriptionId).execute())
    await withOrg(env.app, orgId, tx => detachSubscription(tx, s.subscriptionId))
    const ctx = testCtx(env)
    await appInactivity(ctx, ctx.log)
    expect((await rows(orgId, s)).sub!.status).toBe('active')
  })

  it('deletes a signup nobody confirmed outright', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId)
    const s = await createSubscriber(env, orgId, campaignId, { verified: false })
    await withOrg(env.app, orgId, tx => detachSubscription(tx, s.subscriptionId))
    const after = await rows(orgId, s)
    expect(after.sub).toBeUndefined()
    expect(after.contact).toHaveLength(0)
  })
})

describe('deleting the account removes its phones', () => {
  it('tells each removed phone its account was deleted, for a year', async () => {
    const userId = await createAnonymousAccount(env.admin)
    env.users.push(userId)
    const credential = hashToken(randomToken(32))
    await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: credential }).execute()
    expect(await removedByDeletion(env.app, credential)).toBe(false)
    await removeDevicesForDeletion(env.app, userId)
    expect(await env.admin.selectFrom('pt_user_device').select('id').where('user_id', '=', userId).execute()).toHaveLength(0)
    expect(await removedByDeletion(env.app, credential)).toBe(true)
    const ctx = testCtx(env)
    ctx.setNow(new Date(Date.now() + (REMOVED_DEVICE_DAYS + 1) * DAY))
    expect(await purgeRemovedDevices(ctx)).toBeGreaterThanOrEqual(1)
    expect(await removedByDeletion(env.app, credential)).toBe(false)
  })
})

describe('deleting my data on a site', () => {
  it('removes the site\'s email series, so signing up again starts it afresh', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31' })
    const s = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: '2027-01-01' })
    const start = () => withOrg(env.app, orgId, async (tx) => {
      const sub = await tx.selectFrom('pt_subscription').select(['id', 'user_id', 'timezone']).where('id', '=', s.subscriptionId).executeTakeFirstOrThrow()
      const campaign = await tx.selectFrom('pt_campaign').select(['id', 'template_key', 'start_date', 'end_date', 'timezone']).where('id', '=', campaignId).executeTakeFirstOrThrow()
      return await startIntercessorSeries(tx, orgId, sub, campaign)
    })
    expect(await start()).toBe(true)
    const userId = (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('user_id').where('id', '=', s.subscriptionId).executeTakeFirstOrThrow())).user_id!
    await withOrg(env.app, orgId, tx => detachSubscription(tx, s.subscriptionId))
    const left = await env.admin.selectFrom('pt_series_enrollment').select('id').where('user_id', '=', userId).execute()
    expect(left).toHaveLength(0)
  })
})
