import { sql, type Transaction } from 'kysely'
import type { Database } from '#core/server/database/schema'
import type { TenantContext } from '#tenant/server'
import type { Cadence, TiptapDoc } from '@prayertools/shared/db/schema'
import { CADENCES } from '@prayertools/shared/setup'
import { jsonb } from '@prayertools/shared/db/json'
import { newerEditions } from '@prayertools/shared/editions'

type Tx = Transaction<Database>

export async function ptSiteLibrary(tx: Tx, id: string) {
  const sl = await tx.selectFrom('pt_site_library').selectAll().where('id', '=', id).executeTakeFirst()
  if (!sl) ptNotFound('Library not found on this site.')
  return sl
}

// The first edit of a followed library gives the site its own copy, frozen
// at the version it was on. From then on library updates never change it.
export async function ptFreezeCopy(tx: Tx, siteLibraryId: string): Promise<void> {
  const sl = await ptSiteLibrary(tx, siteLibraryId)
  if (!sl.library_id || sl.frozen_version !== null) return
  const lib = await tx.selectFrom('pt_library').select(['published_version']).where('id', '=', sl.library_id).executeTakeFirst()
  const entries = await tx.selectFrom('pt_library_entry').select(['day', 'language', 'published']).where('library_id', '=', sl.library_id).where('published', 'is not', null).execute()
  for (const e of entries) {
    await tx.insertInto('pt_site_entry').values({ site_library_id: siteLibraryId, day: e.day, language: e.language, content: jsonb(e.published), edited: false } as never)
      .onConflict(oc => oc.columns(['site_library_id', 'day', 'language']).doNothing()).execute()
  }
  await tx.updateTable('pt_site_library').set({ frozen_version: lib?.published_version ?? 0 }).where('id', '=', siteLibraryId).execute()
}

// Replaces the site's copy with the library's latest published version,
// discarding the site's edits to that library.
export async function ptTakeLibraryUpdate(tx: Tx, siteLibraryId: string): Promise<void> {
  const sl = await ptSiteLibrary(tx, siteLibraryId)
  if (!sl.library_id) ptBadRequest('This content was written for the site; there is no library to update from.')
  await tx.deleteFrom('pt_site_entry').where('site_library_id', '=', siteLibraryId).execute()
  await tx.updateTable('pt_site_library').set({ frozen_version: null }).where('id', '=', siteLibraryId).execute()
}

// Whether the library is shared with the user. The share table's own policies
// need the personal-app user, so this reads it through its owner function.
async function ptLibrarySharedWithUser(tx: Tx, libraryId: string, userId: string): Promise<boolean> {
  const { rows } = await sql<{ shared: boolean }>`select pt_library_shares_has_member(${libraryId}::uuid, ${userId}::uuid) as shared`.execute(tx)
  return !!rows[0]?.shared
}

export async function ptLibraryReadable(tx: Tx, libraryId: string, userId: string) {
  const lib = await tx.selectFrom('pt_library').selectAll().where('id', '=', libraryId).executeTakeFirst()
  if (!lib) ptNotFound('Library not found.')
  if (lib.visibility !== 'published' && lib.owner_user_id !== userId && !(await ptLibrarySharedWithUser(tx, libraryId, userId))) ptNotFound('Library not found.')
  return lib
}

// Whether a campaign's content says {in_place} or {of_place} anywhere; with `name`, {place} too.
export async function ptCampaignUsesPlacePhrases(tx: Tx, campaignId: string, { name = false } = {}): Promise<boolean> {
  return campaignContentMatches(tx, campaignId, name ? '\\{((in|of)_)?place\\}' : '\\{(in|of)_place\\}')
}

// Whether a campaign's content says {people_group} anywhere.
export async function ptCampaignUsesPeopleGroup(tx: Tx, campaignId: string): Promise<boolean> {
  return campaignContentMatches(tx, campaignId, '\\{people_group\\}')
}

