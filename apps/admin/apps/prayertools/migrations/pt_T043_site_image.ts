// A site's image library, shared by its team. Filled once with the images the
// site already uses on this server's storage: in its own prayer content, its
// campaigns' headers, share images, landing sections and email notes, and its
// logos. Cropped images give the image they were cropped from. An image that
// is also in someone's personal library takes that entry's details.
import { type Kysely, sql } from 'kysely'

type Doc = { type?: string, attrs?: Record<string, unknown>, content?: Doc[] }
type Text = { source: string, values: Record<string, string> }
type Docs = Record<string, Doc>
interface Branding { image_url?: string, image_source_url?: string, image_alt?: Text, image_credit?: string, share_image_url?: string, share_image_source_url?: string, logo_url?: string, logo_source_url?: string }
interface Landing { why?: Docs, about?: Docs, together?: Docs, custom?: { image_url?: string, image_alt?: Text, body?: Docs }[] }
interface Found { url: string, alt: Text | null, credit: string | null, at: Date }

// The storage base the admin app stores uploads under (`libraryImageBase` in
// server/utils/pt-images.ts), and the names it gives them.
function storedImage(url: unknown): url is string {
  const env = process.env
  const base = env.S3_ENDPOINT && env.S3_ACCESS_KEY_ID && env.S3_BUCKET_NAME && env.S3_PUBLIC_BASE_URL
    ? `${env.S3_PUBLIC_BASE_URL.replace(/\/$/, '')}/pt-images/`
    : `${(env.NUXT_PUBLIC_SITE_URL || 'http://localhost:2380').replace(/\/$/, '')}/uploads/`
  return typeof url === 'string' && url.startsWith(base) && /^[0-9a-f]{32}\.(webp|png|jpe?g)$/.test(url.slice(base.length))
}

async function fill(db: Kysely<unknown>): Promise<void> {
  const sites = await sql<{ org_id: string, default_language: string, branding: Branding, email_identity: { logo_url?: string }, updated_at: Date }>`
    SELECT org_id, default_language, branding, email_identity, updated_at FROM pt_site`.execute(db)
  for (const site of sites.rows) {
    const found = new Map<string, Found>()
    const add = (url: unknown, at: Date, alt?: Text | { language: string, text: unknown } | null, credit?: unknown) => {
      if (!storedImage(url)) return
      const image = found.get(url) ?? { url, alt: null, credit: null, at }
      if (at > image.at) image.at = at
      if (!image.credit && typeof credit === 'string' && credit.trim()) image.credit = credit.trim().slice(0, 200)
      const values = alt && 'values' in alt ? alt.values : alt && typeof alt.text === 'string' && alt.text.trim() ? { [alt.language]: alt.text.trim() } : {}
      for (const [language, text] of Object.entries(values ?? {})) {
        if (typeof text !== 'string' || !text) continue
        image.alt ??= { source: language, values: {} }
        image.alt.values[language] ??= text
        if (language === site.default_language) image.alt.source = language
      }
      found.set(url, image)
    }
    const walk = (node: Doc | undefined, language: string, at: Date) => {
      if (!node) return
      if (node.type === 'image' || node.type === 'imageResize') add(node.attrs?.src, at, { language, text: node.attrs?.alt })
      node.content?.forEach(child => walk(child, language, at))
    }
    const walkDocs = (docs: Docs | undefined, at: Date) => {
      for (const [language, doc] of Object.entries(docs ?? {})) walk(doc, language, at)
    }

    const entries = await sql<{ content: Doc, language: string, updated_at: Date }>`
      SELECT e.content, e.language, e.updated_at FROM pt_site_library sl
      JOIN pt_site_entry e ON e.site_library_id = sl.id
      WHERE sl.org_id = ${site.org_id}`.execute(db)
    for (const e of entries.rows) walk(e.content, e.language, e.updated_at)

    const campaigns = await sql<{ branding: Branding, landing: Landing, email_text: { welcome?: Docs, reminder?: Docs }, updated_at: Date }>`
      SELECT branding, landing, email_text, updated_at FROM pt_campaign WHERE org_id = ${site.org_id}`.execute(db)
    for (const c of campaigns.rows) {
      add(c.branding.image_source_url || c.branding.image_url, c.updated_at, c.branding.image_alt, c.branding.image_credit)
      add(c.branding.share_image_source_url || c.branding.share_image_url, c.updated_at)
      for (const s of c.landing.custom ?? []) {
        add(s.image_url, c.updated_at, s.image_alt)
        walkDocs(s.body, c.updated_at)
      }
      for (const docs of [c.landing.why, c.landing.about, c.landing.together, c.email_text.welcome, c.email_text.reminder]) walkDocs(docs, c.updated_at)
    }
    add(site.branding.logo_source_url || site.branding.logo_url, site.updated_at)
    add(site.email_identity.logo_url, site.updated_at)

    for (const image of found.values()) {
      await sql`
        INSERT INTO pt_site_image (org_id, url, url_small, storage_key, width, height, alt, credit, added_by, created_at)
        SELECT ${site.org_id}, ${image.url}, a.url_small, a.storage_key, a.width, a.height,
          coalesce(a.alt, ${image.alt ? JSON.stringify(image.alt) : null}::text::jsonb), coalesce(a.credit, ${image.credit}), a.owner_user_id, ${image.at}
        FROM (SELECT 1) one
        LEFT JOIN LATERAL (SELECT * FROM pt_personal_asset p WHERE p.url = ${image.url} ORDER BY p.created_at LIMIT 1) a ON true
        ON CONFLICT (org_id, url) DO NOTHING`.execute(db)
    }
  }
}

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    CREATE TABLE pt_site_image (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      url text NOT NULL,
      url_small text,
      storage_key text,
      width integer,
      height integer,
      alt jsonb,
      credit text,
      added_by uuid REFERENCES users(id) ON DELETE SET NULL,
      created_at timestamptz NOT NULL DEFAULT now(),
      archived_at timestamptz,
      UNIQUE (org_id, url)
    )
  `.execute(db)
  await sql`CREATE INDEX pt_site_image_org_idx ON pt_site_image (org_id, created_at DESC)`.execute(db)
  await sql`ALTER TABLE pt_site_image ENABLE ROW LEVEL SECURITY`.execute(db)
  await sql`
    CREATE POLICY tenant_isolation ON pt_site_image FOR ALL
      USING       (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
      WITH CHECK  (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
  `.execute(db)
  await fill(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP TABLE IF EXISTS pt_site_image`.execute(db)
}
