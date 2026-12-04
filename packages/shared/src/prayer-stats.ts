// A campaign's prayers and prayer seconds by day, summed from prayer sessions
// when they're read rather than written by each ping. Sessions of finished
// days are summed into pt_stat_daily once; `pt_campaign.stats_until` is the
// instant up to which they are summed. Later sessions are summed live.
// pt_stat_daily also holds days with no sessions behind them (imported history).
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import { todayIn, zonedInstant } from './dates'
import { statTotals } from './stats'

// A session keeps counting for up to six hours after it starts, so a day is
// finished six hours after it ends.
const SETTLE_MS = 6 * 3600_000

// A session that started more recently than this can't be on a finished day.
// The hour under SETTLE_MS allows for a sum running on another server's clock.
const PAST_SESSION_MS = SETTLE_MS - 3600_000

export interface PrayerCampaign {
  id: string
  timezone: string
  stats_until: Date | string | null
}

export interface PrayerDay {
  day: string
  prayers: number
  seconds: number
}

// The end of the last finished day in the campaign's timezone.
export function finishedUntil(timezone: string, now: Date = new Date()): Date {
  return zonedInstant(todayIn(timezone, new Date(now.getTime() - SETTLE_MS)), '00:00', timezone)
}

// Sums the sessions of finished days not yet summed into pt_stat_daily.
// Concurrent callers queue on the campaign row, and only one sums each day.
// The row is locked in a statement of its own, so the sum sees every session
// committed while it waited.
export async function sumFinishedDays(tx: Tx, c: PrayerCampaign, now: Date = new Date()): Promise<void> {
  if (c.stats_until && new Date(c.stats_until) >= finishedUntil(c.timezone, now)) return
  const locked = await sql<{ timezone: string, since: string | null }>`
    SELECT timezone, stats_until::text AS since FROM pt_campaign WHERE id = ${c.id}::uuid FOR NO KEY UPDATE
  `.execute(tx)
  const row = locked.rows[0]
  if (!row) return
  const until = finishedUntil(row.timezone, now)
  await sql`
    WITH claim AS (
      UPDATE pt_campaign SET stats_until = ${until}::timestamptz
       WHERE id = ${c.id}::uuid AND (stats_until IS NULL OR stats_until < ${until}::timestamptz)
      RETURNING 1
    ), sums AS (
      SELECT (s.started_at AT TIME ZONE ${row.timezone})::date AS day, count(*) AS prayers, sum(s.seconds) AS seconds
        FROM pt_prayer_session s, claim
       WHERE s.campaign_id = ${c.id}::uuid
         ${row.since ? sql`AND s.started_at >= ${row.since}::timestamptz` : sql``}
         AND s.started_at < ${until}::timestamptz
       GROUP BY 1
    )
    INSERT INTO pt_stat_daily (campaign_id, day, metric, value)
    SELECT ${c.id}::uuid, sums.day, m.metric, m.value
      FROM sums, LATERAL (VALUES ('prayers', sums.prayers), ('prayer_seconds', sums.seconds)) AS m(metric, value)
     WHERE m.value > 0
    ON CONFLICT (org_id, (coalesce(campaign_id, '00000000-0000-0000-0000-000000000000'::uuid)), day, metric)
    DO UPDATE SET value = pt_stat_daily.value + EXCLUDED.value
  `.execute(tx)
}

// Sessions from stats_until on, summed live by day. Sums finished days first.
export async function unsummedPrayerDays(tx: Tx, c: PrayerCampaign, now: Date = new Date()): Promise<PrayerDay[]> {
  await sumFinishedDays(tx, c, now)
  const res = await sql<{ day: string, prayers: string, seconds: string | null }>`
    SELECT (s.started_at AT TIME ZONE k.timezone)::date::text AS day, count(*) AS prayers, sum(s.seconds) AS seconds
      FROM pt_prayer_session s
      JOIN pt_campaign k ON k.id = s.campaign_id
     WHERE s.campaign_id = ${c.id}::uuid
       AND (k.stats_until IS NULL OR s.started_at >= k.stats_until)
     GROUP BY 1
     ORDER BY 1
  `.execute(tx)
  return res.rows.map(r => ({ day: r.day, prayers: Number(r.prayers), seconds: Number(r.seconds ?? 0) }))
}

// Every metric's total for a campaign, or for the whole site, with the
// prayers and prayer seconds not yet summed added in. `live` is those, by day.
export async function liveStatTotals(tx: Tx, campaign: PrayerCampaign | null, now: Date = new Date()): Promise<{ totals: Record<string, number>, live: PrayerDay[] }> {
  const campaigns = campaign ? [campaign] : await tx.selectFrom('pt_campaign').select(['id', 'timezone', 'stats_until']).execute()
  // Before the stored totals: reading the live days sums finished ones into pt_stat_daily.
  const live: PrayerDay[] = []
  for (const c of campaigns) live.push(...await unsummedPrayerDays(tx, c, now))
  const totals = await statTotals(tx, campaign?.id ?? null)
  for (const d of live) {
    totals.prayers = (totals.prayers ?? 0) + d.prayers
    totals.prayer_seconds = (totals.prayer_seconds ?? 0) + d.seconds
  }
  return { totals, live }
}

// For a session recorded with a start time in the past, such as a prayer the
// app made offline: adds it to pt_stat_daily when its day is already summed,
// and holds off a concurrent sum until this transaction ends.
export async function countPastSession(tx: Tx, campaignId: string, startedAt: Date, seconds: number, now: Date = new Date()): Promise<void> {
  if (startedAt.getTime() > now.getTime() - PAST_SESSION_MS) return
  await sql`
    WITH k AS (
      SELECT timezone, stats_until FROM pt_campaign WHERE id = ${campaignId}::uuid FOR NO KEY UPDATE
    )
    INSERT INTO pt_stat_daily (campaign_id, day, metric, value)
    SELECT ${campaignId}::uuid, (${startedAt}::timestamptz AT TIME ZONE k.timezone)::date, m.metric, m.value
      FROM k, LATERAL (VALUES ('prayers', 1), ('prayer_seconds', ${seconds}::int)) AS m(metric, value)
     WHERE ${startedAt}::timestamptz < k.stats_until AND m.value > 0
    ON CONFLICT (org_id, (coalesce(campaign_id, '00000000-0000-0000-0000-000000000000'::uuid)), day, metric)
    DO UPDATE SET value = pt_stat_daily.value + EXCLUDED.value
  `.execute(tx)
}
