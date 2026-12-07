// Sends intercessors who ask for News from Prayer.Tools, and champions, to the
// Gospel Ambition CRM (a Disciple.Tools site), as the WordPress campaigns did.
// The CRM adds Gospel Ambition News to anyone on Prayer.Tools News (list_23).
// Requests go from the worker's `go_crm` job; the CRM's address and its site
// link token live only in the worker's env.
import { createHash } from 'node:crypto'
import { addDays } from './dates'
import { contentTemplateKey, RAMADAN_START_DATES } from './setup'
import type { Db, Tx } from './db/scope'
import { enqueue } from './jobs'

export const GO_CRM_LISTS = {
  prayerToolsNews: 'list_23',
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

// The Ramadan year of a campaign whose content is Ramadan's; null for other
// campaigns. `year` is null when the dates don't place it.
export function ramadanOf(c: Parameters<typeof contentTemplateKey>[0]): { year: number | null } | null {
  if (contentTemplateKey(c) !== 'ramadan') return null
  const start = c.start_date
  if (!start) return { year: null }
  const end = c.end_date ?? start
  const d = RAMADAN_START_DATES.find(d => start <= addDays(d, 29) && end >= d)
  return { year: Number((d ?? start).slice(0, 4)) }
}

export interface GoCrmNewsJob {
  kind: 'news'
  email: string
  name: string | null
  source: string
  campaignName: string | null
  ramadan: boolean
  ramadanYear: number | null
}

export interface GoCrmChampionJob {
  kind: 'champion'
  userId: string
  orgId: string
  // Site creation sends the site's link; a Ramadan campaign adds the Ramadan champion lists.
  ramadan: boolean
  ramadanYear: number | null
}

export type GoCrmJob = GoCrmNewsJob | GoCrmChampionJob

export async function queueGoCrm(db: Db | Tx, job: GoCrmJob, opts: { orgId?: string | null, scheduledAt?: Date } = {}): Promise<void> {
  await enqueue(db, 'go_crm', { ...job }, { orgId: opts.orgId ?? null, scheduledAt: opts.scheduledAt, maxAttempts: 5 })
}

export interface GoCrmRequest {
  path: string
  query?: Record<string, string>
  body: Record<string, unknown>
}

// POST /wp-json/crm-email/create: subscribes the address to the lists.
export function newsRequest(job: GoCrmNewsJob): GoCrmRequest {
  const lists: string[] = [GO_CRM_LISTS.prayerToolsNews, GO_CRM_LISTS.campaignSubscriber]
  const tags: string[] = []
  if (job.ramadan) {
    lists.push(GO_CRM_LISTS.ramadanSubscriber)
    const year = job.ramadanYear ? GO_CRM_RAMADAN_YEAR_LISTS[job.ramadanYear] : undefined
    if (year) lists.push(year.subscriber)
    tags.push('p4m_ramadan_subscriber')
  }
  return {
    path: '/wp-json/crm-email/create',
    body: {
      email: job.email,
      name: job.name ?? '',
      source: job.source,
      lists,
      ...(tags.length ? { tags } : {}),
      ...(job.campaignName ? { named_tags: { p4m_campaign_name: job.campaignName } } : {})
    }
  }
}

// POST /wp-json/dt-campaign/v1/contact/import: the champion's contact, tagged
// for the CRM's champion lists.
export function championRequest(job: GoCrmChampionJob, person: { email: string, name: string | null }, siteUrl: string | null): GoCrmRequest {
  const tags: string[] = []
  const steps: string[] = []
  if (siteUrl) {
    tags.push(`add_to_mailing_${GO_CRM_LISTS.campaignCreator}`)
    steps.push('P4M Campaign Creator')
  }
  if (job.ramadan) {
    tags.push(`add_to_mailing_${GO_CRM_LISTS.ramadanChampion}`)
    const year = job.ramadanYear ? GO_CRM_RAMADAN_YEAR_LISTS[job.ramadanYear] : undefined
    if (year) tags.push(`add_to_mailing_${year.champion}`)
    if (job.ramadanYear) tags.push(`Ramadan ${job.ramadanYear} Champion`)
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