async function campaignContentMatches(tx: Tx, campaignId: string, pattern: string): Promise<boolean> {
  const libs = await tx.selectFrom('pt_campaign_library as cl').innerJoin('pt_site_library as sl', 'sl.id', 'cl.site_library_id')
    .select(['sl.id', 'sl.library_id', 'sl.frozen_version']).where('cl.campaign_id', '=', campaignId).execute()
  const followed = libs.filter(l => l.library_id && l.frozen_version === null).map(l => l.library_id!)
  const own = libs.filter(l => !l.library_id || l.frozen_version !== null).map(l => l.id)
  if (followed.length) {
    const hit = await tx.selectFrom('pt_library_entry').select('id').where('library_id', 'in', followed)
      .where(sql<boolean>`published::text ~ ${pattern}`).limit(1).executeTakeFirst()
    if (hit) return true
  }
  if (own.length) {
    const hit = await tx.selectFrom('pt_site_entry').select('id').where('site_library_id', 'in', own)
      .where(sql<boolean>`content::text ~ ${pattern}`).limit(1).executeTakeFirst()
    if (hit) return true
  }
  return false
}

// A campaign's stacked libraries with each language's entry, stale and draft days (a draft default-language day
// is a draft in every language). `entryCount` and `coverage` leave drafts out; `lastDay` includes them.
export async function ptCampaignLibraries(tx: Tx, campaignId: string, languages: string[]) {
  const site = await ptSite(tx)
  const rows = await tx
    .selectFrom('pt_campaign_library as cl')
    .innerJoin('pt_site_library as sl', 'sl.id', 'cl.site_library_id')
    .leftJoin('pt_library as l', 'l.id', 'sl.library_id')
    .select([
      'cl.position', 'sl.id', 'sl.title', 'sl.cadence', 'sl.library_id', 'sl.frozen_version',
      'l.title as library_title', 'l.published_version', 'l.credit', 'l.license', 'l.entry_count', 'l.languages as library_languages', 'l.owner_user_id'
    ])
    .where('cl.campaign_id', '=', campaignId)
    .orderBy('cl.position')
    .execute()
  const libraries = []
  for (const r of rows) {
    const follows = !!r.library_id && r.frozen_version === null
    const entries = follows
      ? (await tx.selectFrom('pt_library_entry').select(['day', 'language'])
          .where('library_id', '=', r.library_id!).where('published', 'is not', null).execute()).map(e => ({ ...e, stale: false, draft: false }))
      : await tx.selectFrom('pt_site_entry').select(['day', 'language', 'stale', 'draft']).where('site_library_id', '=', r.id).execute()
    const sourceDrafts = new Set(entries.filter(e => e.draft && e.language === site.default_language).map(e => e.day))
    const hidden = (e: { day: number, draft: boolean }) => e.draft || sourceDrafts.has(e.day)
    const entryDays: Record<string, number[]> = {}
    const staleDays: Record<string, number[]> = {}
    const draftDays: Record<string, number[]> = {}
    for (const e of entries) {
      ;(entryDays[e.language] ??= []).push(e.day)
      if (e.stale) (staleDays[e.language] ??= []).push(e.day)
      if (hidden(e)) (draftDays[e.language] ??= []).push(e.day)
    }
    const published = entries.filter(e => !hidden(e))
    const coverage: Record<string, number> = {}
    for (const e of published) coverage[e.language] = (coverage[e.language] ?? 0) + 1
    const entryCount = follows ? Number(r.entry_count ?? 0) : Math.max(0, ...published.map(e => e.day))
    const lastDay = follows ? entryCount : Math.max(0, ...entries.map(e => e.day))
    libraries.push({
      siteLibraryId: r.id,
      title: r.title,
      cadence: r.cadence,
      libraryId: r.library_id,
      follows,
      frozenVersion: r.frozen_version,
      latestVersion: r.published_version ?? null,
      updateAvailable: !!r.library_id && r.frozen_version !== null && (r.published_version ?? 0) > r.frozen_version,
      credit: r.credit,
      license: r.license,
      entryCount,
      lastDay,
      coverage,
      entryDays,
      staleDays,
      draftDays,
      draftCount: entries.filter(hidden).length,
      missingLanguages: languages.filter(l => (coverage[l] ?? 0) < entryCount),
      staleCount: entries.filter(e => e.stale).length
    })
  }
  return libraries
}

