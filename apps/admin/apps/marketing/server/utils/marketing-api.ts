import type { H3Event } from 'h3'
import type { Transaction } from 'kysely'
import type { Database } from '#core/server/database/schema'
import { db } from '#core/server/utils/database'
import { getClientIp } from '#core/server/utils/client-ip'
import { withUserContext } from '#core/server/utils/personal-apps'
import { listUserOrgs, withOrgContext, withOrgScope, type TenantContext } from '#tenant/server'
import { getMarketingHost } from '../../lib/registry'
import { parseVersions } from '../../lib/render'
import { jsonb, textArray, uuidArray } from '../../lib/db'
import { listConditions, listPurposes, parseListDefinition } from '../../lib/lists'
import { deriveTranslations, ensureUids, extractTexts, textsByPosition } from '../../lib/builder-content'
import type { EmailVersions, ListDefinition, MarketingDb, MarketingHost, MarketingLanguage, MarketingTx } from '../../lib/types'

export type MarketingPerm = 'marketing.access' | 'marketing.send'

export function marketingTx(tx: Transaction<Database>): MarketingTx {
  return tx as unknown as MarketingTx
}

export function marketingDb(): MarketingDb {
  return db as unknown as MarketingDb
}

export function marketingHost(): MarketingHost {
  const host = getMarketingHost()
  if (!host) throw createError({ statusCode: 503, statusMessage: 'Site email is not set up on this server.' })
  return host
}

// Errors thrown by the layer's plain modules carry a statusCode; surface them
// as HTTP errors instead of 500s.
function asHttpError(err: unknown): never {
  const e = err as { statusCode?: number, statusMessage?: string, message?: string }
  if (e && typeof e.statusCode === 'number' && !(err as { __h3_error__?: boolean }).__h3_error__) {
    throw createError({ statusCode: e.statusCode, statusMessage: e.statusMessage ?? e.message })
  }
  throw err
}

// Site-scoped endpoints: reads the body before the org transaction opens, runs
// inside the active org and checks one permission.
export function defineMarketingHandler<T>(
  perm: MarketingPerm,
  fn: (event: H3Event, tx: Transaction<Database>, ctx: TenantContext) => Promise<T>
) {
  return defineEventHandler(async (event) => {
    if (['POST', 'PUT', 'PATCH', 'DELETE'].includes(event.method)) {
      await readBody(event).catch(() => null)
    }
    try {
      return await withOrgContext(event, { appId: 'marketing' }, async (tx, ctx) => {
        if (!ctx.perms.has(perm as never)) {
          throw createError({ statusCode: 403, statusMessage: `Permission required: ${perm}` })
        }
        return await fn(event, tx, ctx)
      })
    } catch (err) {
      asHttpError(err)
    }
  })
}

// A user's own rows (templates, multi-site sends): signed in, no org, inside
// the host's personal app, whose transaction sets `app.current_user` so only
// the caller's rows are visible.
export function defineMarketingUserHandler<T>(fn: (event: H3Event, tx: MarketingTx, userId: string) => Promise<T>) {
  return defineEventHandler(async (event) => {
    if (['POST', 'PUT', 'PATCH', 'DELETE'].includes(event.method)) {
      await readBody(event).catch(() => null)
    }
    try {
      return await withUserContext(event, { appId: marketingHost().personalAppId }, async (tx, ctx) => await fn(event, marketingTx(tx), ctx.userId))
    } catch (err) {
      asHttpError(err)
    }
  })
}

export async function marketingBody<T = Record<string, unknown>>(event: H3Event): Promise<T> {
  const body = await readBody(event).catch(() => null)
  return (body && typeof body === 'object' ? body : {}) as T
}

export function marketingBadRequest(message: string): never {
  throw createError({ statusCode: 400, statusMessage: message })
}

export function marketingNotFound(message = 'Not found'): never {
  throw createError({ statusCode: 404, statusMessage: message })
}

// Refuses with the host's reason when the org may not send right now.
export async function marketingRequireNotBlocked(tx: Transaction<Database>, orgId: string): Promise<void> {
  const host = marketingHost()
  const reason = host.sendingBlocked ? await host.sendingBlocked(marketingTx(tx), orgId) : null
  if (reason) throw createError({ statusCode: 423, statusMessage: reason })
}

export function marketingIsUuid(v: unknown): v is string {
  return typeof v === 'string' && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v)
}

export interface MarketingDraftInput {
  versions: EmailVersions
  sourceLanguage: string
  audiences: string[]
}

// Validates composer input against the languages the site (or sites) run in.
export function marketingDraftInput(body: Record<string, unknown>, languages: string[]): MarketingDraftInput {
  const sourceLanguage = String(body.source_language ?? '')
  if (!languages.includes(sourceLanguage)) marketingBadRequest('Choose one of the site\'s languages as the source language.')
  const versions = parseVersions(body.versions ?? {}, languages)
  if (!versions[sourceLanguage]) versions[sourceLanguage] = { subject: '', content: { type: 'doc', content: [] } }
  const audiences = Array.isArray(body.audiences) ? [...new Set(body.audiences.map(a => String(a)).filter(a => /^[a-z0-9_:.-]{1,80}$/i.test(a)))] : []
  return { versions, sourceLanguage, audiences }
}

