// Keeps the Gospel Ambition CRM (a Disciple.Tools site) in step with News from
// Prayer.Tools and Gospel Ambition News, and sends it champions. Requests go
// from the worker's `go_crm` job, whose payload holds ids, plus an
// unsubscribe's address until the job ends; the CRM's address and its site
// link token live only in the worker's env. The CRM tells
// the admin app about changes made there (`verifyGoCrmSignature`).
import { createHash, createHmac, timingSafeEqual } from 'node:crypto'
import { addDays } from './dates'
import { RAMADAN_START_DATES } from './setup'
import type { Db, Tx } from './db/scope'
import { enqueue } from './jobs'

export const GO_CRM_LISTS = {
  prayerToolsNews: 'list_23',
  goNews: 'list_22',
  campaignSubscriber: 'list_29',
  ramadanSubscriber: 'list_31',
  campaignCreator: 'list_27',
  ramadanChampion: 'list_30'
} as const

// The CRM's per-year Ramadan lists. A year without an entry gets only the
// lists above.
export const GO_CRM_RAMADAN_YEAR_LISTS: Record<number, { subscriber: string, champion: string }> = {
  2026: { subscriber: 'list_43', champion: 'list_44' },
  2027: { subscriber: 'list_54', champion: 'list_55' }
}

// The CRM list each news consent purpose stands for.
export const GO_CRM_PURPOSE_LISTS: Record<string, string> = {
  platform_news: GO_CRM_LISTS.prayerToolsNews,
  go_news: GO_CRM_LISTS.goNews
}

// The consent source of changes the CRM reports; these are never sent back to it.
export const GO_CRM_SOURCE = 'Gospel Ambition CRM'

// Marks requests from prayer.tools, so the CRM doesn't report their changes back.
const ORIGIN = 'prayer.tools'

export interface GoCrmConfig {
  url: string
  token: string
  // This side of the site link, as the CRM's link names it (prayer.tools).
  site: string
}

export function goCrmConfig(env: Record<string, string | undefined> = process.env): GoCrmConfig | null {
  const url = env.PT_GO_CRM_URL?.trim().replace(/\/+$/, '')
  const token = env.PT_GO_CRM_TOKEN?.trim()
  const site = env.PT_GO_CRM_SITE?.trim()
  return url && token && site ? { url, token, site } : null
}

const md5 = (s: string) => createHash('md5').update(s).digest('hex')

// Disciple.Tools site-link bearer token: md5(md5(token . site1 . site2) . UTC 'Y-m-dH').
// The CRM accepts the previous, current and next hour.
export function goCrmTransferToken(cfg: GoCrmConfig, now: Date): string {
  const hour = now.toISOString().slice(0, 13).replace('T', '')
  return md5(md5(cfg.token + new URL(cfg.url).host + cfg.site) + hour)
}

export interface RamadanCampaign {
  template_key: string | null
  start_date: string | null
  end_date: string | null
}

// The Ramadan a campaign made from the Ramadan template covers: the one its
// dates overlap, else the next on or after its start. Null for other templates;
// `year` is null without a start date.
export function ramadanOf(c: RamadanCampaign): { year: number | null } | null {
  if (c.template_key !== 'ramadan') return null
  const start = c.start_date
  if (!start) return { year: null }
  const end = c.end_date ?? start
  const d = RAMADAN_START_DATES.find(d => start <= addDays(d, 29) && end >= d)
    ?? RAMADAN_START_DATES.find(d => d >= start)
  return { year: Number((d ?? start).slice(0, 4)) }
}

// The signup box's opt-in: the staff org's contact and the address it opted in
// with (both in the job's org), and the campaign it was asked for in, with its site.
export interface GoCrmNewsJob {
  kind: 'news'
  contactId: string
  channelId: string
  campaignId: string | null
  campaignOrgId: string | null
}

// Champions: the site's owner, and for a Ramadan campaign also the member who
// created it. Without a campaign it is the new site; with one, the site's
// Ramadan campaign.
export interface GoCrmChampionJob {
  kind: 'champion'
  orgId: string
  campaignId: string | null
  creatorId?: string | null
}

// News lists turned on or off for an address in the job's org, outside signup
// (My prayer, unsubscribe links, email changes). An unsubscribe also carries
// `email`, since the address may be gone by the time the worker runs; the
// worker clears it when the job ends.
export interface GoCrmListJob {
  kind: 'subscribe' | 'unsubscribe'
  channelId: string
  contactId: string | null
  lists: string[]
  email?: string
}

export type GoCrmJob = GoCrmNewsJob | GoCrmChampionJob | GoCrmListJob

export async function queueGoCrm(db: Db | Tx, job: GoCrmJob, opts: { orgId?: string | null, scheduledAt?: Date } = {}): Promise<void> {
  await enqueue(db, 'go_crm', { ...job }, { orgId: opts.orgId ?? null, scheduledAt: opts.scheduledAt, maxAttempts: 5 })
}

export interface GoCrmPerson {
  email: string
  name: string | null
}

export interface GoCrmRequest {
  path: string
  query?: Record<string, string>
  body: Record<string, unknown>
}