// One entry of a site library: the library's published text while the site
// follows it, the site's copy otherwise. `sourceDraft`: the day is a draft in the default language.
export async function ptSiteEntry(tx: Tx, siteLibraryId: string, day: number, lang: string) {
  const sl = await ptSiteLibrary(tx, siteLibraryId)
  if (!Number.isInteger(day) || day < 1) ptBadRequest('Invalid day.')
  const follows = !!sl.library_id && sl.frozen_version === null
  if (follows) {
    const rows = await tx.selectFrom('pt_library_entry').select(['language', 'published']).where('library_id', '=', sl.library_id!).where('day', '=', day).where('published', 'is not', null).execute()
    const hit = rows.find(r => r.language === lang)
    return { source: 'library', doc: (hit?.published ?? null) as TiptapDoc | null, stale: false, edited: false, draft: false, sourceDraft: false, languages: rows.map(r => r.language) }
  }
  const site = await ptSite(tx)
  const rows = await tx.selectFrom('pt_site_entry').select(['language', 'content', 'stale', 'edited', 'draft']).where('site_library_id', '=', sl.id).where('day', '=', day).execute()
  const hit = rows.find(r => r.language === lang)
  const sourceDraft = lang !== site.default_language && !!rows.find(r => r.language === site.default_language)?.draft
  return { source: 'site', doc: (hit?.content ?? null) as TiptapDoc | null, stale: hit?.stale ?? false, edited: hit?.edited ?? false, draft: hit?.draft ?? false, sourceDraft, languages: rows.map(r => r.language) }
}

// Checks an entry write's language and day, and the permission that language needs:
// pt.content.write for the default, pt.content.translate for the others.
async function ptEntryTarget(tx: Tx, ctx: TenantContext, b: { day?: number, lang?: string }) {
  const site = await ptSite(tx)
  const lang = String(b.lang ?? '')
  const day = Number(b.day)
  if (!site.languages.includes(lang)) ptBadRequest('Not a site language.')
  if (!Number.isInteger(day) || day < 1 || day > 3650) ptBadRequest('Invalid day.')
  const isSource = lang === site.default_language
  ptNeed(ctx, isSource ? 'pt.content.write' : 'pt.content.translate')
  return { lang, day, isSource }
}

// Saves one entry (day × language), freezing a followed library's copy first. Without `draft` an entry keeps
// its state and a new one is published; `sourceDraft` says a translation is hidden by its draft default-language day.
export async function ptSaveSiteEntry(tx: Tx, ctx: TenantContext, b: { siteLibraryId?: string, day?: number, lang?: string, doc?: unknown, followsEdit?: boolean, draft?: boolean }) {
  const { lang, day, isSource } = await ptEntryTarget(tx, ctx, b)
  const doc = ptDoc(b.doc)
  if (!doc) ptBadRequest('Invalid content.')
  const siteLibraryId = String(b.siteLibraryId ?? '')
  await ptFreezeCopy(tx, siteLibraryId)
  const now = new Date()
  const draft = b.draft ?? false
  const saved = await tx.insertInto('pt_site_entry')
    .values({ site_library_id: siteLibraryId, day, language: lang, content: jsonb(doc), edited: true, stale: false, draft, updated_at: now } as never)
    .onConflict(oc => oc.columns(['site_library_id', 'day', 'language']).doUpdateSet({
      content: jsonb(doc) as never, edited: true, stale: false, updated_at: now, ...(typeof b.draft === 'boolean' ? { draft: b.draft } : {})
    }))
    .returning('draft')
    .executeTakeFirstOrThrow()
  if (isSource) {
    await tx.updateTable('pt_site_entry').set({ stale: true })
      .where('site_library_id', '=', siteLibraryId).where('day', '=', day).where('language', '!=', lang).execute()
  }
  return { ok: true, draft: saved.draft, sourceDraft: !isSource && await ptSourceIsDraft(tx, siteLibraryId, day) }
}

async function ptSourceIsDraft(tx: Tx, siteLibraryId: string, day: number): Promise<boolean> {
  const site = await ptSite(tx)
  const row = await tx.selectFrom('pt_site_entry').select('draft')
    .where('site_library_id', '=', siteLibraryId).where('day', '=', day).where('language', '=', site.default_language).executeTakeFirst()
  return row?.draft ?? false
}

// Drafts or publishes one entry of the site's own copy; a draft default-language entry hides the day in every
// language. A followed library's days are its published text, so they have no draft state.
export async function ptSetEntryDraft(tx: Tx, ctx: TenantContext, b: { siteLibraryId?: string, day?: number, lang?: string, draft?: boolean }) {
  const { lang, day } = await ptEntryTarget(tx, ctx, b)
  if (typeof b.draft !== 'boolean') ptBadRequest('Say whether the entry is a draft.')
  const sl = await ptSiteLibrary(tx, String(b.siteLibraryId ?? ''))
  if (sl.library_id && sl.frozen_version === null) ptBadRequest('This prayer guide is followed, so its days are always shown. Edit a day first to give your site its own copy.')
  const res = await tx.updateTable('pt_site_entry').set({ draft: b.draft, updated_at: new Date() })
    .where('site_library_id', '=', sl.id).where('day', '=', day).where('language', '=', lang).executeTakeFirst()
  if (!Number(res.numUpdatedRows)) ptNotFound('Nothing is written for that day yet.')
  return { ok: true }
}