// The consent purpose the chosen audiences share, so previews and tests show
// the footer recipients get; null when they differ or none is chosen.
export async function marketingAudiencePurpose(host: MarketingHost, tx: MarketingTx, orgId: string, keys: string[]): Promise<string | null> {
  if (!keys.length) return null
  const purposes = new Set((await host.listAudiences(tx, orgId)).filter(a => keys.includes(a.key)).map(a => a.purpose))
  return purposes.size === 1 ? [...purposes][0]! : null
}

export function marketingScheduleTime(raw: unknown): Date {
  if (raw === null || raw === undefined || raw === '') return new Date()
  const d = new Date(String(raw))
  if (Number.isNaN(d.getTime())) marketingBadRequest('Invalid schedule time.')
  if (d.getTime() > Date.now() + 366 * 86_400_000) marketingBadRequest('Schedule within the next year.')
  return d.getTime() < Date.now() ? new Date() : d
}

export async function marketingUserEmail(userId: string): Promise<{ email: string, name: string }> {
  const u = await db.selectFrom('users').select(['email', 'display_name']).where('id', '=', userId).where('email', 'is not', null).$narrowType<{ email: string }>().executeTakeFirstOrThrow()
  return { email: u.email, name: u.display_name }
}

// Runs `fn` in its own transaction inside one org's RLS scope, for a
// user-owned (org-less) request that works on each chosen site in turn.
export async function marketingInOrg<T>(orgId: string, fn: (tx: MarketingTx) => Promise<T>): Promise<T> {
  return await withOrgScope(orgId, async tx => await fn(marketingTx(tx)))
}

export interface MarketingSite {
  id: string
  slug: string
  name: string
}

// Every site where the user may send site email.
export async function marketingSendableSites(userId: string): Promise<MarketingSite[]> {
  const orgs = await listUserOrgs(userId, { permission: 'marketing.send' as never, appId: 'marketing' })
  const host = marketingHost()
  const sendable: MarketingSite[] = []
  for (const o of orgs) {
    if (host.multiOrgSends && !await marketingInOrg(o.id, tx => host.multiOrgSends!(tx, o.id))) continue
    sendable.push({ id: o.id, slug: o.slug, name: o.name })
  }
  return sendable
}

// The visitor's address as core works it out, believing only trusted proxies.
export function marketingClientIp(event: H3Event): string | null {
  const ip = getClientIp(event)
  return ip === 'unknown' ? null : ip
}

// The chosen sites, each of which the user must be able to send from.
export async function marketingRequireSites(userId: string, orgIds: unknown): Promise<MarketingSite[]> {
  const ids = Array.isArray(orgIds) ? [...new Set(orgIds.filter(marketingIsUuid))] : []
  if (!ids.length) marketingBadRequest('Choose at least one site.')
  const sendable = await marketingSendableSites(userId)
  const chosen = ids.map(id => sendable.find(s => s.id === id))
  if (chosen.some(s => !s)) throw createError({ statusCode: 403, statusMessage: 'You can\'t send site email from one of the chosen sites.' })
  return chosen as MarketingSite[]
}

// Languages across the chosen sites (union, in first-seen order).
export async function marketingSitesLanguages(orgIds: string[]) {
  const host = marketingHost()
  const seen = new Map<string, MarketingLanguage>()
  const perSite: Record<string, { languages: string[], defaultLanguage: string }> = {}
  for (const orgId of orgIds) {
    const l = await marketingInOrg(orgId, tx => host.languages(tx, orgId))
    perSite[orgId] = { languages: l.languages.map(x => x.code), defaultLanguage: l.defaultLanguage }
    for (const lang of l.languages) if (!seen.has(lang.code)) seen.set(lang.code, lang)
  }
  return { languages: [...seen.values()], perSite }
}

// A new draft email for the active org.
// A builder email's versions as stored: the design with an id on every block,
// each translation as its words (a whole translated document is matched to
// the design in order), and every translation's document rebuilt.
export function marketingBuilderVersions(versions: EmailVersions, source: string): EmailVersions {
  const src = versions[source]
  if (!src) return versions
  const design = ensureUids(src.content)
  const out: EmailVersions = { ...versions, [source]: { ...src, content: design } }
  for (const [lang, v] of Object.entries(versions)) {
    if (lang === source || v.texts) continue
    if (!Object.keys(extractTexts(ensureUids(v.content))).length) {
      out[lang] = { ...v, texts: {} }
      continue
    }
    const texts = textsByPosition(design, v.content)
    if (!texts) marketingBadRequest(`The ${lang} version must have the same blocks, in the same order, as the ${source} version: a translation changes only the words.`)
    out[lang] = { ...v, texts }
  }
  return deriveTranslations(out, source)
}

