import { sql, type Transaction } from 'kysely'
import type { Database } from '#core/server/database/schema'
import type { TenantContext } from '#tenant/server'
import { db } from '#core/server/utils/database'
import { slugError, slugify } from '@prayertools/shared/config'
import { containsBlockedWord } from '@prayertools/shared/moderation'
import { PLATFORM_NAME, sendingAddressTaken, siteNameError, siteSlugError, slugOfAnotherOrg, type SiteNameError, type SiteSlugError } from '@prayertools/shared/site-names'
import { isLanguage, isUiLanguage, LANGUAGES } from '@prayertools/shared/languages'
import { isValidTimezone } from '@prayertools/shared/dates'
import { ensureSystemUser } from '@prayertools/shared/crm'
import { accountById, tagChampion } from '@prayertools/shared/accounts'
import { withOrg } from '@prayertools/shared/db/scope'
import { jsonb, pgArray } from '@prayertools/shared/db/json'
import { forwardEvent } from '@prayertools/shared/statinator'
import { enableSiteApps, setStaffOrgApps, settingsOverrides } from '@prayertools/shared/site'
import { randomToken } from '@prayertools/shared/tokens'
import { previewKey } from '@prayertools/shared/links'
import { randomBrandColor } from '@prayertools/shared/colors'
import { queueGoCrm } from '@prayertools/shared/go-crm'

export const PT_STAFF_SLUG = 'staff'

export interface CreateSiteInput {
  name: string
  slug: string
  languages?: string[]
  default_language?: string
  timezone?: string
}

const DEFAULT_LANGUAGE_ERROR = 'The default language must be one the public site is translated into.'

// A new site's default when none is given: its first interface-translated language.
function firstDefaultLanguage(languages: string[]): string {
  return languages.find(isUiLanguage) ?? languages[0] ?? 'en'
}

const SLUG_ERRORS: Record<SiteSlugError, string> = {
  invalid: 'Use 3–40 lowercase letters, digits and single hyphens.',
  reserved: 'This address is reserved.',
  blocked: 'Please choose another address.'
}

const NAME_ERRORS: Record<SiteNameError, string> = {
  length: 'Name must be 2–80 characters.',
  control: 'The name has characters that can\'t be used.',
  blocked: 'Please choose another name.',
  platform: `A site can't be named ${PLATFORM_NAME}.`
}

// Why an address or a name can't be a site's, as the message shown; null when it can.
export function ptSlugError(slug: string): string | null {
  const error = siteSlugError(slug)
  return error && SLUG_ERRORS[error]
}

export function ptSiteNameError(name: string): string | null {
  const error = siteNameError(name)
  return error && NAME_ERRORS[error]
}

export function ptValidateSiteInput(input: CreateSiteInput): Record<string, string> {
  const errors: Record<string, string> = {}
  const nameError = ptSiteNameError((input.name ?? '').trim())
  if (nameError) errors.name = nameError
  const slugErr = ptSlugError(input.slug ?? '')
  if (slugErr) errors.slug = slugErr
  const langs = input.languages ?? ['en']
  if (!langs.length || langs.some(l => !isLanguage(l))) errors.languages = 'Choose at least one language.'
  if (input.default_language && !langs.includes(input.default_language)) errors.default_language = 'The default language must be one of the site languages.'
  else if (!isUiLanguage(input.default_language ?? firstDefaultLanguage(langs))) errors.default_language = DEFAULT_LANGUAGE_ERROR
  if (input.timezone && !isValidTimezone(input.timezone)) errors.timezone = 'Unknown timezone.'
  return errors
}

// An address is taken when an org has it or a site other than `exceptOrgId` sends its email from it.
export async function ptSlugTaken(slug: string, exceptOrgId: string | null = null): Promise<boolean> {
  const row = await db.selectFrom('orgs').select('id').where('slug', '=', slug).executeTakeFirst()
  return !!row || await ptSendingAddressTaken(slug, exceptOrgId)
}

export type PtSlugCheck = { slug: string, available: boolean, reason?: string, suggestion?: string }

// Whether `slug` is free for a new site, or for `exceptOrgId` to move to, with a numbered suggestion when taken.
export async function ptSlugCheck(slug: string, exceptOrgId: string | null = null): Promise<PtSlugCheck> {
  const err = slugError(slug) ?? (containsBlockedWord(slug) ? 'blocked' : null)
  if (err) return { slug, available: false, reason: err }
  if (!(await ptSlugTaken(slug, exceptOrgId))) return { slug, available: true }
  for (let i = 2; i < 50; i++) {
    const candidate = `${slug.slice(0, 36)}-${i}`
    if (!(await ptSlugTaken(candidate, exceptOrgId))) return { slug, available: false, reason: 'taken', suggestion: candidate }
  }
  return { slug, available: false, reason: 'taken' }
}