// POST /wp-json/crm-email/create: subscribes the address to both news lists,
// which the signup box names, and the campaign lists.
export function newsRequest(person: GoCrmPerson, campaign: { name: string, ramadan: { year: number | null } | null } | null): GoCrmRequest {
  const lists: string[] = [GO_CRM_LISTS.prayerToolsNews, GO_CRM_LISTS.goNews, GO_CRM_LISTS.campaignSubscriber]
  const tags: string[] = []
  if (campaign?.ramadan) {
    lists.push(GO_CRM_LISTS.ramadanSubscriber)
    const year = campaign.ramadan.year ? GO_CRM_RAMADAN_YEAR_LISTS[campaign.ramadan.year] : undefined
    if (year) lists.push(year.subscriber)
    tags.push('p4m_ramadan_subscriber')
  }
  return {
    path: '/wp-json/crm-email/create',
    body: {
      email: person.email,
      name: person.name ?? '',
      source: 'p4m_campaign_signup',
      lists,
      exact_lists: true,
      origin: ORIGIN,
      ...(tags.length ? { tags } : {}),
      ...(campaign ? { named_tags: { p4m_campaign_name: campaign.name } } : {})
    }
  }
}

// POST /wp-json/crm-email/create with only the given lists.
export function subscribeRequest(person: GoCrmPerson, lists: string[]): GoCrmRequest {
  return {
    path: '/wp-json/crm-email/create',
    body: { email: person.email, name: person.name ?? '', source: 'p4m_campaign_signup', lists, exact_lists: true, origin: ORIGIN }
  }
}

// POST /wp-json/crm-email/unsubscribe.
export function unsubscribeRequest(email: string, lists: string[]): GoCrmRequest {
  return { path: '/wp-json/crm-email/unsubscribe', body: { email, lists, source: ORIGIN, origin: ORIGIN } }
}

export type GoCrmListState = 'subscribed' | 'unsubscribed' | null

export interface GoCrmStatus {
  email: string
  lists: Record<string, GoCrmListState>
  unsubscribed_from_all: boolean
}

// POST /wp-json/crm-email/status: the news lists of the addresses the CRM knows.
export function statusRequest(emails: string[]): GoCrmRequest {
  return { path: '/wp-json/crm-email/status', body: { emails, lists: Object.values(GO_CRM_PURPOSE_LISTS) } }
}

// POST /wp-json/dt-campaign/v1/contact/import: the champion's contact, tagged
// for the CRM's champion lists. A new site sends its link; a Ramadan campaign
// sends the Ramadan champion tags.
export function championRequest(person: GoCrmPerson, siteUrl: string | null, ramadan: { year: number | null } | null): GoCrmRequest {
  const tags: string[] = []
  const steps: string[] = []
  if (siteUrl) {
    tags.push(`add_to_mailing_${GO_CRM_LISTS.campaignCreator}`)
    steps.push('P4M Campaign Creator')
  }
  if (ramadan) {
    tags.push(`add_to_mailing_${GO_CRM_LISTS.ramadanChampion}`)
    const year = ramadan.year ? GO_CRM_RAMADAN_YEAR_LISTS[ramadan.year] : undefined
    if (year) tags.push(`add_to_mailing_${year.champion}`)
    if (ramadan.year) tags.push(`Ramadan ${ramadan.year} Champion`)
  }
  return {
    path: '/wp-json/dt-campaign/v1/contact/import',
    query: { email: person.email },
    body: {
      user_info: { name: person.name ?? '', email: person.email },
      source: 'p4m_campaign_create',
      ...(siteUrl ? { instance_links: siteUrl } : {}),
      tags: { values: tags.map(value => ({ value })) },
      ...(steps.length ? { steps_taken: { values: steps.map(value => ({ value })) } } : {})
    }
  }
}

export async function sendGoCrm(cfg: GoCrmConfig, req: GoCrmRequest, now: Date, fetchImpl: typeof fetch = fetch): Promise<Response> {
  const url = new URL(cfg.url + req.path)
  for (const [k, v] of Object.entries(req.query ?? {})) url.searchParams.set(k, v)
  return await fetchImpl(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${goCrmTransferToken(cfg, now)}` },
    body: JSON.stringify(req.body),
    signal: AbortSignal.timeout(20_000)
  })
}

// The CRM signs what it reports with HMAC-SHA256 of `<timestamp>.<body>` and
// the shared secret, sent as `X-GO-CRM-Timestamp` and `X-GO-CRM-Signature`.
export function goCrmSignature(secret: string, timestamp: string, body: string): string {
  return createHmac('sha256', secret).update(`${timestamp}.${body}`).digest('hex')
}

export function verifyGoCrmSignature(secret: string, timestamp: string | undefined, signature: string | undefined, body: string, now: Date, maxSkewSeconds = 300): boolean {
  if (!secret || !timestamp || !signature || !/^\d+$/.test(timestamp)) return false
  if (Math.abs(now.getTime() / 1000 - Number(timestamp)) > maxSkewSeconds) return false
  const expected = Buffer.from(goCrmSignature(secret, timestamp, body), 'hex')
  const given = Buffer.from(signature, 'hex')
  return given.length === expected.length && timingSafeEqual(given, expected)
}
