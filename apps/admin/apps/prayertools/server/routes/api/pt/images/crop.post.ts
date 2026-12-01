// Crops an image from the site's image storage for one use (`logo`, `share` or `hero`)
// and returns the new file's URL. The source image is left as it is.
import { rateLimit } from '@prayertools/shared/rate-limit'

export default definePtHandler('pt.site.write', async (event, _tx, ctx) => {
  if (!rateLimit(`crop:${ctx.userId}`, 60, 3600_000).ok) throw createError({ statusCode: 429, statusMessage: 'Too many crops. Try again later.' })
  const b = await ptBody(event)
  const use = b.use === 'logo' || b.use === 'share' || b.use === 'hero' ? b.use : ptBadRequest('Unknown image use.')
  const crop = ptImageCrop(b.crop) ?? ptBadRequest('Choose the part of the image to keep.')
  if (typeof b.source_url !== 'string') ptBadRequest('Choose an image.')
  return { url: await ptCropImage(b.source_url as string, crop, use) }
})
