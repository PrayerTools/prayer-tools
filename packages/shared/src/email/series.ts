// Email series: short runs of teaching emails sent after someone joins a
// campaign (intercessors, from the site) or creates one (champions, from
// Prayer.Tools). The series, their emails and when each goes out live here;
// the text is in i18n/email-series.ts.
import { addDays, daysBetween, zonedInstant } from '../dates'
import { platformOrigin } from '../config'
import { escapeHtml } from '../tiptap'
import { button, footerText, layout, paragraph, type FooterLinks, type Rendered, type SiteMailContext } from './templates'
import { seriesText, seriesCommon } from '../i18n/email-series'
import { PURPOSE_CHAMPION_SERIES, PURPOSE_INTERCESSOR_SERIES } from '../crm'
import type { Goal } from '../db/schema'

export const SERIES_KEYS = ['ramadan-intercessor', 'general-intercessor', 'ramadan-champion', 'general-champion'] as const
export type SeriesKey = typeof SERIES_KEYS[number]
export type SeriesAudience = 'intercessor' | 'champion'

// When an email is planned: days after the person joined (or created the
// campaign), or days before or after the campaign's start or end date.
export type SeriesAnchor = 'joined' | 'start' | 'end'

export interface SeriesEmail {
  // Permanent: a person never gets the same id twice within its repeat rule.
  id: string
  anchor: SeriesAnchor
  days: number
  // Days after joining, used when the campaign has no date for `anchor`
  // (start-anytime or ongoing campaigns); without it the email is skipped there.
  otherwise?: number
  // Skipped by anyone who joins on or after the campaign's start date.
  leadUpOnly?: boolean
  // Skipped unless the person joins more than this many days before the campaign starts.
  moreThanDaysAhead?: number
}

export interface SeriesDef {
  key: SeriesKey
  audience: SeriesAudience
  // Ramadan emails repeat once per Ramadan year; the others go to a person once.
  ramadan: boolean
  emails: SeriesEmail[]
}

export const SERIES: Record<SeriesKey, SeriesDef> = {
  'ramadan-intercessor': {
    key: 'ramadan-intercessor',
    audience: 'intercessor',
    ramadan: true,
    emails: [
      { id: 'ramadan-i.why', anchor: 'start', days: -21 },
      { id: 'ramadan-i.expect', anchor: 'start', days: -10 },
      { id: 'ramadan-i.invite', anchor: 'start', days: -5 },
      { id: 'ramadan-i.ready', anchor: 'start', days: -2, leadUpOnly: true },
      { id: 'ramadan-i.together', anchor: 'start', days: 5 },
      { id: 'ramadan-i.beyond', anchor: 'end', days: 2 }
    ]
  },
  'general-intercessor': {
    key: 'general-intercessor',
    audience: 'intercessor',
    ramadan: false,
    emails: [
      { id: 'general-i.why', anchor: 'start', days: -14, otherwise: 1 },
      { id: 'general-i.expect', anchor: 'start', days: -7, otherwise: 3 },
      { id: 'general-i.invite', anchor: 'start', days: -4, otherwise: 7 },
      { id: 'general-i.together', anchor: 'start', days: 2, otherwise: 12 },
      { id: 'general-i.deeper', anchor: 'end', days: 1, otherwise: 21 }
    ]
  },
  'ramadan-champion': {
    key: 'ramadan-champion',
    audience: 'champion',
    ramadan: true,
    emails: [
      { id: 'ramadan-c.welcome', anchor: 'joined', days: 0 },
      { id: 'ramadan-c.mobilize', anchor: 'joined', days: 3, leadUpOnly: true },
      { id: 'ramadan-c.team', anchor: 'joined', days: 7 },
      { id: 'ramadan-c.multiply', anchor: 'start', days: -35, moreThanDaysAhead: 14 },
      { id: 'ramadan-c.gaps', anchor: 'start', days: -7, leadUpOnly: true },
      { id: 'ramadan-c.keep-going', anchor: 'end', days: -7 },
      { id: 'ramadan-c.beyond', anchor: 'end', days: 1 }
    ]
  },
  'general-champion': {
    key: 'general-champion',
    audience: 'champion',
    ramadan: false,
    emails: [
      { id: 'general-c.welcome', anchor: 'joined', days: 0 },
      { id: 'general-c.mobilize', anchor: 'joined', days: 3 },
      { id: 'general-c.team', anchor: 'joined', days: 7 },
      { id: 'general-c.anticipate', anchor: 'end', days: -7, otherwise: 18 },
      { id: 'general-c.multiply', anchor: 'end', days: 1, otherwise: 28 }
    ]
  }
}

