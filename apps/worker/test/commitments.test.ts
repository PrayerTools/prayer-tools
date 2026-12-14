import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { addDays, todayIn, toIsoDate } from '@prayertools/shared/dates'
import { CommitmentLimitError, createWebSignup, insertCommitment, MAX_COMMITMENTS_PER_CAMPAIGN, type RuleInput } from '@prayertools/shared/subscriptions'
import { cleanup, closeEnv, createCampaign, createSite, createSubscriber, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const TZ = 'America/New_York'
const at = (i: number): RuleInput => ({ time: `${String(i % 24).padStart(2, '0')}:${i < 24 ? '00' : '30'}`, timezone: TZ })

async function person() {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
  const { subscriptionId, email } = await createSubscriber(env, orgId, campaignId)
  const add = (rule: RuleInput) => withOrg(env.app, orgId, async (tx) => {
    const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirstOrThrow()
    const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
    return await insertCommitment(tx, sub, campaign, rule)
  })
  const count = async () => (await withOrg(env.app, orgId, tx => tx.selectFrom('pt_commitment').select('id').where('subscription_id', '=', subscriptionId).execute())).length
  return { orgId, campaignId, email, add, count }
}

describe('commitment limits', () => {
  it('returns the prayer time a person already has instead of adding it again', async () => {
    const p = await person()
    const first = await p.add({ time: '08:00', timezone: TZ })
    const again = await p.add({ time: '08:00', timezone: TZ })
    expect(again.id).toBe(first.id)
    expect((await p.add({ time: '09:00', timezone: TZ })).id).not.toBe(first.id)
    expect(await p.count()).toBe(2)
  })

  it('gives two saves of the same prayer time at once one prayer time', async () => {
    const p = await person()
    const [a, b] = await Promise.all([p.add({ time: '08:00', timezone: TZ }), p.add({ time: '08:00', timezone: TZ })])
    expect(a.id).toBe(b.id)
    expect(await p.count()).toBe(1)
  })

  it('refuses a prayer time past the limit per campaign', async () => {
    const p = await person()
    for (let i = 0; i < MAX_COMMITMENTS_PER_CAMPAIGN; i++) await p.add(at(i))
    await expect(p.add(at(MAX_COMMITMENTS_PER_CAMPAIGN))).rejects.toBeInstanceOf(CommitmentLimitError)
    expect(await p.count()).toBe(MAX_COMMITMENTS_PER_CAMPAIGN)
  })

  it('keeps a signup working once the address holds the most prayer times', async () => {
    const p = await person()
    for (let i = 0; i < MAX_COMMITMENTS_PER_CAMPAIGN; i++) await p.add(at(i))
    await withOrg(env.app, p.orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', p.campaignId).executeTakeFirstOrThrow()
      await createWebSignup(tx, { campaign, email: p.email, language: 'en', timezone: TZ, commitments: [at(30), at(31)], consents: {}, preVerified: true, capture: { surface: 'test', source: 'test' } })
    })
    expect(await p.count()).toBe(MAX_COMMITMENTS_PER_CAMPAIGN)
  })
})

describe('personal-start campaign with a start date', () => {
  async function startsOn(startDate: string) {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 4, startDate })
    const { subscriptionId } = await createSubscriber(env, orgId, campaignId)
    const c = await withOrg(env.app, orgId, async (tx) => {
      const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirstOrThrow()
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      return await insertCommitment(tx, sub, campaign, { time: '08:00', timezone: TZ })
    })
    return toIsoDate(c.starts_on as unknown as string)
  }

  it('starts people who sign up before the start date on it, at day 1', async () => {
    const start = addDays(todayIn(TZ), 5)
    expect(await startsOn(start)).toBe(start)
  })

  it('starts people who sign up after the start date on the day they sign up', async () => {
    expect(await startsOn(addDays(todayIn(TZ), -3))).toBe(todayIn(TZ))
  })
})

