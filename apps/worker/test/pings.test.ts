import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { randomUUID } from 'node:crypto'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { bumpDim, bumpStat, prayingNow, prayingNowCached } from '@prayertools/shared/stats'
import { withOrg } from '@prayertools/shared/db/scope'
import { todayIn } from '@prayertools/shared/dates'
import { recordPing, type PingInput } from '@prayertools/shared/pings'
import { APP_URL, cleanup, closeEnv, createCampaign, createSite, createSubscriber, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const TZ = 'Asia/Tokyo'

function input(campaignId: string, o: Partial<PingInput> = {}): PingInput {
  return { id: randomUUID(), campaignId, day: 3, language: 'en', source: 'porch', subscriptionId: null, userId: null, visitor: randomUUID(), country: 'FR', ...o }
}

async function setup() {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { timezone: TZ })
  const ping = (p: PingInput) => withOrg(env.app, orgId, tx => recordPing(tx, p))
  const stats = async () => Object.fromEntries((await withOrg(env.app, orgId, tx => tx.selectFrom('pt_stat_daily').select(['metric', 'value', 'day']).where('campaign_id', '=', campaignId).execute()))
    .map(r => [r.metric, { value: Number(r.value), day: String(r.day) }]))
  // Moves a session's clock back, as if the previous ping was `seconds` ago.
  const age = (id: string, seconds: number) => withOrg(env.admin, orgId, tx => tx.updateTable('pt_prayer_session')
    .set({ last_ping_at: new Date(Date.now() - seconds * 1000) }).where('id', '=', id).execute())
  return { orgId, campaignId, ping, stats, age }
}

describe('recordPing', () => {
  it('the first ping starts a session and counts a prayer on the campaign\'s day', async () => {
    const { campaignId, ping, stats } = await setup()
    const p = input(campaignId)
    expect(await ping(p)).toEqual({ first: true, delta: 0, subscriptionId: null })
    expect(await stats()).toEqual({ prayers: { value: 1, day: todayIn(TZ) } })
  })

  it('later pings add the time since the previous ping, capped at a minute', async () => {
    const { campaignId, ping, stats, age } = await setup()
    const p = input(campaignId)
    await ping(p)
    await age(p.id, 30)
    expect(await ping(p)).toMatchObject({ first: false, delta: 30 })
    await age(p.id, 600)
    expect(await ping(p)).toMatchObject({ first: false, delta: 60 })
    expect((await stats()).prayer_seconds?.value).toBe(90)
    expect((await stats()).prayers?.value).toBe(1)
  })

  it('a session that said amen adds nothing more', async () => {
    const { orgId, campaignId, ping, stats, age } = await setup()
    const p = input(campaignId)
    await ping(p)
    await withOrg(env.app, orgId, tx => tx.updateTable('pt_prayer_session').set({ completed: true }).where('id', '=', p.id).execute())
    await age(p.id, 30)
    expect(await ping(p)).toMatchObject({ first: false, delta: 0 })
    expect(await stats()).toEqual({ prayers: { value: 1, day: todayIn(TZ) } })
  })

  it('returns null and records nothing for a draft or unknown campaign', async () => {
    const { orgId, ping } = await setup()
    const draft = await createCampaign(env, orgId, { published: false })
    expect(await ping(input(draft))).toBeNull()
    expect(await ping(input(randomUUID()))).toBeNull()
    const sessions = await withOrg(env.app, orgId, tx => tx.selectFrom('pt_prayer_session').select('id').execute())
    expect(sessions).toHaveLength(0)
  })

  it('a subscriber\'s pings add to their totals and mark them active', async () => {
    const { orgId, campaignId, ping, age } = await setup()
    const { subscriptionId } = await createSubscriber(env, orgId, campaignId, { lastActivityAt: new Date('2026-01-01') })
    const p = input(campaignId, { subscriptionId })
    expect(await ping(p)).toMatchObject({ first: true, subscriptionId })
    await age(p.id, 20)
    expect(await ping(input(campaignId, { id: p.id }))).toMatchObject({ first: false, delta: 20, subscriptionId })
    const total = await withOrg(env.app, orgId, tx => tx.selectFrom('pt_person_total').select(['prayers', 'seconds']).where('subscription_id', '=', subscriptionId).executeTakeFirstOrThrow())
    expect({ prayers: Number(total.prayers), seconds: Number(total.seconds) }).toEqual({ prayers: 1, seconds: 20 })
    const sub = await withOrg(env.app, orgId, tx => tx.selectFrom('pt_subscription').select('last_activity_at').where('id', '=', subscriptionId).executeTakeFirstOrThrow())
    expect(sub.last_activity_at!.getTime()).toBeGreaterThan(Date.now() - 60_000)
  })

})

describe('daily stats under prepared statements', () => {
  it('bumpStat and bumpDim match their unique index in a generic plan', async () => {
    const { orgId, campaignId } = await setup()
    const prepared = createDb(APP_URL, { max: 1, prepare: true })
    try {
      for (let i = 0; i < 3; i++) {
        await withOrg(prepared, orgId, async (tx) => {
          await sql`select set_config('plan_cache_mode', 'force_generic_plan', true)`.execute(tx)
          await bumpStat(tx, campaignId, '2026-12-03', 'signups')
          await bumpStat(tx, null, '2026-12-03', 'pageviews')
          await bumpDim(tx, campaignId, '2026-12-03', 'country', 'FR')
        })
      }
      const rows = await withOrg(env.app, orgId, tx => tx.selectFrom('pt_stat_daily').select(['metric', 'value']).where('day', '=', '2026-12-03').orderBy('metric').execute())
      expect(rows.map(r => [r.metric, Number(r.value)])).toEqual([['pageviews', 3], ['signups', 3]])
    } finally {
      await prepared.destroy()
    }
  })
})

describe('praying now', () => {
  it('counts each visitor once among sessions that pinged in the last five minutes', async () => {
    const { orgId, campaignId, ping, age } = await setup()
    const visitor = randomUUID()
    await ping(input(campaignId, { visitor }))
    await ping(input(campaignId, { visitor }))
    await ping(input(campaignId))
    const quiet = input(campaignId)
    await ping(quiet)
    await age(quiet.id, 4 * 60)
    const gone = input(campaignId)
    await ping(gone)
    await age(gone.id, 6 * 60)
    expect(await withOrg(env.app, orgId, tx => prayingNow(tx))).toBe(3)
  })

  it('the cached count is kept for a minute per site', async () => {
    const { orgId, campaignId, ping } = await setup()
    const t = Date.now()
    await ping(input(campaignId))
    expect(await withOrg(env.app, orgId, tx => prayingNowCached(tx, orgId, t))).toBe(1)
    await ping(input(campaignId))
    expect(await withOrg(env.app, orgId, tx => prayingNowCached(tx, orgId, t + 59_000))).toBe(1)
    expect(await withOrg(env.app, orgId, tx => prayingNowCached(tx, orgId, t + 61_000))).toBe(2)
  })
})
