// Prayer sessions, upserted from pings (web and app): the first ping counts a
// prayer, later pings add the time since the previous ping, capped so a gap
// with the page closed or hidden isn't counted. Sessions are partitioned by
// start time, so a session is only continued within 6 hours of its start.
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import type { SessionSource } from './db/schema'
import { recordActivity } from './subscriptions'

export const MAX_SESSION_SECONDS = 2 * 3600
const MAX_PING_GAP_SECONDS = 60
// How recently a session must have pinged to count as praying now.
const PRAYING_NOW_SECONDS = 90

export interface PingInput {
  id: string
  campaignId: string
  day: number | null
  language: string | null
  source: SessionSource
  subscriptionId: string | null
  userId: string | null
  visitor?: string | null
  country: string | null
}

export interface PingResult {
  first: boolean
  delta: number
  subscriptionId: string | null
  // People praying on the site now, this one included.
  prayingNow: number
}

// One statement, as pings are the busiest request: the campaign check, the
// session update or insert, the day's stats in the campaign's timezone, the
// person's totals and the praying-now count. Null when the campaign isn't
// published on this site.
export async function recordPing(tx: Tx, p: PingInput): Promise<PingResult | null> {
  const self = p.visitor ?? p.userId ?? p.id
  const res = await sql<{ first: boolean, delta: number, subscription_id: string | null, praying_now: number }>`
    WITH c AS (
      SELECT id, timezone FROM pt_campaign WHERE id = ${p.campaignId}::uuid AND published_at IS NOT NULL
    ), o AS (
      SELECT s.id, s.started_at, s.seconds AS old
        FROM pt_prayer_session s, c
       WHERE s.id = ${p.id}::uuid AND s.started_at > now() - interval '6 hours'
         FOR UPDATE OF s
    ), upd AS (
      UPDATE pt_prayer_session s
         SET last_ping_at = now(),
             seconds = LEAST(s.seconds + LEAST(GREATEST(extract(epoch from now() - s.last_ping_at), 0), ${MAX_PING_GAP_SECONDS})::int, ${MAX_SESSION_SECONDS})
        FROM o
       WHERE s.id = o.id AND s.started_at = o.started_at AND NOT s.completed
      RETURNING s.seconds - o.old AS delta, s.subscription_id
    ), ins AS (
      INSERT INTO pt_prayer_session (id, campaign_id, subscription_id, user_id, visitor, source, day, language, country)
      SELECT ${p.id}::uuid, c.id, ${p.subscriptionId}::uuid, ${p.userId}::uuid, ${p.visitor ?? null}::text,
             ${p.source}::text, ${p.day}::int, ${p.language}::text, ${p.country}::text
        FROM c
       WHERE NOT EXISTS (SELECT 1 FROM o)
      RETURNING subscription_id
    ), r AS (
      SELECT EXISTS (SELECT 1 FROM ins) AS first,
             coalesce((SELECT max(delta) FROM upd), 0)::int AS delta,
             coalesce((SELECT subscription_id FROM upd), (SELECT subscription_id FROM ins)) AS subscription_id
    ), stats AS (
      INSERT INTO pt_stat_daily (campaign_id, day, metric, value)
      SELECT c.id, (now() AT TIME ZONE c.timezone)::date, m.metric, m.value
        FROM c, r, LATERAL (VALUES ('prayers', CASE WHEN r.first THEN 1 ELSE 0 END), ('prayer_seconds', r.delta)) AS m(metric, value)
       WHERE m.value > 0
      ON CONFLICT (org_id, (coalesce(campaign_id, '00000000-0000-0000-0000-000000000000'::uuid)), day, metric)
      DO UPDATE SET value = pt_stat_daily.value + EXCLUDED.value
    ), totals AS (
      INSERT INTO pt_person_total (campaign_id, subscription_id, prayers, seconds, last_prayed_at)
      SELECT c.id, r.subscription_id, CASE WHEN r.first THEN 1 ELSE 0 END, r.delta, now()
        FROM c, r
       WHERE r.subscription_id IS NOT NULL AND (r.first OR r.delta > 0)
      ON CONFLICT (campaign_id, subscription_id) DO UPDATE
        SET prayers = pt_person_total.prayers + EXCLUDED.prayers,
            seconds = pt_person_total.seconds + EXCLUDED.seconds,
            last_prayed_at = now()
    )
    SELECT r.first, r.delta, r.subscription_id,
           (SELECT count(DISTINCT k)::int FROM (
              SELECT coalesce(visitor, user_id::text, id::text) AS k
                FROM pt_prayer_session
               WHERE last_ping_at > now() - make_interval(secs => ${PRAYING_NOW_SECONDS})
                 AND started_at > now() - interval '6 hours' AND NOT completed
              UNION ALL SELECT ${self}::text
           ) AS x) AS praying_now
      FROM r, c
  `.execute(tx)
  const row = res.rows[0]
  if (!row) return null
  if (row.first && row.subscription_id) await recordActivity(tx, row.subscription_id)
  return { first: row.first, delta: row.delta, subscriptionId: row.subscription_id, prayingNow: row.praying_now }
}
