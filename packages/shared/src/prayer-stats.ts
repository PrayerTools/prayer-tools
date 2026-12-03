// A campaign's prayers and prayer seconds by day, summed from prayer sessions
// when they're read rather than written by each ping. Finished days are
// summed into pt_stat_daily once; `pt_campaign.stats_through` is the last day
// summed. Later days are summed live. pt_stat_daily also holds days with no
// sessions behind them (imported history).
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import { addDays, todayIn, toIsoDate } from './dates'

// A session keeps counting for up to six hours after it starts, so a day is
// finished six hours after it ends.
const SETTLE_MS = 6 * 3600_000

export interface PrayerCampaign {
  id: string
  timezone: string
  stats_through: string | Date | null
}

export interface PrayerDay {
  day: string
  prayers: number
  seconds: number
}

// The last finished day in the campaign's timezone.
export function finishedThrough(timezone: string, now: Date = new Date()): string {
  return addDays(todayIn(timezone, new Date(now.getTime() - SETTLE_MS)), -1)
}

// Sums finished days not yet summed into pt_stat_daily. Concurrent callers
// queue on the campaign row, and only one sums each day.
export async function sumFinishedDays(tx: Tx, c: PrayerCampaign, now: Date = new Date()): Promise<void> {
  const through = finishedThrough(c.timezone, now)
  const summed = toIsoDate(c.stats_through)
  if (summed && summed >= through) return
  await sql`
    WITH prev AS (
      SELECT stats_through FROM pt_campaign WHERE id = ${c.id}::uuid FOR UPDATE
    ), claim AS (
      UPDATE pt_campaign k SET stats_through = ${through}::date
        FROM prev
       WHERE k.id = ${c.id}::uuid AND (prev.stats_through IS NULL OR prev.stats_through < ${through}::date)
      RETURNING prev.stats_through AS prev
    ), sums AS (
      SELECT (s.started_at AT TIME ZONE ${c.timezone})::date AS day, count(*) AS prayers, sum(s.seconds) AS seconds
        FROM pt_prayer_session s, claim
       WHERE s.campaign_id = ${c.id}::uuid
         AND (claim.prev IS NULL OR s.started_at >= ((claim.prev + 1)::timestamp AT TIME ZONE ${c.timezone}))
         AND s.started_at < ((${through}::date + 1)::timestamp AT TIME ZONE ${c.timezone})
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

// Days after stats_through, summed live from sessions. Sums finished days first.
export async function unsummedPrayerDays(tx: Tx, c: PrayerCampaign, now: Date = new Date()): Promise<PrayerDay[]> {
  await sumFinishedDays(tx, c, now)
  const res = await sql<{ day: string, prayers: string, seconds: string | null }>`
    SELECT (s.started_at AT TIME ZONE k.timezone)::date::text AS day, count(*) AS prayers, sum(s.seconds) AS seconds
      FROM pt_prayer_session s
      JOIN pt_campaign k ON k.id = s.campaign_id
     WHERE s.campaign_id = ${c.id}::uuid
       AND (k.stats_through IS NULL OR s.started_at >= ((k.stats_through + 1)::timestamp AT TIME ZONE k.timezone))
     GROUP BY 1
     ORDER BY 1
  `.execute(tx)
  return res.rows.map(r => ({ day: r.day, prayers: Number(r.prayers), seconds: Number(r.seconds ?? 0) }))
}

// The days not yet summed, added together.
export async function unsummedPrayerTotals(tx: Tx, c: PrayerCampaign, now: Date = new Date()): Promise<{ prayers: number, prayer_seconds: number }> {
  const days = await unsummedPrayerDays(tx, c, now)
  return {
    prayers: days.reduce((n, d) => n + d.prayers, 0),
    prayer_seconds: days.reduce((n, d) => n + d.seconds, 0)
  }
}
