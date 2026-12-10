// Signed upload links for images: an MCP client PUTs an image's bytes to one
// and it lands in a site's image library (`o`, the site's org) or is only
// stored, without passing the bytes through the model.
import { platformConfig } from '@prayertools/shared/config'
import { randomToken, signJson, verifySignedJson } from '@prayertools/shared/tokens'

export const PT_IMAGE_UPLOAD_TTL_MS = 3600_000
export const PT_IMAGE_UPLOAD_TYPES = /^image\/(jpeg|png|webp|gif|avif|heic|heif)$/

export interface PtImageUploadClaim {
  u: string
  o: string | null
  alt: string
  lang: string
  credit: string | null
  exp: number
  n: string
}

export function ptImageUploadUrl(userId: string, orgId: string | null, meta: { alt: string, lang: string, credit: string | null }): { url: string, expiresAt: Date } {
  const exp = Date.now() + PT_IMAGE_UPLOAD_TTL_MS
  const claim: PtImageUploadClaim = { u: userId, o: orgId, alt: meta.alt, lang: meta.lang, credit: meta.credit, exp, n: randomToken(8) }
  const token = signJson({ purpose: 'pt-image-upload', ...claim }, platformConfig().secret)
  return { url: `${platformConfig().adminUrl}/api/pt/assets/upload/${token}`, expiresAt: new Date(exp) }
}

// The claim of a valid, unexpired upload link; null otherwise.
export function ptReadImageUploadToken(token: string): PtImageUploadClaim | null {
  const claim = verifySignedJson<PtImageUploadClaim & { purpose?: string }>(token, platformConfig().secret)
  if (!claim || claim.purpose !== 'pt-image-upload' || typeof claim.u !== 'string' || !(claim.exp > Date.now())) return null
  return claim
}