export function isSeriesKey(key: unknown): key is SeriesKey {
  return typeof key === 'string' && (SERIES_KEYS as readonly string[]).includes(key)
}

export function seriesFor(audience: SeriesAudience, ramadan: boolean): SeriesDef {
  return SERIES[`${ramadan ? 'ramadan' : 'general'}-${audience}`]
}

export function seriesEmail(id: string): { def: SeriesDef, email: SeriesEmail } | null {
  for (const def of Object.values(SERIES)) {
    const email = def.emails.find(e => e.id === id)
    if (email) return { def, email }
  }
  return null
}

// The repeat rule's key: a Ramadan series' year, '' for the others.
export function seriesPeriod(def: SeriesDef, ramadanYear: number | null): string {
  return def.ramadan ? String(ramadanYear ?? 0) : ''
}

// Series emails go out at this local time.
export const SERIES_SEND_TIME = '09:00'

// The opt-out purpose that stops a series, in the CRM of the org that sends it.
export function seriesPurpose(audience: SeriesAudience): string {
  return audience === 'intercessor' ? PURPOSE_INTERCESSOR_SERIES : PURPOSE_CHAMPION_SERIES
}

// ── When each email goes out ────────────────────────────────────────────────

export interface SeriesDates {
  // Local date the person joined the campaign (or created it).
  joinedOn: string
  startDate: string | null
  endDate: string | null
}

export function plannedOn(email: SeriesEmail, d: SeriesDates): string | null {
  const base = email.anchor === 'joined' ? d.joinedOn : email.anchor === 'start' ? d.startDate : d.endDate
  if (base) return addDays(base, email.days)
  return email.otherwise === undefined ? null : addDays(d.joinedOn, email.otherwise)
}

// An email left out for this person: lead-up only after the campaign
// started, joined too close to the start, or tied to a date the campaign doesn't have.
export function skippedFor(email: SeriesEmail, d: SeriesDates): boolean {
  if (!plannedOn(email, d)) return true
  if (email.moreThanDaysAhead !== undefined && d.startDate && daysBetween(d.joinedOn, d.startDate) <= email.moreThanDaysAhead) return true
  return !!email.leadUpOnly && !!d.startDate && d.joinedOn >= d.startDate
}

// The earliest day an email can go out: intercessors get the site's welcome
// on the day they join, so their series starts the day after.
function firstDay(def: SeriesDef, d: SeriesDates): string {
  return def.audience === 'intercessor' ? addDays(d.joinedOn, 1) : d.joinedOn
}

const later = (a: string, b: string) => (a > b ? a : b)

// An email catch-up would send too late to make sense: lead-up only on or
// after the start, or one meant for before the end after the campaign ended.
function tooLate(email: SeriesEmail, d: SeriesDates, on: string): boolean {
  if (email.leadUpOnly && d.startDate && on >= d.startDate) return true
  const beforeEnd = email.anchor === 'start' || (email.anchor === 'end' && email.days < 0)
  return beforeEnd && !!d.endDate && on > d.endDate
}

