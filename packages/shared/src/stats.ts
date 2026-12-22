// Per-site stats: daily counters per site and campaign, kept indefinitely;
// raw events for a limited window. Everything runs inside the site's org.
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import type { Goal, SubscriptionStatus } from './db/schema'
import { DEFAULT_GOAL_TARGET, campaignEndDate, campaignStatus, displayLength, goalTarget, slotMinutes, type CampaignDates } from './setup'
import { addDays, localDateOf, todayIn } from './dates'
import { buildGrid, campaignWindow, coverageByDay, coveragePercent, coverageWindow } from './coverage'
import { occurrenceCount, occurrences, type CommitmentRule } from './schedule'

// Written into the SQL as a literal: an ON CONFLICT target must match the
// unique index's expression even in a prepared statement's generic plan.
const NO_CAMPAIGN = sql.lit('00000000-0000-0000-0000-000000000000')

export const METRICS = ['pageviews', 'visitors', 'signups', 'verifications', 'prayers', 'prayer_seconds', 'shares', 'share_signups', 'stories', 'group_prayers'] as const
export type Metric = typeof METRICS[number]

export async function bumpStat(tx: Tx, campaignId: string | null, day: string, metric: Metric, by = 1): Promise<void> {
  if (!by) return
  await sql`
    INSERT INTO pt_stat_daily (campaign_id, day, metric, value)
    VALUES (${campaignId}, ${day}, ${metric}, ${by})
    ON CONFLICT (org_id, (coalesce(campaign_id, ${NO_CAMPAIGN}::uuid)), day, metric)
    DO UPDATE SET value = pt_stat_daily.value + EXCLUDED.value
  `.execute(tx)
}

export async function bumpDim(tx: Tx, campaignId: string | null, day: string, dim: string, key: string, by = 1): Promise<void> {
  const k = key.slice(0, 120)
  if (!k) return
  await sql`
    INSERT INTO pt_stat_dim_daily (campaign_id, day, dim, key, value)
    VALUES (${campaignId}, ${day}, ${dim}, ${k}, ${by})
    ON CONFLICT (org_id, (coalesce(campaign_id, ${NO_CAMPAIGN}::uuid)), day, dim, key)
    DO UPDATE SET value = pt_stat_dim_daily.value + EXCLUDED.value
  `.execute(tx)
}

// True the first time a visitor is seen on the site that day.
export async function recordVisitor(tx: Tx, day: string, visitorHash: string): Promise<boolean> {
  const row = await tx
    .insertInto('pt_stat_visitor_day')
    .values({ day, visitor_hash: visitorHash })
    .onConflict(oc => oc.doNothing())
    .returning('day')
    .executeTakeFirst()
  return !!row
}

export async function recordEvent(tx: Tx, e: { campaignId: string | null, type: string, visitorHash?: string | null, country?: string | null, source?: string | null, meta?: Record<string, unknown> }): Promise<void> {
  await tx
    .insertInto('pt_event')
    .values({
      campaign_id: e.campaignId,
      type: e.type,
      visitor_hash: e.visitorHash ?? null,
      country: e.country ?? null,
      source: e.source ?? null,
      meta: sql`${JSON.stringify(e.meta ?? {})}::text::jsonb`
    })
    .execute()
}

export interface CampaignForCount extends CampaignDates {
  id: string
  goal: Goal
  goal_target: number | null
  slot_min?: number | null
}

// People signed up to a campaign. Web people count once their email is
// verified; app people once they joined and created a reminder. Fixed
// campaigns count everyone who committed (completed included, and people who
// have since deleted their data); ongoing ones
// count people with an active commitment, as of the last day once ended.
export async function peopleCount(tx: Tx, c: CampaignForCount, now: Date = new Date()): Promise<number> {
  const ended = campaignStatus(c, now) === 'ended'
  const day = (ended && campaignEndDate(c)) || todayIn(c.timezone, now)
  const fixed = displayLength(c) === 'fixed'
  let q = tx
    .selectFrom('pt_commitment as cm')
    .innerJoin('pt_subscription as s', 's.id', 'cm.subscription_id')
    .select(eb => eb.fn.count<string>('s.id').distinct().as('n'))
    .where('cm.campaign_id', '=', c.id)
    .where(eb => eb.or([eb('s.verified_at', 'is not', null), eb('s.app_synced_at', 'is not', null)]))
  if (!fixed) {
    q = q
      .where('s.status', 'in', countedStatuses(ended))
      .where('cm.paused', '=', false)
      .where('cm.left_at', 'is', null)
      .where(eb => eb.or([eb('cm.ends_on', 'is', null), eb('cm.ends_on', '>=', day)]))
  }
  const row = await q.executeTakeFirst()
  return Number(row?.n ?? 0)
}

