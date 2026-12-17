// Deletes web signups still unverified once their confirmation link has
// expired; app subscriptions quiet for 30 days (100 when they pray with a
// monthly campaign) become inactive, unless check-ins ask them first
// (`checkins.ts`), which then decide.
import { sql } from 'kysely'
import { forEachOrg } from '@prayertools/shared/db/scope'
import { VERIFY_TOKEN_DAYS, deleteSubscriptionData, refreshReminders } from '@prayertools/shared/subscriptions'
import type { WorkerContext } from '../context'
import type { Logger } from '../log'
import { DAY, groupBy } from '../util'
import { APP_MONTHLY_CHECKIN_DAYS, appReachable, checkinsCover } from './checkins'

export const APP_INACTIVE_DAYS = 30
export const APP_INACTIVE_MONTHLY_DAYS = APP_MONTHLY_CHECKIN_DAYS

// The subscription's last activity is older than its window. `s` names the
// pt_subscription row.
function quietSince(cutoff: Date, monthlyCutoff: Date) {
  return sql<boolean>`coalesce(s.last_activity_at, s.created_at) < CASE WHEN EXISTS (
    SELECT 1 FROM pt_commitment c JOIN pt_campaign k ON k.id = c.campaign_id
    WHERE c.subscription_id = s.id AND c.left_at IS NULL AND k.cadence = 'monthly'
  ) THEN ${monthlyCutoff}::timestamptz ELSE ${cutoff}::timestamptz END`
}

// An unverified email signup whose latest confirmation link has expired; one
// that holds no link counts from the day it was created.
function confirmationExpired(now: Date) {
  return sql<boolean>`verified_at IS NULL AND delivery = 'email'
    AND coalesce(verify_expires_at, created_at + make_interval(days => ${VERIFY_TOKEN_DAYS}::int)) < ${now}::timestamptz`
}

export async function deleteUnverified(ctx: WorkerContext, log: Logger): Promise<Record<string, number>> {
  const now = ctx.now()
  const due = await sql<{ id: string, org_id: string }>`
    SELECT id::text AS id, org_id::text AS org_id FROM pt_subscription
    WHERE ${confirmationExpired(now)}
    ORDER BY created_at
    LIMIT 5000
  `.execute(ctx.admin)
  let deleted = 0
  await forEachOrg(ctx.app, groupBy(due.rows, r => r.org_id).keys(), async (tx, orgId) => {
    for (const { id } of due.rows.filter(r => r.org_id === orgId)) {
      const sub = await tx.selectFrom('pt_subscription').select('id').where('id', '=', id).where(confirmationExpired(now)).executeTakeFirst()
      if (!sub) continue
      await deleteSubscriptionData(tx, id)
      deleted++
    }
  }, (orgId, err) => log.error('unverified_cleanup.failed', { site: orgId, err }))
  return { deleted }
}

export async function appInactivity(ctx: WorkerContext, log: Logger): Promise<Record<string, number>> {
  const now = ctx.now()
  const cutoff = new Date(now.getTime() - APP_INACTIVE_DAYS * DAY)
  const monthlyCutoff = new Date(now.getTime() - APP_INACTIVE_MONTHLY_DAYS * DAY)
  const due = await sql<{ id: string, org_id: string }>`
    SELECT s.id::text AS id, s.org_id::text AS org_id FROM pt_subscription s JOIN pt_site st ON st.org_id = s.org_id
    WHERE s.delivery = 'app' AND s.status = 'active' AND s.anonymized_at IS NULL AND ${quietSince(cutoff, monthlyCutoff)}
      AND NOT (${checkinsCover(now)} AND ${appReachable(!!ctx.push)})
  `.execute(ctx.admin)
  let inactive = 0
  await forEachOrg(ctx.app, groupBy(due.rows, r => r.org_id).keys(), async (tx, orgId) => {
    const ids = due.rows.filter(r => r.org_id === orgId).map(r => r.id)
    const updated = await tx
      .updateTable('pt_subscription as s')
      .set({ status: 'inactive', inactive_at: now, updated_at: now })
      .where('s.id', 'in', ids)
      .where('s.status', '=', 'active')
      .where(quietSince(cutoff, monthlyCutoff))
      .returning('id')
      .execute()
    for (const u of updated) await refreshReminders(tx, u.id)
    inactive += updated.length
  }, (orgId, err) => log.error('app_inactivity.failed', { site: orgId, err }))
  return { inactive }
}
