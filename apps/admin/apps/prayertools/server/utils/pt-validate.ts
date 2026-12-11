import type { TranslatableText, LandingCustomSection, CampaignBranding, CampaignEmailText, CampaignLanding, CampaignShare, EmailBanner, ImageCrop, SiteBranding, SiteEmailIdentity, TiptapDoc } from '@prayertools/shared/db/schema'
import { EMAIL_BANNERS } from '@prayertools/shared/email/banner'
import { parseText } from '@prayertools/shared/translatable'
import { parseHex } from '@prayertools/shared/colors'
import { isHideableSection, parseAboutHidden, parseStoryIds, storedLandingOrder } from '@prayertools/shared/landing'
import { videoEmbed } from '@prayertools/shared/video'
import { isEmptyDoc } from '@prayertools/shared/tiptap'
import { PLATFORM_NAME, cleanSenderName, isPlatformName, senderLocalError } from '@prayertools/shared/site-names'

const MAX_DOC_BYTES = 200_000

export function ptDoc(input: unknown): TiptapDoc | null {
  if (!input || typeof input !== 'object') return null
  const d = input as TiptapDoc
  if (d.type !== 'doc' || (d.content !== undefined && !Array.isArray(d.content))) return null
  if (JSON.stringify(d).length > MAX_DOC_BYTES) ptBadRequest('Content is too long.')
  return d
}

function str(v: unknown, max = 500): string | undefined {
  return typeof v === 'string' && v.trim() ? v.trim().slice(0, max) : undefined
}

function url(v: unknown): string | undefined {
  const s = str(v, 2000)
  return s && /^(https?:\/\/|\/)/.test(s) ? s : undefined
}

function unit(v: unknown): number | undefined {
  return typeof v === 'number' && v >= 0 && v <= 1 ? v : undefined
}

// A crop inside the image, at least 2% of it each way.
export function ptImageCrop(input: unknown): ImageCrop | undefined {
  const c = (input ?? {}) as Record<string, unknown>
  const [x, y, w, h] = [unit(c.x), unit(c.y), unit(c.w), unit(c.h)]
  if (x === undefined || y === undefined || w === undefined || h === undefined) return undefined
  if (w < 0.02 || h < 0.02 || x + w > 1.0001 || y + h > 1.0001) return undefined
  return { x, y, w, h }
}

// A translatable text with at least one non-blank value, else undefined.
function filledText(t: TranslatableText | null): TranslatableText | undefined {
  return t && Object.values(t.values).some(v => v.trim()) ? t : undefined
}

function clean<T extends object>(o: T): T {
  return Object.fromEntries(Object.entries(o).filter(([, v]) => v !== undefined && v !== null)) as T
}

export function ptBranding(input: unknown): SiteBranding {
  const b = (input ?? {}) as Record<string, unknown>
  const color = str(b.color, 9)
  if (color && !parseHex(color)) ptBadRequest('Brand color must be a hex color.')
  return clean({
    color,
    logo_url: url(b.logo_url),
    logo_asset_id: str(b.logo_asset_id, 40),
    logo_source_url: url(b.logo_source_url),
    logo_crop: ptImageCrop(b.logo_crop)
  })
}

export function ptCampaignBranding(input: unknown): CampaignBranding {
  const b = (input ?? {}) as Record<string, unknown>
  return clean({
    image_url: url(b.image_url),
    image_asset_id: str(b.image_asset_id, 40),
    image_alt: parseText(b.image_alt) ?? undefined,
    image_credit: str(b.image_credit, 200),
    image_source_url: url(b.image_source_url),
    image_crop: ptImageCrop(b.image_crop),
    focal_x: unit(b.focal_x),
    focal_y: unit(b.focal_y),
    tint: b.tint === false ? false : undefined,
    share_image_url: url(b.share_image_url),
    share_image_source_url: url(b.share_image_source_url),
    share_image_crop: ptImageCrop(b.share_image_crop)
  })
}

