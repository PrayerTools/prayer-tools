// The website's contact form.
import { limit, readJson, requireTurnstile } from '../utils/request'
import { siteContext } from '../utils/site-context'
import { submitContact } from '../utils/contact-form'

export default defineEventHandler(async (event) => {
  const ctx = siteContext(event)
  limit(event, 'contact', 5, 60_000)
  limit(event, 'contact-hour', 30, 3_600_000)
  const body = await readJson(event)
  await requireTurnstile(event, body.turnstile)
  return await submitContact(event, { orgId: ctx.orgId, slug: ctx.slug, host: ctx.host }, body)
})