// The next email from position `from` on and the local day it is due: its
// planned day, or the day after the last one sent when the person is behind,
// never more than one a day. Null when nothing is left.
export function nextSeriesEmail(def: SeriesDef, d: SeriesDates, from: number, lastSentOn: string | null): { index: number, on: string } | null {
  for (let i = from; i < def.emails.length; i++) {
    const email = def.emails[i]!
    if (skippedFor(email, d)) continue
    let on = later(plannedOn(email, d)!, firstDay(def, d))
    if (lastSentOn) on = later(on, addDays(lastSentOn, 1))
    if (tooLate(email, d, on)) continue
    return { index: i, on }
  }
  return null
}

// What to do with an enrollment today: send the email at `index`, wait for
// a later day, or stop because none is left. Emails the person already
// received (`received`, by id) are passed over without using up a day.
export type SeriesPick = { kind: 'send', index: number } | { kind: 'wait', index: number, on: string } | { kind: 'done' }

export function pickSeriesEmail(def: SeriesDef, d: SeriesDates, from: number, lastSentOn: string | null, today: string, received: ReadonlySet<string>): SeriesPick {
  let i = from
  for (;;) {
    const next = nextSeriesEmail(def, d, i, lastSentOn)
    if (!next) return { kind: 'done' }
    if (received.has(def.emails[next.index]!.id)) {
      i = next.index + 1
      continue
    }
    return next.on > today ? { kind: 'wait', index: next.index, on: next.on } : { kind: 'send', index: next.index }
  }
}

export function seriesSendAt(on: string, timezone: string): Date {
  return zonedInstant(on, SERIES_SEND_TIME, timezone)
}

// ── Rendering ───────────────────────────────────────────────────────────────

export function seriesDateLabel(date: string | null, lang: string): string | null {
  return date ? new Intl.DateTimeFormat(lang, { dateStyle: 'long', timeZone: 'UTC' }).format(new Date(`${date}T00:00:00Z`)) : null
}

// The admin pages champion emails link to, for a site.
export function championAdminLinks(adminUrl: string, slug: string): Pick<SeriesVars, 'site_admin_url' | 'landing_url' | 'content_url' | 'stats_url' | 'team_url' | 'campaigns_url' | 'settings_url' | 'email_url' | 'email_series_url'> {
  const base = `${new URL(adminUrl).origin}/@${slug}`
  return {
    site_admin_url: `${base}/site`,
    landing_url: `${base}/site/landing`,
    content_url: `${base}/site/content`,
    stats_url: `${base}/site/stats`,
    team_url: `${base}/site/team`,
    campaigns_url: `${base}/site/campaigns`,
    settings_url: `${base}/site/settings`,
    email_url: `${base}/marketing`,
    email_series_url: `${base}/marketing/email-series`
  }
}

export function firstName(name: string | null | undefined): string | null {
  return name?.trim().split(/\s+/)[0] || null
}

// Fill-ins an email can use. Links left out drop the button that uses them.
export interface SeriesVars {
  name: string | null
  site: string
  campaign: string
  starts_on?: string | null
  pray_url?: string | null
  manage_url?: string | null
  share_url?: string | null
  story_url?: string | null
  landing_url?: string | null
  content_url?: string | null
  stats_url?: string | null
  team_url?: string | null
  campaigns_url?: string | null
  settings_url?: string | null
  email_url?: string | null
  email_series_url?: string | null
  site_admin_url?: string | null
  // The champion's campaign on its site, where they can sign up to pray.
  campaign_url?: string | null
  ui_languages?: number | null
  // The campaign's goal, which picks the goal-only blocks shown; none show without it.
  goal?: Goal | null
}

// Photos in the series emails, served by the public server from
// apps/public/public/email-images; `width` is the most they're shown at.
export const SERIES_IMAGES: Record<string, { width: number }> = {
  'worship-hands.jpg': { width: 544 },
  'crowd-worship.jpg': { width: 544 },
  'looking-ahead.jpg': { width: 544 },
  'friends-together.jpg': { width: 544 },
  'hands-together.jpg': { width: 544 },
  'globe-in-hand.jpg': { width: 544 },
  'journal.jpg': { width: 264 },
  'mecca.jpg': { width: 400 },
  'prayer-global.png': { width: 300 },
  'gospel-ambition.jpg': { width: 180 }
}

