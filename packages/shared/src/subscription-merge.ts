// One subscription per person per site (`pt_subscription_user_uniq`): when a
// second one would become an account's on a site (a phone signing in, a web
// sign-up confirming an address), it joins the one the account has instead.
// Runs inside the site's org.
import { sql } from 'kysely'
import type { Tx } from './db/scope'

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
// prayer times, prayers and totals, check-ins, sent emails, series. The kept
// one stays active if either was (with email off if it was unsubscribed),
// takes the dropped one's contact when it has
// none, and counts as synced to the app if either was. Its own email setting,
// verification, links and referral code stay; people the dropped one
// referred count as the kept one's.
export async function mergeSubscriptionInto(tx: Tx, keepId: string, dropId: string): Promise<void> {
  if (keepId === dropId) return
  const keep = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', keepId).executeTakeFirst()
  const drop = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', dropId).executeTakeFirst()
  if (!keep || !drop) return
  const now = new Date()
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
}
