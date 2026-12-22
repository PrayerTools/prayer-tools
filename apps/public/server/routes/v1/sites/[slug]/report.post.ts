// Report a site to Prayer.Tools operators, who can unlist it. A signed-in
// account's address goes with the report; otherwise the one typed. The app
// requires an address. An app too old to ask for one can still report, since
// losing a report of harmful content is worse than not being able to reply.
import { normalizeEmail } from '@prayertools/shared/crm'
import { accountById } from '@prayertools/shared/accounts'
import { useDb } from '../../../../utils/db'
import { limit, limitBy, readJson, str } from '../../../../utils/request'
import { apiSite, optionalDevice } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-report', 5, 3_600_000)
  const device = await optionalDevice(event)
  if (device) limitBy(event, 'v1-report-device', device.userId, 5, 3_600_000)
  const site = await apiSite(getRouterParam(event, 'slug'))
  const body = await readJson(event, 8192)
  const reason = str(body.reason, 60)
  if (!reason) throw createError({ statusCode: 400, statusMessage: 'reason' })
  const account = device ? await accountById(useDb(), device.userId) : null
  let email = account?.email ?? null
  if (!email && str(body.email, 254)) {
    const typed = normalizeEmail(str(body.email, 254))
    if (!typed.valid) throw createError({ statusCode: 400, statusMessage: 'email' })
    email = typed.normalized
  }
  await useDb().insertInto('pt_site_report').values({
    org_id: site.orgId,
    reason,
    details: str(body.details, 4000) || null,
    source: 'app',
    user_id: device?.userId ?? null,
    reporter_email: email
  }).execute()
  setResponseStatus(event, 201)
  return { ok: true }
})