export function seriesImageUrl(file: string): string {
  return `${platformOrigin()}/email-images/${file}`
}

function fill(s: string, vars: SeriesVars): string {
  return s.replace(/\{(\w+)\}/g, (m, k: string) => {
    const v = (vars as unknown as Record<string, unknown>)[k]
    return v === null || v === undefined ? m : String(v)
  })
}

const UNFILLED = /\{\w+\}/
const SLOT = /\uE000(\d+)\uE001/g
const SAFE_HREF = /^(https?:|mailto:)/i

// Fill-ins go into the body as placeholders, put back after the markup is
// read, so a name's characters never become links or formatting.
function fillSlots(s: string, vars: SeriesVars, values: string[]): string {
  return s.replace(/\{(\w+)\}/g, (m, k: string) => {
    const v = (vars as unknown as Record<string, unknown>)[k]
    if (v === null || v === undefined) return m
    values.push(String(v))
    return `\uE000${values.length - 1}\uE001`
  })
}

function unslot(s: string, values: string[], html: boolean): string {
  return s.replace(SLOT, (_m, i: string) => html ? escapeHtml(values[Number(i)] ?? '') : values[Number(i)] ?? '')
}

// A link whose address wasn't filled in, or isn't http(s) or mailto, shows as plain text.
function linkable(href: string, values: string[]): boolean {
  return !UNFILLED.test(href) && SAFE_HREF.test(unslot(href, values, false))
}

function inline(s: string, values: string[]): string {
  return unslot(escapeHtml(s)
    .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
    .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_m, text: string, href: string) => linkable(href, values) ? `<a href="${href}" style="color:inherit;">${text}</a>` : text), values, true)
}

function plain(s: string, values: string[]): string {
  return unslot(s.replace(/\*\*(.+?)\*\*/g, '$1').replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_m, text: string, href: string) => linkable(href, values) ? `${text} (${href})` : text), values, false)
}

const GOAL_START = /^:::\s*goal\s+([\w ,]+)$/

export function hasGoalBlocks(source: string): boolean {
  return source.split('\n').some(l => GOAL_START.test(l.trim()))
}

// Drops the blocks between `::: goal coverage` (several goals may be listed)
// and `:::` unless the campaign's goal is one of them.
export function goalBlocks(source: string, goal: Goal | null | undefined): string {
  const out: string[] = []
  let inside = false
  let keep = true
  for (const line of source.split('\n')) {
    const start = line.trim().match(GOAL_START)
    if (start && !inside) {
      inside = true
      keep = !!goal && start[1]!.split(/[\s,]+/).includes(goal)
      out.push('')
    } else if (inside && line.trim() === ':::') {
      inside = false
      keep = true
      out.push('')
    } else if (keep) {
      out.push(line)
    }
  }
  return out.join('\n')
}

const BUTTON = /^\[button: ([^\]]+)\]\(([^)\s]*)\)$/
const IMAGE = /^!\[([^\]]*)\]\(image:([\w.-]+)\)$/