// An email's own lists from a request body: validated against the org's
// conditions and purposes. Undefined when the body doesn't send them.
export async function marketingParseLists(tx: Transaction<Database>, orgId: string, input: unknown): Promise<ListDefinition[] | undefined> {
  if (input === undefined) return undefined
  if (!Array.isArray(input)) marketingBadRequest('lists must be an array.')
  if (input.length > 10) marketingBadRequest('An email can build 10 lists at most.')
  const host = marketingHost()
  const mtx = marketingTx(tx)
  const conditions = await listConditions(host, mtx, orgId)
  const purposes = (await listPurposes(host, mtx, orgId)).map(p => p.value)
  return input.map(l => parseListDefinition(l, conditions, purposes))
}

export async function marketingCreateDraft(tx: Transaction<Database>, ctx: TenantContext, body: Record<string, unknown>) {
  const host = marketingHost()
  const { languages } = await host.languages(marketingTx(tx), ctx.orgId)
  const input = marketingDraftInput(body, languages.map(l => l.code))
  const lists = await marketingParseLists(tx, ctx.orgId, body.lists) ?? []
  const editor = (host.editorFor ? await host.editorFor(marketingTx(tx), ctx.orgId) : 'builder') === 'builder' ? 'builder' : null
  const row = await tx
    .insertInto('marketing_email')
    .values({
      editor,
      versions: jsonb(editor ? marketingBuilderVersions(input.versions, input.sourceLanguage) : input.versions),
      source_language: input.sourceLanguage,
      audiences: textArray(input.audiences),
      lists: jsonb(lists),
      created_by: ctx.userId
    })
    .returning('id')
    .executeTakeFirstOrThrow()
  return { id: row.id }
}

// Replaces a draft's versions and audiences; 409 once it is no longer a draft.
export async function marketingUpdateDraft(tx: Transaction<Database>, ctx: TenantContext, id: string | undefined, body: Record<string, unknown>) {
  if (!marketingIsUuid(id)) marketingNotFound()
  const host = marketingHost()
  const { languages } = await host.languages(marketingTx(tx), ctx.orgId)
  const input = marketingDraftInput(body, languages.map(l => l.code))
  const lists = await marketingParseLists(tx, ctx.orgId, body.lists)
  const current = await tx.selectFrom('marketing_email').select('editor').where('id', '=', id).executeTakeFirst()
  const versions = current?.editor === 'builder' ? marketingBuilderVersions(input.versions, input.sourceLanguage) : input.versions
  const res = await tx
    .updateTable('marketing_email')
    .set({ versions: jsonb(versions), source_language: input.sourceLanguage, audiences: textArray(input.audiences), ...(lists ? { lists: jsonb(lists) } : {}), updated_at: new Date() })
    .where('id', '=', id)
    .where('status', '=', 'draft')
    .executeTakeFirst()
  if (!Number(res.numUpdatedRows)) throw createError({ statusCode: 409, statusMessage: 'Only drafts can be edited.' })
  return { ok: true }
}

// A new draft multi-site send owned by `userId`, for sites they can send from.
export async function marketingCreateParentDraft(tx: MarketingTx, userId: string, b: Record<string, unknown>) {
  const sites = await marketingRequireSites(userId, b.org_ids)
  const { languages } = await marketingSitesLanguages(sites.map(s => s.id))
  const input = marketingDraftInput(b, languages.map(l => l.code))
  const row = await tx
    .insertInto('marketing_parent')
    .values({
      owner_user_id: userId,
      versions: jsonb(input.versions),
      source_language: input.sourceLanguage,
      org_ids: uuidArray(sites.map(s => s.id)),
      audiences: textArray(input.audiences)
    })
    .returning('id')
    .executeTakeFirstOrThrow()
  return { id: row.id }
}

// Replaces a draft multi-site send's sites, versions and audiences.
export async function marketingUpdateParentDraft(tx: MarketingTx, userId: string, id: string | undefined, b: Record<string, unknown>) {
  if (!marketingIsUuid(id)) marketingNotFound()
  const sites = await marketingRequireSites(userId, b.org_ids)
  const { languages } = await marketingSitesLanguages(sites.map(s => s.id))
  const input = marketingDraftInput(b, languages.map(l => l.code))
  const res = await tx
    .updateTable('marketing_parent')
    .set({
      versions: jsonb(input.versions),
      source_language: input.sourceLanguage,
      org_ids: uuidArray(sites.map(s => s.id)),
      audiences: textArray(input.audiences),
      updated_at: new Date()
    })
    .where('id', '=', id)
    .where('owner_user_id', '=', userId)
    .where('status', '=', 'draft')
    .executeTakeFirst()
  if (!Number(res.numUpdatedRows)) throw createError({ statusCode: 409, statusMessage: 'Only drafts can be edited.' })
  return { ok: true }
}
