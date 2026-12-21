// Operators, on a staff org contact: the sites whose team the contact's account
// is on, with their role and the site's campaigns.
import { requireOperatorAdmin } from '#tenant/server'
import { sql } from 'kysely'
import { ptStaffOrgId } from '../../../../../../utils/pt-sites'

export default defineEventHandler(async (event) => {
  await requireOperatorAdmin(event)
  const contact = await ptAdminDb().selectFrom('records_entries').select('user_id')
    .where('id', '=', getRouterParam(event, 'id')!).where('org_id', '=', await ptStaffOrgId()).executeTakeFirst()
  if (!contact?.user_id) return { sites: [] }
  const sites = await ptAdminDb().selectFrom('memberships as m')
    .innerJoin('orgs as o', 'o.id', 'm.org_id')
    .innerJoin('pt_site as s', 's.org_id', 'o.id')
    .select([
      'o.id', 'o.slug', 'o.name', 's.status', 'm.roles',
      sql<string[]>`coalesce((select array_agg(c.name order by c.created_at) from pt_campaign c where c.org_id = o.id), '{}')`.as('campaigns')
    ])
    .where('m.user_id', '=', contact.user_id)
    .orderBy('o.name')
    .execute()
  return { sites }
})
