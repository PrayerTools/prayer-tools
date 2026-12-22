// One subscription per person per site (`pt_subscription_user_uniq`): when a
// second one would become an account's on a site (a phone signing in, a web
// sign-up confirming an address), it joins the one the account has instead.
// Runs inside the site's org.
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import { endCommitments, refreshReminders, ruleKey } from './subscriptions'
import { toIsoDate } from './dates'

// A personal-start campaign where two prayer times became one: the time
// kept, as HH:MM in its own timezone.
export interface CombinedTime {
  campaign_id: string
  time: string
}

// The account's other subscription on the site of subscription `subId`.
// Matched on the site explicitly: callers on a connection that bypasses RLS
// would otherwise see the account's subscriptions on every site.
export async function accountSubscriptionId(tx: Tx, userId: string, subId: string): Promise<string | null> {
  const row = await tx
    .selectFrom('pt_subscription')
    .select('id')
    .where('user_id', '=', userId)
    .where('id', '!=', subId)
    .where('org_id', '=', eb => eb.selectFrom('pt_subscription as t').select('t.org_id').where('t.id', '=', subId))
    .executeTakeFirst()
  return row?.id ?? null
}

// Moves everything of subscription `dropId` into `keepId` and deletes it:
// prayer times, prayers and totals, check-ins, sent emails, series. A prayer
// time both hold becomes one (mergeSameCommitments); in a personal-start
// campaign, where a person has one prayer time, the other ends
// (endOtherPersonalTimes); elsewhere different ones are all kept. The kept
// one stays active if either was (with email off if it was unsubscribed),
// takes the dropped one's contact when it has none, and counts as synced to
// the app if either was. Email reminders then follow the kept one's settings
// for every prayer time, so one from the phone gets reminder emails when the
// web subscription has them on. Its own email setting, verification, links
// and referral code stay; people the dropped one referred count as the kept
// one's. Returns the personal-start campaigns where a time ended, with the
// time kept, for the person to be told.
export async function mergeSubscriptionInto(tx: Tx, keepId: string, dropId: string): Promise<CombinedTime[]> {
  if (keepId === dropId) return []
  const keep = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', keepId).executeTakeFirst()
  const drop = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', dropId).executeTakeFirst()
  if (!keep || !drop) return []
  const now = new Date()
  await mergeSameCommitments(tx, keepId, dropId, now)
  const combined = await endOtherPersonalTimes(tx, keepId, dropId, now)
  await tx.updateTable('pt_commitment').set({ subscription_id: keepId, updated_at: now }).where('subscription_id', '=', dropId).execute()
  await sql`
    INSERT INTO pt_person_total (campaign_id, subscription_id, prayers, seconds, last_prayed_at)
    SELECT campaign_id, ${keepId}::uuid, prayers, seconds, last_prayed_at
      FROM pt_person_total WHERE subscription_id = ${dropId}
    ON CONFLICT (campaign_id, subscription_id) DO UPDATE
      SET prayers = pt_person_total.prayers + EXCLUDED.prayers,
          seconds = pt_person_total.seconds + EXCLUDED.seconds,
          last_prayed_at = GREATEST(pt_person_total.last_prayed_at, EXCLUDED.last_prayed_at)
  `.execute(tx)
  await tx.updateTable('pt_prayer_session').set({ subscription_id: keepId }).where('subscription_id', '=', dropId).execute()
  await tx.updateTable('pt_checkin').set({ subscription_id: keepId }).where('subscription_id', '=', dropId).execute()
  await tx.updateTable('pt_email_log').set({ subscription_id: keepId }).where('subscription_id', '=', dropId).execute()
  await tx.updateTable('pt_signup_request').set({ subscription_id: keepId }).where('subscription_id', '=', dropId).execute()
  await tx.updateTable('pt_legacy_key').set({ subscription_id: keepId }).where('subscription_id', '=', dropId).execute()
  await tx.updateTable('pt_series_enrollment').set({ subscription_id: keepId }).where('subscription_id', '=', dropId).execute()
  await tx.updateTable('pt_subscription').set({ referred_by: keep.referral_code }).where('org_id', '=', drop.org_id).where('referred_by', '=', drop.referral_code).execute()
  const contactId = keep.contact_id ? null : drop.contact_id
  await tx.deleteFrom('pt_subscription').where('id', '=', dropId).execute()
  const synced = [keep.app_synced_at, drop.app_synced_at].filter(d => d !== null).map(d => new Date(d!).getTime())
  const activity = [keep.last_activity_at, drop.last_activity_at].filter(d => d !== null).map(d => new Date(d!).getTime())
  await tx.updateTable('pt_subscription').set({
    ...(contactId ? { contact_id: contactId } : {}),
    app_synced_at: synced.length ? new Date(Math.min(...synced)) : null,
    last_activity_at: activity.length ? new Date(Math.max(...activity)) : null,
    ...(drop.status === 'active' && keep.status !== 'active'
      ? { status: 'active', unsubscribed_at: null, unsubscribed_by: null, restart_token_hash: null, inactive_at: null, completed_at: null }
      : {}),
    // Stopped by email but still praying in the app: active for the phone,
    // with email off so no email starts again unasked.
    ...(drop.status === 'active' && keep.status === 'unsubscribed' ? { email: false } : {}),
    updated_at: now
  }).where('id', '=', keepId).execute()
  await refreshReminders(tx, keepId)
  return combined
}