// The body's small markup: blocks separated by blank lines; `## ` heading,
// `- ` or `1. ` list lines, `> ` quote, `[button: Label](url)`,
// `![Description](image:file.jpg)` for a photo in SERIES_IMAGES, and
// **bold** and [links](url) inside text. Goal-only blocks are handled by `goalBlocks`.
export function seriesBody(ctx: SiteMailContext, source: string, vars: SeriesVars): { html: string, text: string } {
  const html: string[] = []
  const text: string[] = []
  const values: string[] = []
  for (const raw of fillSlots(source, vars, values).split(/\n\s*\n/)) {
    const block = raw.trim()
    if (!block) continue
    const lines = block.split('\n').map(l => l.trim())
    const btn = block.match(BUTTON)
    const img = block.match(IMAGE)
    if (img) {
      const [, alt, file] = img
      const known = SERIES_IMAGES[file!]
      if (!known) continue
      html.push(`<p style="margin:0 0 20px;text-align:center;"><img src="${escapeHtml(seriesImageUrl(file!))}" alt="${escapeHtml(unslot(alt!, values, false))}" width="${known.width}" style="display:inline-block;width:100%;max-width:${known.width}px;height:auto;border:0;border-radius:10px;" /></p>`)
    } else if (btn) {
      const [, label, href] = btn
      if (!href || !linkable(href, values)) continue
      const url = unslot(href, values, false)
      const name = unslot(label!, values, false)
      html.push(button(ctx, url, name, { center: true }))
      text.push(`${name}: ${url}`)
    } else if (block.startsWith('## ')) {
      html.push(`<h2 style="margin:24px 0 8px;font-size:18px;line-height:1.3;">${inline(block.slice(3), values)}</h2>`)
      text.push(plain(block.slice(3), values).toUpperCase())
    } else if (lines.every(l => l.startsWith('- '))) {
      html.push(`<ul style="margin:0 0 16px;padding-inline-start:22px;font-size:16px;line-height:1.6;">${lines.map(l => `<li>${inline(l.slice(2), values)}</li>`).join('')}</ul>`)
      text.push(lines.map(l => `- ${plain(l.slice(2), values)}`).join('\n'))
    } else if (lines.every(l => /^\d+\. /.test(l))) {
      html.push(`<ol style="margin:0 0 16px;padding-inline-start:22px;font-size:16px;line-height:1.6;">${lines.map(l => `<li>${inline(l.replace(/^\d+\. /, ''), values)}</li>`).join('')}</ol>`)
      text.push(lines.map(l => plain(l, values)).join('\n'))
    } else if (lines.every(l => l.startsWith('> '))) {
      const q = lines.map(l => l.slice(2)).join(' ')
      html.push(`<blockquote style="margin:0 0 16px;padding:4px 16px;border-inline-start:4px solid ${ctx.color};font-size:16px;line-height:1.6;font-style:italic;">${inline(q, values)}</blockquote>`)
      text.push(plain(q, values))
    } else {
      const p = lines.join(' ')
      html.push(`<p style="margin:0 0 16px;font-size:16px;line-height:1.6;">${inline(p, values)}</p>`)
      text.push(plain(p, values))
    }
  }
  return { html: html.join(''), text: text.join('\n\n') }
}

export function renderSeriesEmail(ctx: SiteMailContext, lang: string, emailId: string, vars: SeriesVars, footer: FooterLinks, opts: { test?: boolean } = {}): Rendered {
  const t = seriesText(lang, emailId)
  if (!t) throw new Error(`no text for series email ${emailId}`)
  const common = seriesCommon(t.lang)
  const greeting = vars.name ? fill(common.greeting, vars) : common.greeting_none
  // A photo that opens the body sits above the greeting.
  const source = goalBlocks(t.body, vars.goal)
  const [first = '', ...rest] = source.trim().split(/\n\s*\n/)
  const hero = IMAGE.test(first.trim()) ? seriesBody(ctx, first, vars).html : ''
  const body = seriesBody(ctx, hero ? rest.join('\n\n') : source, vars)
  const preheader = `<div style="display:none;max-height:0;overflow:hidden;opacity:0;">${escapeHtml(fill(t.preheader, vars))}</div>`
  // Signed with the sender's name, unless the site has its own email signature, which the layout adds.
  const signature = ctx.signature[t.lang] || ctx.signature[ctx.defaultLanguage]
  const signOff = signature ? '' : common.sign_off.replace('{sender}', () => ctx.siteName)
  return {
    subject: fill(t.subject, vars),
    html: layout(ctx, t.lang, preheader + hero + paragraph(greeting) + body.html + (signOff ? paragraph(signOff) : ''), footer, opts),
    text: `${greeting}\n\n${body.text}${signOff ? `\n\n${signOff}` : signature ? `\n\n${signature}` : ''}\n${footerText(ctx, t.lang, footer)}`
  }
}