// Minutes of prayer the campaign's prayer times committed to, from its start to its
// last day (today while it runs); personal-start times from their own start.
export async function minutesCommitted(tx: Tx, c: CampaignForCount, defaultMinutes = 15, now: Date = new Date()): Promise<number> {
  const ended = campaignStatus(c, now) === 'ended'
  const rules = await activeRules(tx, c.id, { ended })
  const from = c.start_mode === 'date' && c.start_date ? c.start_date : '0001-01-01'
  const to = (ended && campaignEndDate(c)) || todayIn(c.timezone, now)
  let total = 0
  for (const r of rules) {
    if (!r.paused) total += occurrenceCount(r, from, to) * (r.duration_min ?? defaultMinutes)
  }
  return total
}

// Everyone who has signed up to a campaign since it began: confirmed sign-ups
// with a prayer time in it, whatever has happened to them since.
export async function signupsCount(tx: Tx, campaignId: string): Promise<number> {
  const row = await tx
    .selectFrom('pt_commitment as cm')
    .innerJoin('pt_subscription as s', 's.id', 'cm.subscription_id')
    .select(eb => eb.fn.count<string>('s.id').distinct().as('n'))
    .where('cm.campaign_id', '=', campaignId)
    .where(eb => eb.or([eb('s.verified_at', 'is not', null), eb('s.app_synced_at', 'is not', null)]))
    .executeTakeFirst()
  return Number(row?.n ?? 0)
}

// Ending a campaign completes the subscriptions it leaves with nothing open,
// so its final numbers keep them.
function countedStatuses(ended: boolean): SubscriptionStatus[] {
  return ended ? ['active', 'completed'] : ['active']
}

export async function activeRules(tx: Tx, campaignId: string, opts: { ended?: boolean } = {}): Promise<(CommitmentRule & { subscription_id: string, left_at: Date | null })[]> {
  const rows = await tx
    .selectFrom('pt_commitment as cm')
    .innerJoin('pt_subscription as s', 's.id', 'cm.subscription_id')
    .select(['cm.subscription_id', 'cm.kind', 'cm.frequency', 'cm.days_of_week', 'cm.day_of_month', 'cm.time', 'cm.timezone', 'cm.duration_min', 'cm.dates', 'cm.starts_on', 'cm.ends_on', 'cm.paused', 'cm.left_at'])
    .where('cm.campaign_id', '=', campaignId)
    .where('s.status', 'in', countedStatuses(!!opts.ended))
    .where(eb => eb.or([eb('s.verified_at', 'is not', null), eb('s.app_synced_at', 'is not', null)]))
    .execute()
  return rows.map(r => ({
    ...r,
    starts_on: typeof r.starts_on === 'string' ? r.starts_on : new Date(r.starts_on as unknown as Date).toISOString().slice(0, 10),
    ends_on: r.ends_on ? (typeof r.ends_on === 'string' ? r.ends_on : new Date(r.ends_on as unknown as Date).toISOString().slice(0, 10)) : null
  }))
}

export interface GoalProgress {
  goal: Goal
  people: number
  // prayer_time: committed minutes per day; coverage: percent of slots covered
  // in the campaign's coverage window.
  value: number
  target: number | null
  percent: number | null
}

export async function goalProgress(tx: Tx, c: CampaignForCount, defaultMinutes = 15, now: Date = new Date()): Promise<GoalProgress> {
  const people = await peopleCount(tx, c, now)
  if (c.goal === 'people') {
    const target = goalTarget(c)
    return { goal: c.goal, people, value: people, target, percent: target ? Math.min(100, Math.round(people / target * 100)) : null }
  }
  const rules = await activeRules(tx, c.id, { ended: campaignStatus(c, now) === 'ended' })
  if (c.goal === 'prayer_time') {
    let perDay = 0
    for (const r of rules) {
      if (r.paused || r.left_at) continue
      const minutes = r.duration_min ?? defaultMinutes
      perDay += r.kind === 'dates' ? 0 : r.frequency === 'daily' ? minutes : r.frequency === 'monthly' ? minutes * 12 / 365 : minutes * r.days_of_week.length / 7
    }
    const target = c.goal_target ?? DEFAULT_GOAL_TARGET.prayer_time
    return { goal: c.goal, people, value: Math.round(perDay), target, percent: Math.min(100, Math.round(perDay / target * 100)) }
  }
  if (c.start_date && c.end_date) {
    const window = coverageWindow(c.start_date, c.end_date, c.timezone, now)
    const grid = buildGrid(window.startDate, window.endDate, c.timezone, rules, defaultMinutes, slotMinutes(c))
    const pct = coveragePercent(grid.slots)
    return { goal: c.goal, people, value: pct, target: 100, percent: Math.round(pct) }
  }
  return { goal: c.goal, people, value: 0, target: 100, percent: 0 }
}