// A current prayer time of `dropId` that `keepId` also has in the same
// campaign (same rule, time and timezone) folds into the kept one, which
// takes the further progress, the earlier start, the later end, and stays
// paused only if both were. Its sent reminders move too, so today's isn't
// sent twice.
async function mergeSameCommitments(tx: Tx, keepId: string, dropId: string, now: Date): Promise<void> {
  const current = (subId: string) => tx.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', subId).where('left_at', 'is', null).execute()
  const kept = new Map<string, Awaited<ReturnType<typeof current>>[number]>()
  for (const c of await current(keepId)) kept.set(`${c.campaign_id} ${ruleKey(c)}`, c)
  for (const d of await current(dropId)) {
    const k = kept.get(`${d.campaign_id} ${ruleKey(d)}`)
    if (!k) continue
    const ahead = d.entries_done > k.entries_done ? d : k
    const [dStart, kStart] = [toIsoDate(d.starts_on)!, toIsoDate(k.starts_on)!]
    const [dEnd, kEnd] = [d.ends_on && toIsoDate(d.ends_on), k.ends_on && toIsoDate(k.ends_on)]
    await sql`
      INSERT INTO pt_reminder_sent (commitment_id, local_date, slot_key, sent_at)
      SELECT ${k.id}::uuid, local_date, slot_key, sent_at FROM pt_reminder_sent WHERE commitment_id = ${d.id}
      ON CONFLICT DO NOTHING
    `.execute(tx)
    await tx.deleteFrom('pt_commitment').where('id', '=', d.id).execute()
    await tx.updateTable('pt_commitment').set({
      entries_done: ahead.entries_done,
      advanced_on: ahead.advanced_on,
      finished_at: ahead.finished_at,
      starts_on: dStart < kStart ? dStart : kStart,
      ends_on: !dEnd || !kEnd ? null : (dEnd > kEnd ? dEnd : kEnd),
      paused: k.paused && d.paused,
      updated_at: now
    }).where('id', '=', k.id).execute()
  }
}

// In a personal-start campaign both subscriptions hold a different current
// prayer time in, one is kept and the other ends as leaving ends one, so past
// days keep its slot and nothing is counted twice. The kept one is the
// further along; on a tie the one prayed at most recently (each
// subscription's latest prayer in the campaign); then the dropped one,
// which is the phone's when an app signs in.
async function endOtherPersonalTimes(tx: Tx, keepId: string, dropId: string, now: Date): Promise<CombinedTime[]> {
  const current = (subId: string) => tx
    .selectFrom('pt_commitment as c')
    .innerJoin('pt_campaign as k', 'k.id', 'c.campaign_id')
    .selectAll('c')
    .where('c.subscription_id', '=', subId)
    .where('c.left_at', 'is', null)
    .where('k.start_mode', '=', 'join')
    .execute()
  const kept = new Map((await current(keepId)).map(c => [c.campaign_id, c]))
  const out: CombinedTime[] = []
  for (const d of await current(dropId)) {
    const k = kept.get(d.campaign_id)
    if (!k) continue
    let winner = d.entries_done === k.entries_done ? null : (d.entries_done > k.entries_done ? d : k)
    if (!winner) {
      const [dLast, kLast] = await Promise.all([lastPrayed(tx, dropId, d.campaign_id), lastPrayed(tx, keepId, k.campaign_id)])
      winner = kLast > dLast ? k : d
    }
    const loser = winner === d ? k : d
    await endCommitments(tx, [loser], now)
    out.push({ campaign_id: d.campaign_id, time: String(winner.time).slice(0, 5) })
  }
  return out
}

// When the subscription last prayed in the campaign, as ms; 0 when never.
async function lastPrayed(tx: Tx, subId: string, campaignId: string): Promise<number> {
  const row = await tx.selectFrom('pt_prayer_session').select(eb => eb.fn.max('started_at').as('last')).where('subscription_id', '=', subId).where('campaign_id', '=', campaignId).executeTakeFirst()
  return row?.last ? new Date(row.last as Date).getTime() : 0
}
