// When two subscriptions of one person on a site merge, prayer times both
// hold become one, and every other prayer time is kept, however many.
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { mergeSubscriptionInto } from '@prayertools/shared/subscription-merge'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

async function commitmentsOf(orgId: string, subId: string) {
  return await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', subId).orderBy('time').execute())
}

describe('merging two subscriptions of one person', () => {
  it('makes one of a prayer time both hold, and keeps the others', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const web = await createSubscriber(env, orgId, campaignId)
    const app = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, web.subscriptionId, campaignId, { time: '08:00', startsOn: '2026-03-01' })
    await addCommitment(env, orgId, web.subscriptionId, campaignId, { time: '09:00', startsOn: '2026-03-01' })
    await addCommitment(env, orgId, app.subscriptionId, campaignId, { time: '08:00', startsOn: '2026-02-01', endsOn: '2026-12-31' })
    await addCommitment(env, orgId, app.subscriptionId, campaignId, { time: '10:00', startsOn: '2026-02-01' })

    await withOrg(env.admin, orgId, tx => mergeSubscriptionInto(tx, web.subscriptionId, app.subscriptionId))

    const rows = await commitmentsOf(orgId, web.subscriptionId)
    expect(rows.map(r => String(r.time).slice(0, 5))).toEqual(['08:00', '09:00', '10:00'])
    // The earlier start of the two; no end, as the kept one had none.
    expect(rows[0]!.starts_on).toBe('2026-02-01')
    expect(rows[0]!.ends_on).toBeNull()
  })

  it('sends reminder emails for a prayer time from the phone when the web subscription has them on', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const web = await createSubscriber(env, orgId, campaignId)
    const app = await createSubscriber(env, orgId, campaignId)
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_subscription').set({ email: false }).where('id', '=', app.subscriptionId).execute())
    await addCommitment(env, orgId, app.subscriptionId, campaignId, { time: '10:00', startsOn: '2026-02-01', next: null })

    await withOrg(env.admin, orgId, tx => mergeSubscriptionInto(tx, web.subscriptionId, app.subscriptionId))

    const rows = await commitmentsOf(orgId, web.subscriptionId)
    expect(rows).toHaveLength(1)
    expect(rows[0]!.next_reminder_utc).not.toBeNull()
  })

  it('keeps the further progress of a personal-start prayer time both hold, and the sent reminders', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 30 })
    const web = await createSubscriber(env, orgId, campaignId)
    const app = await createSubscriber(env, orgId, campaignId)
    const kept = await addCommitment(env, orgId, web.subscriptionId, campaignId, { time: '08:00', startsOn: '2026-03-01', entriesDone: 2 })
    const dropped = await addCommitment(env, orgId, app.subscriptionId, campaignId, { time: '08:00', startsOn: '2026-03-01', entriesDone: 5, advancedOn: '2026-03-05' })
    await withOrg(env.admin, orgId, tx => tx.insertInto('pt_reminder_sent').values({ commitment_id: dropped, local_date: '2026-03-05', sent_at: new Date() }).execute())

    await withOrg(env.admin, orgId, tx => mergeSubscriptionInto(tx, web.subscriptionId, app.subscriptionId))

    const rows = await commitmentsOf(orgId, web.subscriptionId)
    expect(rows).toHaveLength(1)
    expect(rows[0]!.id).toBe(kept)
    expect(rows[0]!.entries_done).toBe(5)
    expect(rows[0]!.advanced_on).toBe('2026-03-05')
    const sent = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_reminder_sent').select('local_date').where('commitment_id', '=', kept).execute())
    expect(sent.map(s => s.local_date)).toEqual(['2026-03-05'])
  })
})
