// A phone's time zone after travel or a move (`PATCH /v1/devices/me`): the
// account's app subscriptions take it, so each site shows where the person
// is now. Prayer times keep the zone they were set in, and web and email
// subscriptions keep theirs: the app doesn't own them.
//
// One site per transaction: the subscriptions are found in person scope and
// each is updated inside its own site's org.
import type { Db } from './db/scope'
import { withOrg, withPerson } from './db/scope'

// Sets `timezone` on every app subscription of `userId` that has another
// zone. Returns how many it changed.
export async function moveAppSubscriptionsToZone(db: Db, userId: string, timezone: string): Promise<number> {
  const subs = await withPerson(db, userId, tx => tx
    .selectFrom('pt_subscription')
    .select(['id', 'org_id'])
    .where('user_id', '=', userId)
    .where('delivery', '=', 'app')
    .where('timezone', '!=', timezone)
    .execute())
  for (const s of subs) {
    await withOrg(db, s.org_id, tx => tx
      .updateTable('pt_subscription')
      .set({ timezone, updated_at: new Date() })
      .where('id', '=', s.id)
      .execute())
  }
  return subs.length
}
