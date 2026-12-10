// Receives an image PUT to a signed upload link from the begin_image_upload
// MCP tool: adds it to the link's site's image library, if its uploader may
// still add images there, or only stores it when the link names no site.
import { db } from '#core/server/utils/database'
import { getMemberPermissions } from '#tenant/server'
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { makeText } from '@prayertools/shared/translatable'
import { rateLimit } from '@prayertools/shared/rate-limit'
import { PT_IMAGE_UPLOAD_TYPES, ptReadImageUploadToken } from '../../../../../utils/pt-image-upload'

const MAX_BYTES = 12 * 1024 * 1024

export default defineEventHandler(async (event) => {
  const claim = ptReadImageUploadToken(getRouterParam(event, 'token') ?? '')
  if (!claim) throw createError({ statusCode: 403, statusMessage: 'This upload link is invalid or has expired. Ask for a new one.' })
  const type = (getHeader(event, 'content-type') ?? '').split(';')[0]!.trim().toLowerCase()
  if (!PT_IMAGE_UPLOAD_TYPES.test(type)) ptBadRequest('Send a JPEG, PNG, WebP, GIF or AVIF image with its Content-Type.')
  if (Number(getHeader(event, 'content-length') ?? 0) > MAX_BYTES) ptBadRequest('Images can be up to 12 MB.')
  if (!rateLimit(`upload:${claim.u}`, 60, 3600_000).ok) throw createError({ statusCode: 429, statusMessage: 'Too many uploads. Try again later.' })
  const site = ptAppDb(db)
  const needUpload = async (tx: Tx) => ptNeedImageUpload(await getMemberPermissions(tx as never, claim.u))
  if (claim.o) await withOrg(site, claim.o, needUpload)
  const data = await readRawBody(event, false)
  if (!data?.length) ptBadRequest('The request had no image in its body.')
  if (data.length > MAX_BYTES) ptBadRequest('Images can be up to 12 MB.')
  const img = await ptProcessImage(Buffer.from(data))
  if (!claim.o) return { url: img.url, width: img.width, height: img.height }
  const row = await withOrg(site, claim.o, async (tx) => {
    await needUpload(tx)
    return await ptAddSiteImage(tx, claim.u, img, { alt: makeText(claim.lang, claim.alt), credit: claim.credit })
  })
  return { id: row.id, url: row.url, width: row.width, height: row.height }
})
