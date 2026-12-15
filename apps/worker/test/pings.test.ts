import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { randomUUID } from 'node:crypto'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { bumpDim, bumpStat, prayingNow, prayingNowCached, prayingNowInCampaign } from '@prayertools/shared/stats'
import { withOrg } from '@prayertools/shared/db/scope'
import { todayIn } from '@prayertools/shared/dates'
import { recordPing, type PingInput } from '@prayertools/shared/pings'
import { countPastSession, liveStatTotals, sumFinishedDays, unsummedPrayerDays } from '@prayertools/shared/prayer-stats'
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
  // The campaign's prayers by day, summed from its sessions.
  const stats = () => withOrg(env.app, orgId, async (tx) => {
    const c = await tx.selectFrom('pt_campaign').select(['id', 'timezone', 'stats_until']).where('id', '=', campaignId).executeTakeFirstOrThrow()
    return await unsummedPrayerDays(tx, c)
  })
  const stored = () => withOrg(env.app, orgId, tx => tx.selectFrom('pt_stat_daily').select('metric').where('campaign_id', '=', campaignId).execute())
  // Moves a session's clock back, as if the previous ping was `seconds` ago.
  const age = (id: string, seconds: number) => withOrg(env.admin, orgId, tx => tx.updateTable('pt_prayer_session')
    .set({ last_ping_at: new Date(Date.now() - seconds * 1000) }).where('id', '=', id).execute())
  return { orgId, campaignId, ping, stats, stored, age }
}

