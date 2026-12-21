// Personal links in emails. Manage, unsubscribe, leave-campaign and personal
// prayer-content links carry a token signed with the platform secret, scoped to one
// subscription on one site. Nothing about them is stored, so champions and
// operators can't read one; bumping the subscription's `manage_version`
// rotates every manage link at once. Manage tokens expire, with a "send me a
// fresh link" fallback on the page.
import { platformConfig, platformOrigin } from './config'
import { createHmac, timingSafeEqual } from 'node:crypto'
import { signJson, verifySignedJson } from './tokens'

export const MANAGE_TOKEN_DAYS = 400

interface LinkPayload {
  t: 'm' | 'u' | 'c' | 'l' | 'x' | 'y'
  s: string
  o: string
  k?: string
  v?: number
  d?: number
}

function secret(): string {
  return platformConfig().secret
}

function nowDay(): number {
  return Math.floor(Date.now() / 86_400_000)
}

export function manageToken(orgId: string, subscriptionId: string, version: number): string {
  return signJson({ t: 'm', s: subscriptionId, o: orgId, v: version, d: nowDay() } satisfies LinkPayload, secret())
}

export function unsubscribeToken(orgId: string, subscriptionId: string): string {
  return signJson({ t: 'u', s: subscriptionId, o: orgId } satisfies LinkPayload, secret())
}

// Leaves one campaign of the subscription: the link in reminder emails.
export function leaveToken(orgId: string, subscriptionId: string, campaignId: string): string {
  return signJson({ t: 'l', s: subscriptionId, o: orgId, k: campaignId } satisfies LinkPayload, secret())
}

// Stops the email series of a subscription: the link in intercessor series emails.
export function seriesStopToken(orgId: string, subscriptionId: string): string {
  return signJson({ t: 'x', s: subscriptionId, o: orgId } satisfies LinkPayload, secret())
}

// Stops a champion's email series, held in the staff org; `s` is the account.
export function championSeriesStopToken(staffOrgId: string, userId: string): string {
  return signJson({ t: 'y', s: userId, o: staffOrgId } satisfies LinkPayload, secret())
}

// Identifies the person on prayer-content pages opened from a reminder, so
// praying from those links counts as activity. Carried in the URL fragment,
// which never reaches the server or the cache. Kept short for reminder texts:
// `<subscription id>.<signature>`, base64url; the site is signed but not carried.
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i

function personalSignature(orgId: string, id: Buffer): Buffer {
  return createHmac('sha256', secret()).update(`p:${orgId}:`).update(id).digest().subarray(0, 16)
}

export function personalToken(orgId: string, subscriptionId: string): string {
  if (!UUID_RE.test(subscriptionId)) throw new Error('personal token needs a subscription uuid')
  const id = Buffer.from(subscriptionId.replace(/-/g, ''), 'hex')
  return `${id.toString('base64url')}.${personalSignature(orgId, id).toString('base64url')}`
}

// The subscription a personal token names on this site, or null.
export function parsePersonalToken(token: string | null | undefined, orgId: string): string | null {
  const [idPart, sigPart, extra] = (token ?? '').split('.')
  if (!idPart || !sigPart || extra !== undefined) return null
  const id = Buffer.from(idPart, 'base64url')
  const sig = Buffer.from(sigPart, 'base64url')
  if (id.length !== 16 || sig.length !== 16 || !timingSafeEqual(sig, personalSignature(orgId, id))) return null
  const hex = id.toString('hex')
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`
}

// Manage-session cookie value, set after a manage token is exchanged.
export function manageCookie(orgId: string, subscriptionId: string, version: number): string {
  return signJson({ t: 'c', s: subscriptionId, o: orgId, v: version, d: nowDay() } satisfies LinkPayload, secret())
}

export interface ParsedLink {
  subscriptionId: string
  orgId: string
  version?: number
  expired?: boolean
  campaignId?: string
}

export function parseLink(token: string | null | undefined, kind: LinkPayload['t']): ParsedLink | null {
  const p = verifySignedJson<LinkPayload>(token, secret())
  if (!p || p.t !== kind || typeof p.s !== 'string' || typeof p.o !== 'string') return null
  if (kind === 'l' && typeof p.k !== 'string') return null
  const expired = (kind === 'm' || kind === 'c') && typeof p.d === 'number' && nowDay() - p.d > MANAGE_TOKEN_DAYS
  return { subscriptionId: p.s, orgId: p.o, version: p.v, expired, ...(kind === 'l' ? { campaignId: p.k } : {}) }
}

// URL builders on a site's canonical address.
export function manageUrl(siteUrl: string, orgId: string, subscriptionId: string, version: number): string {
  return `${siteUrl}/m/${manageToken(orgId, subscriptionId, version)}`
}

export function unsubscribeUrl(siteUrl: string, orgId: string, subscriptionId: string): string {
  return `${siteUrl}/u/${unsubscribeToken(orgId, subscriptionId)}`
}

export function leaveUrl(siteUrl: string, orgId: string, subscriptionId: string, campaignId: string): string {
  return `${siteUrl}/l/${leaveToken(orgId, subscriptionId, campaignId)}`
}

export function seriesStopUrl(siteUrl: string, orgId: string, subscriptionId: string): string {
  return `${siteUrl}/x/${seriesStopToken(orgId, subscriptionId)}`
}

export function championSeriesStopUrl(staffOrgId: string, userId: string): string {
  return `${platformOrigin()}/my/series/${championSeriesStopToken(staffOrgId, userId)}`
}

export function prayUrl(siteUrl: string, campaignSlug: string | null, day: number | null, lang: string | null, orgId?: string, subscriptionId?: string): string {
  const path = day ? `/pray/${day}` : '/pray'
  const prefix = `${lang ? `/${lang}` : ''}${campaignSlug ? `/${campaignSlug}` : ''}`
  const fragment = orgId && subscriptionId ? `#p=${personalToken(orgId, subscriptionId)}` : ''
  return `${siteUrl}${prefix}${path}${fragment}`
}

// The admin landing-page editor frames the site with this token, which lets
// it render unsaved changes (and draft sites) for one site for a few hours.
export const EDITOR_TOKEN_HOURS = 8

export function editorToken(orgId: string): string {
  return signJson({ t: 'e', o: orgId, x: Math.floor(Date.now() / 1000) + EDITOR_TOKEN_HOURS * 3600 }, secret())
}

export function editorTokenOrg(token: string | null | undefined): string | null {
  const p = verifySignedJson<{ t: string, o: string, x: number }>(token, secret())
  if (!p || p.t !== 'e' || typeof p.o !== 'string' || typeof p.x !== 'number' || p.x < Date.now() / 1000) return null
  return p.o
}

// A draft site's preview key, shared as `?preview=<key>` and kept in the
// preview cookie: a signature of the site and its preview nonce
// (`pt_site.preview_token_hash`), neither carried. A new nonce ends every key made from the old one.
function previewSignature(orgId: string, nonce: string): Buffer {
  return createHmac('sha256', secret()).update(`preview:${orgId}:${nonce}`).digest().subarray(0, 16)
}

export function previewKey(orgId: string, nonce: string): string {
  return previewSignature(orgId, nonce).toString('base64url')
}

export function previewKeyMatches(key: string | null | undefined, orgId: string, nonce: string | null | undefined): boolean {
  if (!key || !nonce) return false
  const sig = Buffer.from(key, 'base64url')
  return sig.length === 16 && timingSafeEqual(sig, previewSignature(orgId, nonce))
}
