// What a site may call itself: its address, its name, and the name and local
// part its email is sent from. Each check returns why a value is refused, or null.
import { sql } from 'kysely'
import { RESERVED_SLUGS, slugError } from './config'
import type { Db, Tx } from './db/scope'
import { containsBlockedWord } from './moderation'

export const PLATFORM_NAME = 'Prayer.Tools'

function fold(value: string): string {
  return value.normalize('NFKD').toLowerCase().replace(/[^\p{L}\p{N}]/gu, '')
}

// The platform's name however it is cased, spaced, accented or punctuated.
export function isPlatformName(value: string): boolean {
  return fold(value) === fold(PLATFORM_NAME)
}

export type SiteSlugError = 'invalid' | 'reserved' | 'blocked'

export function siteSlugError(slug: string): SiteSlugError | null {
  return (slugError(slug) as 'invalid' | 'reserved' | null) ?? (containsBlockedWord(slug) ? 'blocked' : null)
}

export type SiteNameError = 'length' | 'control' | 'blocked' | 'platform'

export function siteNameError(name: string): SiteNameError | null {
  if (name.length < 2 || name.length > 80) return 'length'
  if (/\p{Cc}/u.test(name)) return 'control'
  if (containsBlockedWord(name)) return 'blocked'
  if (isPlatformName(name)) return 'platform'
  return null
}

// A From name without the characters that could end or reshape the header's display name.
export function cleanSenderName(value: string): string {
  return value.replace(/[\p{Cc}"\\<>]/gu, '').trim()
}

export type SenderLocalError = 'invalid' | 'reserved'

// The local part a site sends from. The names no site can have as its address
// are the platform's own senders and role mailboxes.
export function senderLocalError(local: string): SenderLocalError | null {
  if (!/^[a-z0-9][a-z0-9._-]{0,63}$/.test(local)) return 'invalid'
  return RESERVED_SLUGS.has(local) ? 'reserved' : null
}

// True when a site other than `exceptOrgId` sends its email from `local`.
// pt_site is under RLS, so `adminDb` is the BYPASSRLS connection; the lookup
// is read-only and answers yes or no.
export async function sendingAddressTaken(adminDb: Db, local: string, exceptOrgId: string | null = null): Promise<boolean> {
  let query = adminDb.selectFrom('pt_site').select('org_id').where(sql<boolean>`lower(email_identity->>'from_local') = ${local.toLowerCase()}`)
  if (exceptOrgId) query = query.where('org_id', '<>', exceptOrgId)
  return !!await query.limit(1).executeTakeFirst()
}

// True when `slug` is the address of an org other than `exceptOrgId`. `orgs` has no RLS.
export async function slugOfAnotherOrg(db: Db | Tx, slug: string, exceptOrgId: string): Promise<boolean> {
  return !!await db.selectFrom('orgs').select('id').where('slug', '=', slug).where('id', '<>', exceptOrgId).executeTakeFirst()
}
