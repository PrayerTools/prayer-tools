// The device person's finished prayer sessions across sites, newest first,
// so the app can restore its history after a reinstall or on another phone.
// Sites come from the person's subscriptions (person scope); each site's
// sessions are read in its own org.
import { withOrg, withPerson } from '@prayertools/shared/db/scope'
import { useDb } from '../../../utils/db'
import { limit } from '../../../utils/request'
import { requireDevice } from '../../../utils/app-api'

// About a year of daily prayer for a few campaigns.
const MAX_SESSIONS = 2000

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  limit(event, 'v1-history', 30, 60_000)
  const orgIds = await withPerson(useDb(), device.userId, tx => tx
    .selectFrom('pt_subscription')
    .select('org_id')
    .distinct()
    .where('user_id', '=', device.userId)
    .execute())
  const sessions = []
  for (const { org_id: orgId } of orgIds) {
    const org = await useDb().selectFrom('orgs').select(['slug', 'suspended_at']).where('id', '=', orgId).executeTakeFirst()
    if (!org || org.suspended_at) continue
    const rows = await withOrg(useDb(), orgId, tx => tx
      .selectFrom('pt_prayer_session as s')
      .innerJoin('pt_campaign as c', 'c.id', 's.campaign_id')
      .select(['s.id', 'c.slug as campaign', 's.day', 's.started_at', 's.last_ping_at', 's.seconds'])
      .where('s.user_id', '=', device.userId)
      .where('s.completed', '=', true)
      .orderBy('s.started_at', 'desc')
      .limit(MAX_SESSIONS)
      .execute())
    for (const r of rows) {
      sessions.push({
        id: r.id,
        site: org.slug,
        campaign: r.campaign,
        day: r.day,
        started_at: new Date(r.started_at).toISOString(),
        ended_at: new Date(r.last_ping_at).toISOString(),
        seconds: r.seconds
      })
    }
  }
  sessions.sort((a, b) => b.started_at.localeCompare(a.started_at))
  return { sessions: sessions.slice(0, MAX_SESSIONS) }
})
