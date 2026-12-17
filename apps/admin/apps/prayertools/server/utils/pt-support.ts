import { logEvent } from '#core/server/utils/activity-logger'

// Operator support access: adds the operator to the site's team as an owner
// so the site's screens open for them, and logs it.
export async function ptOpenForSupport(userId: string, orgId: string): Promise<void> {
  const now = new Date()
  await ptAdminDb().insertInto('memberships').values({ user_id: userId, org_id: orgId, roles: ['admin'] as never, created_at: now, updated_at: now })
    .onConflict(oc => oc.columns(['user_id', 'org_id']).doNothing()).execute()
  logEvent({ eventType: 'pt_operator_support_access', userId, metadata: { orgId } }).catch(() => {})
}
