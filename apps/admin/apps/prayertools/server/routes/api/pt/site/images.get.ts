// Images used on the site, for any member to reuse: in its prayer content,
// campaign pages and emails, and its logos. Newest use first. Cropped images
// give the image they were cropped from.
import { sql } from 'kysely'
import type { CampaignBranding, CampaignEmailText, CampaignLanding, SiteBranding, SiteEmailIdentity, TiptapDoc, TiptapNode, TranslatableText } from '@prayertools/shared/db/schema'

interface SiteImage { url: string, alt: TranslatableText | null, credit: string | null, at: number }

export default definePtHandler('pt.site.read', async (_event, tx) => {
  const site = await tx.selectFrom('pt_site').select(['default_language', 'languages', 'branding', 'email_identity', 'updated_at']).executeTakeFirst()
  if (!site) return { images: [] }
  const found = new Map<string, SiteImage>()

  const add = (url: unknown, when: Date | string, alt?: TranslatableText | { language: string, text: unknown } | null, credit?: string | null) => {
    if (typeof url !== 'string' || !/^https?:\/\//.test(url)) return
    const at = new Date(when).getTime()
    const image = found.get(url) ?? { url, alt: null, credit: null, at }
    image.at = Math.max(image.at, at)
    image.credit ||= credit?.trim() || null
    const values = alt && 'values' in alt ? alt.values : alt && typeof alt.text === 'string' && alt.text.trim() ? { [alt.language]: alt.text.trim() } : {}
    for (const [language, text] of Object.entries(values)) {
      if (!text) continue
      image.alt ??= { source: language, values: {} }
      image.alt.values[language] ??= text
      if (language === site.default_language) image.alt.source = language
    }
    found.set(url, image)
  }
  const walk = (node: TiptapNode | TiptapDoc | undefined, language: string, at: Date | string) => {
    if (!node) return
    if (node.type === 'image' || node.type === 'imageResize') add((node as TiptapNode).attrs?.src, at, { language, text: (node as TiptapNode).attrs?.alt })
    node.content?.forEach(child => walk(child, language, at))
  }
  const walkDocs = (docs: Record<string, TiptapDoc> | undefined, at: Date | string) => {
    for (const [language, doc] of Object.entries(docs ?? {})) walk(doc, language, at)
  }

  // The site's own copies, and the published entries of libraries it follows.
  const content = await sql<{ url: string, language: string, alt: string | null, at: Date }>`
    WITH docs AS (
      SELECT e.content AS doc, e.language, e.updated_at FROM pt_site_entry e
      UNION ALL
      SELECT le.published, le.language, le.updated_at FROM pt_site_library sl
      JOIN pt_library_entry le ON le.library_id = sl.library_id
      WHERE sl.frozen_version IS NULL AND le.published IS NOT NULL AND le.language = ANY(${site.languages})
    )
    SELECT n->'attrs'->>'src' AS url, d.language, n->'attrs'->>'alt' AS alt, max(d.updated_at) AS at
    FROM docs d, jsonb_path_query(d.doc, 'lax $.** ? (@.type == "image" || @.type == "imageResize")') AS n
    GROUP BY 1, 2, 3`.execute(tx)
  for (const r of content.rows) add(r.url, r.at, { language: r.language, text: r.alt })

  const campaigns = await tx.selectFrom('pt_campaign').select(['branding', 'landing', 'email_text', 'updated_at']).execute()
  for (const c of campaigns) {
    const branding = c.branding as CampaignBranding
    const landing = c.landing as CampaignLanding
    const email = c.email_text as CampaignEmailText
    add(branding.image_source_url || branding.image_url, c.updated_at, branding.image_alt, branding.image_credit)
    add(branding.share_image_source_url || branding.share_image_url, c.updated_at)
    for (const s of landing.custom ?? []) {
      add(s.image_url, c.updated_at, s.image_alt)
      walkDocs(s.body, c.updated_at)
    }
    for (const docs of [landing.why, landing.about, landing.together, email.welcome, email.reminder]) walkDocs(docs, c.updated_at)
  }

  const branding = site.branding as SiteBranding
  add(branding.logo_source_url || branding.logo_url, site.updated_at)
  add((site.email_identity as SiteEmailIdentity).logo_url, site.updated_at)

  return { images: [...found.values()].sort((a, b) => b.at - a.at).slice(0, 300).map(({ at: _at, ...image }) => image) }
})
