// Operator support access to a site, by its address: used when an operator
// opens a site whose team they aren't on.
import { requireOperatorAdmin } from '#tenant/server'

export default defineEventHandler(async (event) => {
  const { userId } = await requireOperatorAdmin(event)
  const slug = getRouterParam(event, 'slug')!
  const org = await ptAdminDb().selectFrom('orgs as o').innerJoin('pt_site as s', 's.org_id', 'o.id')
    .select(['o.id', 'o.slug']).where('o.slug', '=', slug).executeTakeFirst()
  if (!org) ptNotFound('Site not found.')
  await ptOpenForSupport(userId, org.id)
  return { slug: org.slug }
})