// People the site has emailed links to its address: confirmed signups not since deleted, and
// confirmed "notify me when it runs again" requests. While there are any, the address can't change.
export async function ptAddressLock(tx: Transaction<Database>): Promise<{ signups: number, notifyRequests: number }> {
  const t = ptTx(tx)
  const [s, n] = await Promise.all([
    t.selectFrom('pt_subscription')
      .where('anonymized_at', 'is', null)
      .where(eb => eb.or([eb('verified_at', 'is not', null), eb('delivery', '=', 'app')]))
      .select(eb => eb.fn.countAll<string>().as('n'))
      .executeTakeFirst(),
    t.selectFrom('pt_notify_request')
      .where('confirmed_at', 'is not', null)
      .select(eb => eb.fn.countAll<string>().as('n'))
      .executeTakeFirst()
  ])
  return { signups: Number(s?.n ?? 0), notifyRequests: Number(n?.n ?? 0) }
}

// True when a site other than `exceptOrgId` sends its email from `local`. Sites
// can't see each other under RLS, so this lookup uses the BYPASSRLS connection.
export async function ptSendingAddressTaken(local: string, exceptOrgId: string | null = null): Promise<boolean> {
  return await sendingAddressTaken(ptAdminDb(), local, exceptOrgId)
}

// An unused address for a new site: the name's slug, numbered when taken, or a
// random one when the name gives no usable slug.
export async function ptFreeSlug(name: string): Promise<string> {
  const base = slugify(name)
  if (!slugError(base) && !containsBlockedWord(base)) {
    if (!(await ptSlugTaken(base))) return base
    const stem = base.slice(0, 36).replace(/-+$/, '')
    for (let i = 2; i < 50; i++) {
      if (!(await ptSlugTaken(`${stem}-${i}`))) return `${stem}-${i}`
    }
  }
  return `site-${crypto.randomUUID().slice(0, 8)}`
}

// Creates the org (the site), the owner's membership, the site's apps, and the
// pt_site row — one transaction.
export async function ptCreateSite(userId: string, input: CreateSiteInput): Promise<{ id: string, slug: string, name: string }> {
  await ensureSystemUser(db as never)
  const orgId = crypto.randomUUID()
  const membershipId = crypto.randomUUID()
  const now = new Date().toISOString()
  const languages = input.languages?.length ? input.languages : ['en']
  try {
    await db.transaction().execute(async (tx) => {
      await tx.insertInto('orgs').values({ id: orgId, slug: input.slug, name: input.name.trim(), created_at: now, updated_at: now }).execute()
      await tx.insertInto('memberships').values({ id: membershipId, user_id: userId, org_id: orgId, roles: ['admin'], created_at: now, updated_at: now }).execute()
      await enableSiteApps(tx as never, orgId)
      await sql`select set_config('app.current_org', ${orgId}, true)`.execute(tx)
      await tx.insertInto('pt_site').values({
        org_id: orgId,
        languages: pgArray(languages),
        default_language: input.default_language ?? firstDefaultLanguage(languages),
        timezone: input.timezone ?? 'UTC',
        branding: jsonb({ color: randomBrandColor() }),
        onboarding: jsonb({ step: 'setup' })
      } as never).execute()
    })
  } catch (err: unknown) {
    if ((err as { code?: string })?.code === '23505') throw createError({ statusCode: 409, statusMessage: 'That address is already taken.' })
    throw err
  }

  const nitro = useNitroApp()
  const hook = async (name: string, payload: unknown) => {
    try {
      await (nitro.hooks.callHook as (n: string, p: unknown) => Promise<void>)(name, payload)
    } catch (err) {
      console.warn(`[hook ${name}]`, err)
    }
  }
  await hook('org.created', { orgId, slug: input.slug, createdByUserId: userId })
  await hook('membership.created', { membershipId, userId, orgId, roles: ['admin'], createdByUserId: userId })
  const seeded = await db.selectFrom('org_apps').select('app_id').where('org_id', '=', orgId).execute()
  for (const a of seeded) await hook('app.enabled', { orgId, appId: a.app_id })

  ptAddChampionToStaffCrm(userId).catch(err => console.warn('[pt] staff CRM', err))
  queueGoCrm(db as never, { kind: 'champion', orgId, campaignId: null }, { orgId }).catch(err => console.warn('[pt] Gospel Ambition CRM', err))
  forwardEvent({ event_type: 'campaign_created', hostname: null, metadata: { site_id: orgId, site_slug: input.slug } }).catch(() => {})
  return { id: orgId, slug: input.slug, name: input.name.trim() }
}

