// Prayer sessions, upserted from pings (web and app): the first ping counts a
// prayer, later pings add the time since the previous ping, capped so a gap
// with the page closed or hidden isn't counted. Sessions are partitioned by
// start time, so a session is only continued within 6 hours of its start.
import { createHmac } from 'node:crypto'
import { sql } from 'kysely'
import type { Tx } from '@prayertools/shared/db/scope'
import type { SessionSource } from '@prayertools/shared/db/schema'
import { bumpStat } from '@prayertools/shared/stats'
import { todayIn } from '@prayertools/shared/dates'
import { recordActivity } from '@prayertools/shared/subscriptions'
import { parsePersonalToken } from '@prayertools/shared/links'
import { platformConfig } from '@prayertools/shared/config'
import type { H3Event } from 'h3'
import { managedSubscription } from './manage'

export const MAX_SESSION_SECONDS = 2 * 3600
const MAX_PING_GAP_SECONDS = 60

export interface PingInput {
  id: string
  campaignId: string
  timezone: string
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
}

export async function recordPing(tx: Tx, p: PingInput): Promise<PingResult> {
  const updated = await sql<{ seconds: number, old: number, subscription_id: string | null }>`
    UPDATE pt_prayer_session s
       SET last_ping_at = now(),
           seconds = LEAST(s.seconds + LEAST(GREATEST(extract(epoch from now() - s.last_ping_at), 0), ${MAX_PING_GAP_SECONDS})::int, ${MAX_SESSION_SECONDS})
      FROM (SELECT id, started_at, seconds AS old FROM pt_prayer_session
             WHERE id = ${p.id} AND started_at > now() - interval '6 hours' FOR UPDATE) o
     WHERE s.id = o.id AND s.started_at = o.started_at AND NOT s.completed
    RETURNING s.seconds, o.old, s.subscription_id
  `.execute(tx)
  const row = updated.rows[0]
  let result: PingResult
  if (row) {
    result = { first: false, delta: Math.max(0, row.seconds - row.old), subscriptionId: row.subscription_id }
  } else {
    const exists = await sql<{ n: number }>`SELECT count(*)::int AS n FROM pt_prayer_session WHERE id = ${p.id} AND started_at > now() - interval '6 hours'`.execute(tx)
    if ((exists.rows[0]?.n ?? 0) > 0) return { first: false, delta: 0, subscriptionId: null }
    await tx.insertInto('pt_prayer_session').values({
      id: p.id,
      campaign_id: p.campaignId,
      subscription_id: p.subscriptionId,
      user_id: p.userId,
      visitor: p.visitor ?? null,
      source: p.source,
      day: p.day,
      language: p.language,
      country: p.country
    }).execute()
    result = { first: true, delta: 0, subscriptionId: p.subscriptionId }
  }
  await countPrayer(tx, p.campaignId, p.timezone, result.subscriptionId, result.first ? 1 : 0, result.delta)
  return result
}

// Tells a browser's simultaneous sessions apart from other people's; keyed by
// site and UTC day so the stored value can't follow a browser across days.
export function visitorKey(orgId: string, visitorId: unknown): string | null {
  if (typeof visitorId !== 'string' || !visitorId || visitorId.length > 64) return null
  const day = new Date().toISOString().slice(0, 10)
  return createHmac('sha256', platformConfig().secret).update(`v:${orgId}:${day}:`).update(visitorId).digest('base64url').slice(0, 22)
}

// Campaign stats and the person's own totals.
export async function countPrayer(tx: Tx, campaignId: string, timezone: string, subscriptionId: string | null, prayers: number, seconds: number): Promise<void> {
  const day = todayIn(timezone)
  if (prayers) await bumpStat(tx, campaignId, day, 'prayers', prayers)
  if (seconds) await bumpStat(tx, campaignId, day, 'prayer_seconds', seconds)
  if (!subscriptionId || (!prayers && !seconds)) return
  await sql`
    INSERT INTO pt_person_total (campaign_id, subscription_id, prayers, seconds, last_prayed_at)
    VALUES (${campaignId}, ${subscriptionId}, ${prayers}, ${seconds}, now())
    ON CONFLICT (campaign_id, subscription_id) DO UPDATE
      SET prayers = pt_person_total.prayers + EXCLUDED.prayers,
          seconds = pt_person_total.seconds + EXCLUDED.seconds,
          last_prayed_at = now()
  `.execute(tx)
  if (prayers) await recordActivity(tx, subscriptionId)
}

export async function markAmen(tx: Tx, id: string): Promise<boolean> {
  const res = await sql`UPDATE pt_prayer_session SET completed = true, last_ping_at = now() WHERE id = ${id} AND started_at > now() - interval '6 hours' AND NOT completed`.execute(tx)
  return Number(res.numAffectedRows ?? 0) > 0
}

// How long the person said they would pray in a campaign: the length of their
// latest prayer time there that is still running.
export async function prayerMinutes(tx: Tx, subscriptionId: string, campaignId: string): Promise<number | null> {
  const row = await tx
    .selectFrom('pt_commitment')
    .select('duration_min')
    .where('subscription_id', '=', subscriptionId)
    .where('campaign_id', '=', campaignId)
    .where('paused', '=', false)
    .where('left_at', 'is', null)
    .where('duration_min', 'is not', null)
    .orderBy('created_at', 'desc')
    .executeTakeFirst()
  return row?.duration_min ?? null
}

// The subscriber a pray-page request belongs to: the personal token from a
// reminder link, else the manage cookie set when they confirmed or managed.
export async function prayingSubscription(tx: Tx, event: H3Event, orgId: string, token: unknown, userId: string | null): Promise<string | null> {
  const subscriptionId = typeof token === 'string' ? parsePersonalToken(token, orgId) : null
  if (subscriptionId) {
    const sub = await tx.selectFrom('pt_subscription').select('id').where('id', '=', subscriptionId).where('anonymized_at', 'is', null).executeTakeFirst()
    if (sub) return sub.id
  }
  return (await managedSubscription(tx, event, orgId, userId))?.id ?? null
}
