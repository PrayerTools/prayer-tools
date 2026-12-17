// Operator support access to a site, by its org id.
import { requireOperatorAdmin } from '#tenant/server'

export default defineEventHandler(async (event) => {
  const { userId } = await requireOperatorAdmin(event)
  const orgId = getRouterParam(event, 'orgId')!
  const org = await ptAdminDb().selectFrom('orgs').select(['id', 'slug']).where('id', '=', orgId).executeTakeFirst()
  if (!org) ptNotFound('Site not found.')
  await ptOpenForSupport(userId, org.id)
  return { slug: org.slug }
})
