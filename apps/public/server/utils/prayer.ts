// Prayer helpers for the pray page and the app: visitor keys, amen, the
// subscriber a request belongs to, and campaign and person totals. Pings
// themselves are recorded by recordPing in @prayertools/shared/pings.
import { createHmac } from 'node:crypto'
import { sql } from 'kysely'
import type { Tx } from '@prayertools/shared/db/scope'
import { bumpStat } from '@prayertools/shared/stats'
import { todayIn } from '@prayertools/shared/dates'
import { recordActivity } from '@prayertools/shared/subscriptions'
import { parsePersonalToken } from '@prayertools/shared/links'
import { platformConfig } from '@prayertools/shared/config'
import type { H3Event } from 'h3'
import { managedSubscription } from './manage'

export { MAX_SESSION_SECONDS } from '@prayertools/shared/pings'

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
