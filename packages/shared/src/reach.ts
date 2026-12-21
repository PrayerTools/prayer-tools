// How a subscription reaches its person, each way on its own: by email when
// email is on and the address confirmed, by push when the app has synced it
// and one of the account's phones takes notifications.
import { sql, type RawBuilder } from 'kysely'
import type { Tx } from './db/scope'
import type { SubscriptionRow } from './subscriptions'

// SQL: subscription `s` hears by email.
export function reachedByEmail(s: RawBuilder<unknown>): RawBuilder<boolean> {
  return sql<boolean>`(${s}.email AND ${s}.verified_at IS NOT NULL)`
}

// SQL: subscription `s` hears by push.
export function reachedByPush(s: RawBuilder<unknown>): RawBuilder<boolean> {
  return sql<boolean>`(${s}.app_synced_at IS NOT NULL AND EXISTS (
    SELECT 1 FROM pt_user_device d WHERE d.user_id = ${s}.user_id AND d.push_id IS NOT NULL AND d.notifications
  ))`
}

export function emailsOn(sub: Pick<SubscriptionRow, 'email' | 'verified_at'>): boolean {
  return sub.email && !!sub.verified_at
}

// The push ids of the phones subscription `sub` reaches.
export async function pushIdsOf(tx: Tx, sub: Pick<SubscriptionRow, 'user_id' | 'app_synced_at'>): Promise<string[]> {
  if (!sub.user_id || !sub.app_synced_at) return []
  const rows = await tx
    .selectFrom('pt_user_device')
    .select('push_id')
    .where('user_id', '=', sub.user_id)
    .where('push_id', 'is not', null)
    .where('notifications', '=', true)
    .execute()
  return rows.map(r => r.push_id!)
}