export async function ptStaffOrgId(): Promise<string> {
  const existing = await db.selectFrom('orgs').select('id').where('slug', '=', PT_STAFF_SLUG).executeTakeFirst()
  if (existing) return existing.id
  const now = new Date().toISOString()
  await db.insertInto('orgs').values({ id: crypto.randomUUID(), slug: PT_STAFF_SLUG, name: 'Prayer.Tools', created_at: now, updated_at: now })
    .onConflict(oc => oc.column('slug').doNothing()).execute()
  const row = await db.selectFrom('orgs').select('id').where('slug', '=', PT_STAFF_SLUG).executeTakeFirstOrThrow()
  await setStaffOrgApps(db as never, row.id)
  return row.id
}

// Champions are contacts in the staff org's CRM, tagged for platform mailings.
export async function ptAddChampionToStaffCrm(userId: string): Promise<void> {
  const account = await accountById(db as never, userId)
  if (!account?.email) return
  const email = account.email
  const staffOrgId = await ptStaffOrgId()
  await withOrg(db as never, staffOrgId, tx => tagChampion(tx, { ...account, email }, 'site creation'))
}

export const PT_LANGUAGE_OPTIONS = LANGUAGES.map(l => ({ value: l.code, label: `${l.name} — ${l.native}` }))

// Applies the fields present in `b` to the site. The sending identity also
// needs pt.site.manage.
export async function ptUpdateSite(tx: Transaction<Database>, ctx: TenantContext, b: Record<string, unknown>) {
  const site = await ptSite(tx)
  const patch: Record<string, unknown> = {}

  if (typeof b.name === 'string') {
    const name = b.name.trim()
    const nameError = ptSiteNameError(name)
    if (nameError) ptBadRequest(nameError)
    await tx.updateTable('orgs').set({ name, updated_at: new Date().toISOString() }).where('id', '=', ctx.orgId).execute()
    await tx.updateTable('pt_directory_entry').set({ name }).where('org_id', '=', ctx.orgId).execute()
  }
  if ('timezone' in b) {
    if (!isValidTimezone(b.timezone)) ptBadRequest('Unknown timezone.')
    patch.timezone = b.timezone
  }
  if ('languages' in b || 'default_language' in b) {
    const languages = Array.isArray(b.languages) ? [...new Set(b.languages as string[])] : site.languages
    const def = typeof b.default_language === 'string' ? b.default_language : site.default_language
    if (!languages.length || languages.some(l => !isLanguage(l))) ptBadRequest('Choose at least one language.')
    if (!languages.includes(def)) ptBadRequest('The default language must be one of the site languages.')
    if (def !== site.default_language && !isUiLanguage(def)) ptBadRequest(DEFAULT_LANGUAGE_ERROR)
    patch.languages = pgArray(languages)
    patch.default_language = def
    if (Array.isArray(b.languages)) await tx.updateTable('pt_directory_entry').set({ languages: pgArray(languages) } as never).where('org_id', '=', ctx.orgId).execute()
  }
  if ('branding' in b) patch.branding = jsonb(ptBranding(b.branding))
  if ('email_identity' in b) {
    ptNeed(ctx, 'pt.site.manage')
    const identity = ptIdentity(b.email_identity)
    if (identity.from_local && (await slugOfAnotherOrg(ptTx(tx), identity.from_local, ctx.orgId) || await ptSendingAddressTaken(identity.from_local, ctx.orgId))) ptBadRequest('This sending address is another site\'s.')
    patch.email_identity = jsonb(identity)
  }
  if ('settings' in b && b.settings && typeof b.settings === 'object') {
    patch.settings = jsonb(settingsOverrides({ ...(site.settings as Record<string, unknown>), ...(b.settings as Record<string, unknown>) }))
  }
  if ('onboarding' in b && b.onboarding && typeof b.onboarding === 'object') {
    const o = b.onboarding as Record<string, unknown>
    patch.onboarding = jsonb({ step: typeof o.step === 'string' ? o.step.slice(0, 80) : undefined, completed: o.completed === true })
  }
  if (Object.keys(patch).length) {
    await tx.updateTable('pt_site').set({ ...patch, updated_at: new Date() } as never).where('org_id', '=', ctx.orgId).execute()
  }
  return { ok: true }
}

// The site's preview key (`previewKey`). The first call gives the site its
// preview nonce; later calls return the same key, so shared links keep working.
export async function ptPreviewKey(tx: Transaction<Database>, ctx: Pick<TenantContext, 'orgId'>): Promise<string> {
  const row = await tx.selectFrom('pt_site').select('preview_token_hash').where('org_id', '=', ctx.orgId).executeTakeFirst()
  let nonce = row?.preview_token_hash
  if (!nonce) {
    nonce = randomToken(24)
    await tx.updateTable('pt_site').set({ preview_token_hash: nonce }).where('org_id', '=', ctx.orgId).execute()
  }
  return previewKey(ctx.orgId, nonce)
}