// Each day's share of a coverage or prayer-time goal from `from` to `to` (campaign
// timezone). Null for goals without a daily amount.
export async function dailyGoalPercents(tx: Tx, c: CampaignForCount, from: string, to: string, defaultMinutes = 15, now: Date = new Date()): Promise<number[] | null> {
  if (c.goal === 'people') return null
  return dailyPercents(c, await activeRules(tx, c.id, { ended: campaignStatus(c, now) === 'ended' }), from, to, defaultMinutes)
}

// Coverage: the share of the day's slots with someone praying. Prayer time: the
// minutes committed that day against the daily target. Rounded down, so only a
// day that reaches its goal shows 100.
export function dailyPercents(c: Pick<CampaignForCount, 'goal' | 'goal_target' | 'timezone' | 'slot_min'>, rules: CommitmentRule[], from: string, to: string, defaultMinutes = 15): number[] {
  if (c.goal === 'coverage') {
    const grid = buildGrid(from, to, c.timezone, rules, defaultMinutes, slotMinutes(c))
    return coverageByDay(grid, from, to, c.timezone).map(d => Math.floor(d.percent))
  }
  const window = campaignWindow(from, to, c.timezone)
  const minutes = new Map<string, number>()
  for (const r of rules) {
    if (r.paused) continue
    for (const at of occurrences(r, window.start, window.end)) {
      const day = localDateOf(at, c.timezone)
      minutes.set(day, (minutes.get(day) ?? 0) + (r.duration_min ?? defaultMinutes))
    }
  }
  const target = c.goal_target ?? DEFAULT_GOAL_TARGET.prayer_time
  const out: number[] = []
  for (let day = from; day <= to; day = addDays(day, 1)) out.push(Math.min(100, Math.floor((minutes.get(day) ?? 0) / target * 100)))
  return out
}

// People, not sessions: one person can have several day pages or tabs open.
// Counts everyone who pinged in the last five minutes.
export async function prayingNow(tx: Tx, windowSeconds = 300): Promise<number> {
  const row = await tx
    .selectFrom('pt_prayer_session')
    .select(sql<string>`count(DISTINCT coalesce(visitor, user_id::text, id::text))`.as('n'))
    .where('last_ping_at', '>', new Date(Date.now() - windowSeconds * 1000))
    .where('started_at', '>', new Date(Date.now() - 6 * 3600 * 1000))
    .where('completed', '=', false)
    .executeTakeFirst()
  return Number(row?.n ?? 0)
}

// prayingNow for one campaign: the people praying in campaign `campaignId`,
// for the admin stats page with that campaign chosen.
export async function prayingNowInCampaign(tx: Tx, campaignId: string, windowSeconds = 300): Promise<number> {
  const row = await tx
    .selectFrom('pt_prayer_session')
    .select(sql<string>`count(DISTINCT coalesce(visitor, user_id::text, id::text))`.as('n'))
    .where('campaign_id', '=', campaignId)
    .where('last_ping_at', '>', new Date(Date.now() - windowSeconds * 1000))
    .where('started_at', '>', new Date(Date.now() - 6 * 3600 * 1000))
    .where('completed', '=', false)
    .executeTakeFirst()
  return Number(row?.n ?? 0)
}

const PRAYING_NOW_TTL_MS = 60_000
const prayingNowCache = new Map<string, { value: Promise<number>, expires: number }>()

// prayingNow for a site, kept for a minute in this process, so pings and
// pages share one count per site instead of each running it. `tx` must be
// scoped to `orgId`.
export async function prayingNowCached(tx: Tx, orgId: string, now = Date.now()): Promise<number> {
  const hit = prayingNowCache.get(orgId)
  if (hit && hit.expires > now) return await hit.value
  if (prayingNowCache.size > 10_000) {
    for (const [key, entry] of prayingNowCache) if (entry.expires <= now) prayingNowCache.delete(key)
  }
  const value = prayingNow(tx)
  prayingNowCache.set(orgId, { value, expires: now + PRAYING_NOW_TTL_MS })
  value.catch(() => prayingNowCache.delete(orgId))
  return await value
}

export async function statTotals(tx: Tx, campaignId: string | null, from?: string, to?: string): Promise<Record<string, number>> {
  let q = tx.selectFrom('pt_stat_daily').select(['metric', eb => eb.fn.sum<string>('value').as('total')]).groupBy('metric')
  q = campaignId ? q.where('campaign_id', '=', campaignId) : q
  if (from) q = q.where('day', '>=', from)
  if (to) q = q.where('day', '<=', to)
  const rows = await q.execute()
  return Object.fromEntries(rows.map(r => [r.metric, Number(r.total ?? 0)]))
}
