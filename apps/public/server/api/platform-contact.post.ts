// The platform host's contact form → a thread in the staff org's inbox.
import { withOrg } from '@prayertools/shared/db/scope'
import { normalizeEmail } from '@prayertools/shared/crm'
import { openStaffContactThread } from '@prayertools/shared/staff-contact'
import { isStaffContactTopic } from '@prayertools/shared/staff-contact-topics'
import { useDb, ensureSystemUserOnce } from '../utils/db'
import { bad, limit, readJson, requireTurnstile, str } from '../utils/request'
import { staffOrgId } from '../utils/staff'

export default defineEventHandler(async (event) => {
  if (event.context.hostKind !== 'platform') throw createError({ statusCode: 404, statusMessage: 'Not found' })
  limit(event, 'contact', 5, 60_000)
  limit(event, 'contact-hour', 30, 3_600_000)
  const body = await readJson(event)
  await requireTurnstile(event, body.turnstile)
  const { normalized: email, valid } = normalizeEmail(str(body.email, 254))
  if (!valid) bad('email')
  const message = str(body.message, 10_000)
  if (!message) bad('message')
  const topic = isStaffContactTopic(body.topic) ? body.topic : 'question'
  await ensureSystemUserOnce()
  const orgId = await staffOrgId()
  await withOrg(useDb(), orgId, tx => openStaffContactThread(tx, orgId, { email, name: str(body.name, 200) || null, topic, message }))
  return { ok: true }
})