export function ptIdentity(input: unknown): SiteEmailIdentity {
  const i = (input ?? {}) as Record<string, unknown>
  const replyTo = str(i.reply_to, 254)
  if (replyTo && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(replyTo)) ptBadRequest('Reply-to must be an email address.')
  const local = str(i.from_local, 64)?.toLowerCase()
  const localError = local ? senderLocalError(local) : null
  if (localError === 'invalid') ptBadRequest('The sending address may only use letters, digits, dots, hyphens and underscores.')
  if (localError === 'reserved') ptBadRequest('This sending address is reserved.')
  const fromName = cleanSenderName(str(i.from_name, 80) ?? '') || undefined
  if (fromName && isPlatformName(fromName)) ptBadRequest(`The sender name can't be ${PLATFORM_NAME}.`)
  return clean({
    from_name: fromName,
    from_local: local,
    reply_to: replyTo,
    logo_url: url(i.logo_url),
    signature: parseText(i.signature) ?? undefined,
    banner: EMAIL_BANNERS.includes(i.banner as EmailBanner) ? i.banner as EmailBanner : undefined,
    header_name: str(i.header_name, 80),
    footer: filledText(parseText(i.footer))
  })
}

export function ptLanding(input: unknown): CampaignLanding {
  const l = (input ?? {}) as Record<string, unknown>
  const docs = (input: unknown) => {
    const out: Record<string, TiptapDoc> = {}
    for (const [lang, doc] of Object.entries((input ?? {}) as Record<string, unknown>)) {
      const d = ptDoc(doc)
      if (d) out[lang] = d
    }
    return out
  }
  const why = docs(l.why)
  const about = docs(l.about)
  const together = docs(l.together)
  const custom: LandingCustomSection[] = []
  for (const raw of Array.isArray(l.custom) ? (l.custom as Record<string, unknown>[]).slice(0, 12) : []) {
    const heading = parseText(raw.heading)
    if (!heading) continue
    const body: Record<string, TiptapDoc> = {}
    for (const [lang, doc] of Object.entries((raw.body ?? {}) as Record<string, unknown>)) {
      const d = ptDoc(doc)
      if (d) body[lang] = d
    }
    custom.push(clean({
      id: str(raw.id, 40) ?? crypto.randomUUID(),
      heading,
      body,
      image_url: url(raw.image_url),
      image_alt: parseText(raw.image_alt) ?? undefined,
      video_url: videoEmbed(url(raw.video_url)) ? url(raw.video_url) : undefined,
      button_label: parseText(raw.button_label) ?? undefined,
      button_url: url(raw.button_url)
    }) as LandingCustomSection)
  }
  const customIds = custom.map(s => s.id)
  const hidden = Array.isArray(l.hidden) ? (l.hidden as unknown[]).filter((s): s is string => typeof s === 'string' && isHideableSection(s, customIds)) : undefined
  return clean({ subtitle: parseText(l.subtitle) ?? undefined, why, about, together, hidden, order: storedLandingOrder(l.order, customIds), custom, stories: typeof l.stories === 'boolean' ? l.stories : undefined, story_ids: parseStoryIds(l.story_ids), about_hidden: parseAboutHidden(l.about_hidden) })
}

export function ptShare(input: unknown): CampaignShare {
  const s = (input ?? {}) as Record<string, unknown>
  return clean({ messages: parseText(s.messages) ?? undefined })
}

// A campaign's own email text: only what the champion wrote, so an empty
// tagline or note leaves the email as it is.
export function ptEmailText(input: unknown): CampaignEmailText {
  const e = (input ?? {}) as Record<string, unknown>
  const docs = (byLang: unknown) => {
    const out: Record<string, TiptapDoc> = {}
    for (const [lang, doc] of Object.entries((byLang ?? {}) as Record<string, unknown>)) {
      const d = ptDoc(doc)
      if (d && !isEmptyDoc(d)) out[lang] = d
    }
    return Object.keys(out).length ? out : undefined
  }
  const tagline = parseText(e.tagline)
  return clean({
    tagline: tagline && Object.values(tagline.values).some(v => v.trim()) ? tagline : undefined,
    welcome: docs(e.welcome),
    reminder: docs(e.reminder)
  })
}

export function ptFieldOptions(input: unknown): { key: string, label: TranslatableText }[] {
  const list = Array.isArray(input) ? input.slice(0, 20) : []
  const out: { key: string, label: TranslatableText }[] = []
  for (const o of list as Record<string, unknown>[]) {
    const label = parseText(o.label)
    const key = String(o.key ?? '').toLowerCase().replace(/[^a-z0-9_-]/g, '').slice(0, 40)
    if (label && key && !out.some(x => x.key === key)) out.push({ key, label })
  }
  return out
}
