// Reports with who sent them, when the app said. `reports_by_sender`: how many
// the same account or phone has sent.
import { sql } from 'kysely'
import { requireOperatorAdmin } from '#tenant/server'

export default defineEventHandler(async (event) => {
  await requireOperatorAdmin(event)
  const reports = await ptAdminDb().selectFrom('pt_site_report as r').innerJoin('orgs as o', 'o.id', 'r.org_id')
    .select(['r.id', 'r.org_id', 'r.reason', 'r.details', 'r.source', 'r.created_at', 'r.handled_at', 'r.reporter_email', 'o.name as site_name', 'o.slug as site_slug'])
    .select(sql<number>`CASE WHEN r.user_id IS NULL THEN 0 ELSE (SELECT count(*)::int FROM pt_site_report s WHERE s.user_id = r.user_id) END`.as('reports_by_sender'))
    .orderBy('r.handled_at', 'desc').orderBy('r.created_at', 'desc').limit(300).execute()
  return { reports }
})
