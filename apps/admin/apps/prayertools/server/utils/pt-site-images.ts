// The site's image library: images any team member can pick, added by
// uploading (from the admin or an AI client) and kept until archived.
import type { H3Event } from 'h3'
import { jsonb } from '@prayertools/shared/db/json'
import { parseText } from '@prayertools/shared/translatable'
import { rateLimit } from '@prayertools/shared/rate-limit'
import type { Tx } from '@prayertools/shared/db/scope'
import type { TranslatableText } from '@prayertools/shared/db/schema'
import { PT_IMAGE_UPLOAD_PERMISSIONS } from '../../app/utils/pt-permissions'

export const PT_MAX_IMAGE_BYTES = 12 * 1024 * 1024
const UPLOAD_TYPES = /^image\/(jpeg|png|webp|gif|avif|heic|heif)$/

// Whether someone holding `perms` in a site may add images to its library.
export function ptCanUploadImages(perms: ReadonlySet<string>): boolean {
  return PT_IMAGE_UPLOAD_PERMISSIONS.some(p => perms.has(p))
}

export function ptNeedImageUpload(perms: ReadonlySet<string>): void {
  if (!ptCanUploadImages(perms)) throw createError({ statusCode: 403, statusMessage: 'You can\'t add images to this site.' })
}

// An image upload from the admin's forms: multipart `file`, optional `alt`
// (TranslatableText JSON) and `credit`. Checks the uploader's rate and the
// file, and returns them unprocessed.
export async function ptReadImageForm(event: H3Event, userId: string): Promise<{ data: Buffer, alt: TranslatableText | null, credit: string | null }> {
  if (!rateLimit(`upload:${userId}`, 60, 3600_000).ok) throw createError({ statusCode: 429, statusMessage: 'Too many uploads. Try again later.' })
  const parts = await readMultipartFormData(event)
  const file = parts?.find(p => p.name === 'file' && p.data?.length)
  if (!file) ptBadRequest('Choose an image.')
  if (file.data.length > PT_MAX_IMAGE_BYTES) ptBadRequest('Images can be up to 12 MB.')
  if (!UPLOAD_TYPES.test(file.type ?? '')) ptBadRequest('Upload a JPEG, PNG, WebP, GIF or AVIF image.')
  const altRaw = parts?.find(p => p.name === 'alt')?.data.toString('utf8')
  let parsed: TranslatableText | null = null
  try {
    parsed = altRaw ? parseText(JSON.parse(altRaw)) : null
  } catch {
    ptBadRequest('The image\'s description couldn\'t be read.')
  }
  const alt = parsed && Object.values(parsed.values).some(v => v.trim()) ? parsed : null
  const credit = parts?.find(p => p.name === 'credit')?.data.toString('utf8').trim().slice(0, 200) || null
  return { data: file.data, alt, credit }
}

// Adds a processed upload to the current site's library and returns it.
export async function ptAddSiteImage(tx: Tx, userId: string, img: Awaited<ReturnType<typeof ptProcessImage>>, meta: { alt: TranslatableText | null, credit: string | null }) {
  return await tx.insertInto('pt_site_image').values({
    url: img.url,
    url_small: img.urlSmall,
    storage_key: img.key,
    width: img.width,
    height: img.height,
    alt: meta.alt ? jsonb(meta.alt) : null,
    credit: meta.credit,
    added_by: userId
  } as never).returningAll().executeTakeFirstOrThrow()
}
