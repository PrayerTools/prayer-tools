import { requireOperatorAdmin } from '#tenant/server'

// An operator's switches for a site's email: `paused` holds its scheduled and
// sending emails; `builder` gives it the full email builder. Each is stored
// only while on.
export default defineEventHandler(async (event) => {
  const { userId } = await requireOperatorAdmin(event)
  const orgId = getRouterParam(event, 'orgId')
  if (!orgId || !/^[0-9a-f-]{36}$/i.test(orgId)) throw createError({ statusCode: 404, statusMessage: 'Site not found.' })
  const body = await readBody<{ paused?: unknown, builder?: unknown }>(event).catch(() => null)
  const set: Record<string, unknown> = {}
  if (typeof body?.paused === 'boolean') Object.assign(set, body.paused ? { email_paused_at: new Date(), email_paused_by: userId } : { email_paused_at: null, email_paused_by: null })
  if (typeof body?.builder === 'boolean') set.email_builder_at = body.builder ? new Date() : null
  if (!Object.keys(set).length) throw createError({ statusCode: 400, statusMessage: 'Nothing to change.' })
  const res = await ptAdminDb().updateTable('pt_site').set(set).where('org_id', '=', orgId).executeTakeFirst()
  if (!Number(res.numUpdatedRows)) throw createError({ statusCode: 404, statusMessage: 'Site not found.' })
  return { ok: true }
})
