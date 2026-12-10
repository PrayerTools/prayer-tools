// Receives an image PUT to a signed upload link from the begin_image_upload
// MCP tool and adds it to the link owner's image library.
import { runInUserTransaction } from '#core/server/utils/personal-apps'
import { PT_LIBRARY_APP } from '@prayertools/shared/site'
import { jsonb } from '@prayertools/shared/db/json'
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
  const data = await readRawBody(event, false)
  if (!data?.length) ptBadRequest('The request had no image in its body.')
  if (data.length > MAX_BYTES) ptBadRequest('Images can be up to 12 MB.')
  const img = await ptProcessImage(Buffer.from(data))
  const row = await runInUserTransaction(claim.u, { appId: PT_LIBRARY_APP }, tx => ptTx(tx).insertInto('pt_personal_asset').values({
    owner_user_id: claim.u,
    storage_key: img.key,
    url: img.url,
    url_small: img.urlSmall,
    content_type: 'image/webp',
    width: img.width,
    height: img.height,
    alt: jsonb(makeText(claim.lang, claim.alt)),
    credit: claim.credit
  } as never).returning(['id', 'url', 'width', 'height']).executeTakeFirstOrThrow())
  return { id: row.id, url: row.url, width: row.width, height: row.height }
})
