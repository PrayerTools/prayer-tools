import { requireAuth } from '#core/server/utils/auth'
import { slugify } from '@prayertools/shared/config'

export default defineEventHandler(async (event) => {
  requireAuth(event)
  const q = getQuery(event)
  const slug = typeof q.slug === 'string' ? q.slug.trim().toLowerCase() : slugify(String(q.name ?? ''))
  return await ptSlugCheck(slug)
})