// The campaign's libraries that have newer editions of their series, each with
// those the user may use as in the catalog (published; public, theirs or shared with them), newest first.
export async function ptNewerEditions(tx: Tx, userId: string, campaignId: string) {
  const stack = await tx.selectFrom('pt_campaign_library as cl')
    .innerJoin('pt_site_library as sl', 'sl.id', 'cl.site_library_id')
    .innerJoin('pt_library as l', 'l.id', 'sl.library_id')
    .select(['sl.id as siteLibraryId', 'sl.frozen_version', 'l.id', 'l.owner_user_id', 'l.title', 'l.series', 'l.edition'])
    .where('cl.campaign_id', '=', campaignId).where('l.series', 'is not', null)
    .orderBy('cl.position').execute()
  if (!stack.length) return []
  // An edition the campaign already uses is not offered in place of another.
  const stacked = new Set(stack.map(s => s.id))
  const candidates = (await tx.selectFrom('pt_library').select(['id', 'owner_user_id', 'title', 'series', 'edition'])
    .where(sql<string>`lower(series)`, 'in', [...new Set(stack.map(s => s.series!.toLowerCase()))])
    .where('published_version', '>', 0)
    .where(eb => eb.or([
      eb('visibility', '=', 'published'),
      eb('owner_user_id', '=', userId),
      sql<boolean>`pt_library_shares_has_member(pt_library.id, ${userId}::uuid)`
    ]))
    .execute()).filter(c => !stacked.has(c.id))
  const edited = new Set((await tx.selectFrom('pt_site_entry').select('site_library_id').distinct()
    .where('site_library_id', 'in', stack.map(s => s.siteLibraryId)).where('edited', '=', true).execute()).map(r => r.site_library_id))
  return stack.map(s => ({
    siteLibraryId: s.siteLibraryId,
    library: { id: s.id, title: s.title, edition: s.edition },
    // The site's edits belong to its copy of this edition.
    edited: s.frozen_version !== null || edited.has(s.siteLibraryId),
    newer: newerEditions(s, candidates).map(n => ({ id: n.id, title: n.title, edition: n.edition }))
  })).filter(s => s.newer.length)
}

// Stacks content on a campaign: a catalog library the site follows, or a new
// site library to write from scratch. It goes last, or at `position`.
export async function ptAddCampaignContent(tx: Tx, ctx: Pick<TenantContext, 'userId'>, b: { campaignId?: string, libraryId?: string, title?: string, cadence?: string }, position?: number) {
  const campaign = await tx.selectFrom('pt_campaign').select(['id', 'cadence', 'name']).where('id', '=', String(b.campaignId)).executeTakeFirst()
  if (!campaign) ptNotFound('Campaign not found.')
  let siteLibraryId: string
  if (b.libraryId) {
    const lib = await ptLibraryReadable(tx, b.libraryId, ctx.userId)
    const existing = await tx.selectFrom('pt_site_library').select('id').where('library_id', '=', lib.id).executeTakeFirst()
    siteLibraryId = existing?.id ?? (await tx.insertInto('pt_site_library').values({ library_id: lib.id, title: lib.title, cadence: lib.cadence }).returning('id').executeTakeFirstOrThrow()).id
  } else {
    const title = (String(b.title ?? '').trim() || `${campaign.name} library`).slice(0, 120)
    const cadence = CADENCES.includes(b.cadence as Cadence) ? b.cadence as Cadence : campaign.cadence
    siteLibraryId = (await tx.insertInto('pt_site_library').values({ library_id: null, title, cadence }).returning('id').executeTakeFirstOrThrow()).id
  }
  const max = await tx.selectFrom('pt_campaign_library').select(eb => eb.fn.max('position').as('max')).where('campaign_id', '=', campaign.id).executeTakeFirst()
  await tx.insertInto('pt_campaign_library').values({ campaign_id: campaign.id, site_library_id: siteLibraryId, position: position ?? Number(max?.max ?? -1) + 1 })
    .onConflict(oc => oc.columns(['campaign_id', 'site_library_id']).doNothing()).execute()
  return { siteLibraryId }
}
