import { sql, type Kysely } from 'kysely'
import type { MarketingDatabase } from '#marketing/server'
import { requireOperatorAdmin } from '#tenant/server'
import type { PtTables } from '@prayertools/shared/db/schema'

// Recent marketing email from campaign sites, newest first, with each site's
// operator pause.
export default defineEventHandler(async (event) => {
  await requireOperatorAdmin(event)
  const adminDb = ptAdminDb() as unknown as Kysely<MarketingDatabase & Pick<PtTables, 'pt_site'>>
  const rows = await adminDb.selectFrom('marketing_email as e')
    .innerJoin('orgs as o', 'o.id', 'e.org_id')
    .innerJoin('pt_site as s', 's.org_id', 'e.org_id')
    .select([
      'e.id', 'e.org_id', 'e.status', 'e.paused_reason', 'e.failed_reason', 'e.scheduled_at', 'e.started_at', 'e.finished_at',
      'e.recipients', 'e.sent', 'e.unsubscribes', 'e.parent_id', 'o.name as site_name', 'o.slug as site_slug', 's.email_paused_at', 's.email_builder_at',
      sql<string>`coalesce(e.versions -> e.source_language ->> 'subject', '')`.as('subject')
    ])
    .where('e.status', '<>', 'draft')
    .orderBy(sql`coalesce(e.started_at, e.scheduled_at, e.updated_at)`, 'desc')
    .limit(300)
    .execute()
  return { emails: rows }
})
