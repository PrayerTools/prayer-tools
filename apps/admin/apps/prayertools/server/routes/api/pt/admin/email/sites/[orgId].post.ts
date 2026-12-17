import { requireOperatorAdmin } from '#tenant/server'

// Pauses or resumes a site's marketing email. While paused its scheduled
// emails wait and its queued deliveries are held.
export default defineEventHandler(async (event) => {
  const { userId } = await requireOperatorAdmin(event)
  const orgId = getRouterParam(event, 'orgId')
  if (!orgId || !/^[0-9a-f-]{36}$/i.test(orgId)) throw createError({ statusCode: 404, statusMessage: 'Site not found.' })
  const body = await readBody<{ paused?: unknown }>(event).catch(() => null)
  const paused = body?.paused === true
  const res = await ptAdminDb().updateTable('pt_site')
    .set(paused ? { email_paused_at: new Date(), email_paused_by: userId } : { email_paused_at: null, email_paused_by: null })
    .where('org_id', '=', orgId)
    .executeTakeFirst()
  if (!Number(res.numUpdatedRows)) throw createError({ statusCode: 404, statusMessage: 'Site not found.' })
  return { paused }
})