describe('recordPing', () => {
  it('the first ping starts a session, counted as a prayer on the campaign\'s day', async () => {
    const { campaignId, ping, stats, stored } = await setup()
    const p = input(campaignId)
    expect(await ping(p)).toEqual({ first: true, delta: 0, subscriptionId: null })
    expect(await stats()).toEqual([{ day: todayIn(TZ), prayers: 1, seconds: 0 }])
    expect(await stored()).toEqual([])
  })

  it('later pings add the time since the previous ping, capped at 90 seconds', async () => {
    const { campaignId, ping, stats, age } = await setup()
    const p = input(campaignId)
    await ping(p)
    await age(p.id, 30)
    expect(await ping(p)).toMatchObject({ first: false, delta: 30 })
    await age(p.id, 600)
    expect(await ping(p)).toMatchObject({ first: false, delta: 90 })
    expect(await stats()).toEqual([{ day: todayIn(TZ), prayers: 1, seconds: 120 }])
  })

  it('a session that said amen adds nothing more', async () => {
    const { orgId, campaignId, ping, stats, age } = await setup()
    const p = input(campaignId)
    await ping(p)
    await withOrg(env.app, orgId, tx => tx.updateTable('pt_prayer_session').set({ completed: true }).where('id', '=', p.id).execute())
    await age(p.id, 30)
    expect(await ping(p)).toMatchObject({ first: false, delta: 0 })
    expect(await stats()).toEqual([{ day: todayIn(TZ), prayers: 1, seconds: 0 }])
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

  it('counts one campaign\'s sessions for that campaign, and every campaign\'s for the site', async () => {
    const { orgId, campaignId, ping } = await setup()
    const other = await createCampaign(env, orgId, { timezone: TZ })
    await ping(input(campaignId))
    await ping(input(other))
    await ping(input(other))
    expect(await withOrg(env.app, orgId, tx => prayingNowInCampaign(tx, campaignId))).toBe(1)
    expect(await withOrg(env.app, orgId, tx => prayingNowInCampaign(tx, other))).toBe(2)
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

describe('prayer stats summed on read', () => {
  // 03:00 in Tokyo: the day before yesterday is the last finished day, since
  // yesterday's sessions can still be counting until 06:00.
  const now = new Date('2026-06-10T03:00:00+09:00')
  const at = (iso: string, seconds: number) => ({ started_at: new Date(iso), last_ping_at: new Date(iso), seconds })

  async function campaignWithSessions(extra: ReturnType<typeof at>[] = []) {
    const { orgId, campaignId } = await setup()
    await withOrg(env.admin, orgId, tx => tx.insertInto('pt_prayer_session').values([
      at('2026-06-07T10:00:00+09:00', 30), at('2026-06-07T23:30:00+09:00', 50),
      at('2026-06-09T23:00:00+09:00', 20), at('2026-06-10T01:00:00+09:00', 10),
      ...extra
    ].map(s => ({ id: randomUUID(), campaign_id: campaignId, source: 'porch', ...s }))).execute())
    const campaign = () => withOrg(env.app, orgId, tx => tx.selectFrom('pt_campaign').select(['id', 'timezone', 'stats_until']).where('id', '=', campaignId).executeTakeFirstOrThrow())
    const daily = () => withOrg(env.app, orgId, tx => tx.selectFrom('pt_stat_daily').select(['day', 'metric', 'value']).where('campaign_id', '=', campaignId).orderBy('day').orderBy('metric').execute())
      .then(rows => rows.map(r => [String(r.day), r.metric, Number(r.value)]))
    const totals = async (at: Date) => (await withOrg(env.app, orgId, async tx => liveStatTotals(tx, await campaign(), at))).totals
    return { orgId, campaignId, campaign, daily, totals }
  }

  it('sums finished days into the daily stats once and the rest live', async () => {
    const { orgId, campaign, daily } = await campaignWithSessions()
    const live = await withOrg(env.app, orgId, async tx => unsummedPrayerDays(tx, await campaign(), now))
    expect(live).toEqual([{ day: '2026-06-09', prayers: 1, seconds: 20 }, { day: '2026-06-10', prayers: 1, seconds: 10 }])
    expect(await daily()).toEqual([['2026-06-07', 'prayer_seconds', 80], ['2026-06-07', 'prayers', 2]])
    expect((await campaign()).stats_until).toEqual(new Date('2026-06-09T00:00:00+09:00'))

    await withOrg(env.app, orgId, async tx => sumFinishedDays(tx, { ...(await campaign()), stats_until: null }, now))
    expect(await daily()).toEqual([['2026-06-07', 'prayer_seconds', 80], ['2026-06-07', 'prayers', 2]])

    const later = new Date('2026-06-11T12:00:00+09:00')
    expect(await withOrg(env.app, orgId, async tx => unsummedPrayerDays(tx, await campaign(), later))).toEqual([])
    expect(await daily()).toEqual([
      ['2026-06-07', 'prayer_seconds', 80], ['2026-06-07', 'prayers', 2],
      ['2026-06-09', 'prayer_seconds', 20], ['2026-06-09', 'prayers', 1],
      ['2026-06-10', 'prayer_seconds', 10], ['2026-06-10', 'prayers', 1]
    ])
  })

  it('two readers summing at once count each day once', async () => {
    const { orgId, campaign, daily } = await campaignWithSessions()
    const stale = await campaign()
    await Promise.all([1, 2].map(() => withOrg(env.app, orgId, tx => sumFinishedDays(tx, stale, now))))
    expect(await daily()).toEqual([['2026-06-07', 'prayer_seconds', 80], ['2026-06-07', 'prayers', 2]])
  })

  it('the read that sums a day still counts it in the totals', async () => {
    const { totals, daily } = await campaignWithSessions()
    expect(await totals(now)).toMatchObject({ prayers: 4, prayer_seconds: 110 })
    expect(await daily()).toHaveLength(2)
    expect(await totals(now)).toMatchObject({ prayers: 4, prayer_seconds: 110 })
  })

  it('a timezone change neither repeats nor drops sessions', async () => {
    // One session late on the last summed day and one early on the first live day.
    const { orgId, totals } = await campaignWithSessions([at('2026-06-08T22:00:00+09:00', 7), at('2026-06-09T03:00:00+09:00', 3)])
    const all = { prayers: 6, prayer_seconds: 120 }
    expect(await totals(now)).toMatchObject(all)
    for (const timezone of ['Pacific/Kiritimati', 'America/Los_Angeles', TZ]) {
      await withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({ timezone }).execute())
      expect(await totals(now)).toMatchObject(all)
    }
    expect(await totals(new Date('2026-06-12T12:00:00+09:00'))).toMatchObject(all)
  })

  it('a session recorded late is counted whether or not its day is summed', async () => {
    const { orgId, campaignId, daily, totals } = await campaignWithSessions()
    expect(await totals(now)).toMatchObject({ prayers: 4, prayer_seconds: 110 })
    const record = (iso: string, seconds: number) => withOrg(env.app, orgId, async (tx) => {
      await tx.insertInto('pt_prayer_session').values({ id: randomUUID(), campaign_id: campaignId, source: 'app', completed: true, ...at(iso, seconds) }).execute()
      await countPastSession(tx, campaignId, new Date(iso), seconds, now)
    })
    await record('2026-06-07T12:00:00+09:00', 40)
    await record('2026-06-09T12:00:00+09:00', 15)
    await record('2026-06-10T02:30:00+09:00', 5)
    expect(await daily()).toEqual([['2026-06-07', 'prayer_seconds', 120], ['2026-06-07', 'prayers', 3]])
    expect(await totals(now)).toMatchObject({ prayers: 7, prayer_seconds: 170 })
    expect(await totals(new Date('2026-06-12T12:00:00+09:00'))).toMatchObject({ prayers: 7, prayer_seconds: 170 })
  })
})
