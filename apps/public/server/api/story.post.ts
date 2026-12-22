// The website's story form.
import { limit, readJson, requireTurnstile } from '../utils/request'
import { siteContext } from '../utils/site-context'
import { submitStory } from '../utils/story-form'

export default defineEventHandler(async (event) => {
  const ctx = siteContext(event)
  limit(event, 'story', 5, 60_000)
  limit(event, 'story-hour', 20, 3_600_000)
  const body = await readJson(event, 64 * 1024)
  await requireTurnstile(event, body.turnstile)
  return await submitStory(event, { orgId: ctx.orgId, slug: ctx.slug, host: ctx.host }, body)
})
