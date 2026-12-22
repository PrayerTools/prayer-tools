// Branded emails sent to intercessors on behalf of a site. Each builder
// returns subject, HTML and text; `layout` wraps content in the site's
// branding with the footer every site email carries.
import { sql } from 'kysely'
import { brandColor } from '../colors'
import { platformConfig, platformOrigin } from '../config'
import { zonedInstant } from '../dates'
import type { Tx } from '../db/scope'
import type { Cadence, CampaignEmailText, EmailBanner, SiteBranding, SiteEmailIdentity, TiptapDoc, TranslatableText } from '../db/schema'
import { emailT } from '../i18n/email'
import { languageDir } from '../languages'
import { siteUrlFor } from '../site'
import { siteInboxAddress } from '../inbox'
import { escapeHtml, isEmptyDoc, tiptapToHtml, tiptapToText } from '../tiptap'
import type { NextStep } from '../next-step'
import { DEFAULT_SITE_EMAIL_BANNER, EMAIL_BANNERS } from './banner'

export interface SiteMailContext {
  orgId: string
  slug: string
  siteName: string
  siteUrl: string
  color: string
  textOnColor: string
  logoUrl: string | null
  fromName: string
  fromLocal: string
  replyTo: string | null
  signature: Record<string, string>
  defaultLanguage: string
  // How the logo and name sit in the banner; platform emails leave it unset and
  // show the name on the left.
  banner?: EmailBanner
  // The name in the banner, when it isn't `siteName`.
  bannerName?: string
  // Small print above the footer links, by language.
  footer?: Record<string, string>
}

export type { EmailBanner }
export { DEFAULT_SITE_EMAIL_BANNER, EMAIL_BANNERS }

function byLanguage(t: TranslatableText | undefined): Record<string, string> {
  const out: Record<string, string> = {}
  if (t) for (const [l, v] of Object.entries(t.values)) if (v.trim()) out[l] = v
  return out
}

// Loads what site emails need. Runs inside the site's org. `identity` replaces
// the saved email settings, for a preview of unsaved ones.
export async function loadSiteMailContext(tx: Tx, orgId: string, opts: { identity?: SiteEmailIdentity } = {}): Promise<SiteMailContext> {
  const org = await tx.selectFrom('orgs').select(['slug', 'name']).where('id', '=', orgId).executeTakeFirstOrThrow()
  const site = await tx.selectFrom('pt_site').select(['branding', 'email_identity', 'default_language']).where('org_id', '=', orgId).executeTakeFirstOrThrow()
  const branding = (site.branding ?? {}) as SiteBranding
  const identity = opts.identity ?? (site.email_identity ?? {}) as SiteEmailIdentity
  const bc = brandColor(branding.color)
  return {
    orgId,
    slug: org.slug,
    siteName: org.name,
    siteUrl: await siteUrlFor(tx, orgId, org.slug),
    color: bc.color,
    textOnColor: bc.textColor,
    logoUrl: identity.logo_url ?? branding.logo_url ?? null,
    fromName: identity.from_name || org.name,
    fromLocal: identity.from_local || org.slug,
    // A reply-to the site chose, else the site's inbox.
    replyTo: identity.reply_to || await siteInboxAddress(tx, orgId, org.slug),
    signature: byLanguage(identity.signature),
    defaultLanguage: site.default_language,
    banner: identity.banner && EMAIL_BANNERS.includes(identity.banner) ? identity.banner : DEFAULT_SITE_EMAIL_BANNER,
    bannerName: identity.header_name || undefined,
    footer: byLanguage(identity.footer)
  }
}

interface EmailLook { name?: string, logoUrl?: string | null, color?: string, banner?: string }

// The look set under the admin app's Email settings (core's `email_look`):
// the host admin's choices, then the org's.
async function orgEmailLook(tx: Tx, orgId: string): Promise<EmailLook> {
  const rows = await sql<{ scope: string, value: unknown }>`
    select 'host' as scope, value from core_host_settings where namespace = 'core' and key = 'email_look'
    union all
    select 'org', value from core_settings where org_id = ${orgId} and namespace = 'core' and key = 'email_look'
  `.execute(tx)
  const pick = (scope: string) => {
    const v = rows.rows.find(r => r.scope === scope)?.value
    return v && typeof v === 'object' && !Array.isArray(v) ? v as EmailLook : {}
  }
  return { ...pick('host'), ...pick('org') }
}

// The same for an org that isn't a site (the staff org): its name, the
// platform's address, the email look it chose and its inbox as reply-to.
export async function loadOrgMailContext(tx: Tx, orgId: string): Promise<SiteMailContext> {
  const org = await tx.selectFrom('orgs').select(['slug', 'name']).where('id', '=', orgId).executeTakeFirstOrThrow()
  const look = await orgEmailLook(tx, orgId)
  const bc = brandColor(look.color)
  return {
    orgId,
    slug: org.slug,
    siteName: look.name || org.name,
    siteUrl: platformOrigin(),
    color: bc.color,
    textOnColor: bc.textColor,
    logoUrl: look.logoUrl ?? null,
    fromName: org.name,
    fromLocal: org.slug,
    replyTo: await siteInboxAddress(tx, orgId, org.slug),
    signature: {},
    defaultLanguage: 'en',
    banner: EMAIL_BANNERS.includes(look.banner as EmailBanner) ? look.banner as EmailBanner : 'logo_and_name'
  }
}

export interface Rendered {
  subject: string
  html: string
  text: string
}

export interface FooterLinks {
  manageUrl?: string | null
  hideMy?: boolean
  // Labels the unsubscribe link "Stop prayer reminders".
  stopReminders?: boolean
  // Stops an email series; shown in place of the whole-site unsubscribe on series emails.
  stopSeriesUrl?: string | null
  unsubscribeUrl?: string | null
  reason?: string
}

export function button(ctx: SiteMailContext, href: string, label: string, opts: { center?: boolean } = {}): string {
  return `<p style="margin:24px 0;${opts.center ? 'text-align:center;' : ''}"><a href="${escapeHtml(href)}" style="display:inline-block;background:${ctx.color};color:${ctx.textOnColor};padding:12px 24px;border-radius:8px;text-decoration:none;font-weight:600;font-size:16px;">${escapeHtml(label)}</a></p>`
}

export function paragraph(text: string): string {
  return `<p style="margin:0 0 16px;font-size:16px;line-height:1.6;">${escapeHtml(text)}</p>`
}

// The banner row: the logo and name arranged as `banner` says; without one
// (platform emails), the logo, else the name, on the left.
function bannerCell(ctx: SiteMailContext, dir: string): string {
  const td = (style: string, html: string) => `<tr><td style="background:${ctx.color};${style}" dir="${dir}">${html}</td></tr>`
  if (!ctx.banner) {
    return td('padding:20px 28px;', ctx.logoUrl
      ? `<img src="${escapeHtml(ctx.logoUrl)}" alt="${escapeHtml(ctx.siteName)}" style="max-height:48px;max-width:220px;" />`
      : `<span style="font-size:20px;font-weight:700;color:${ctx.textOnColor};">${escapeHtml(ctx.siteName)}</span>`)
  }
  const logoUrl = ctx.banner === 'name_only' ? null : ctx.logoUrl
  const bannerName = ctx.bannerName || ctx.siteName
  const name = `<div style="font-size:24px;font-weight:700;color:${ctx.textOnColor};">${escapeHtml(bannerName)}</div>`
  const centred = 'padding:30px 28px;text-align:center;'
  if (!logoUrl) return td(centred, name)
  const img = (height: number, style: string, alt = '') => `<img src="${escapeHtml(logoUrl)}" alt="${escapeHtml(alt)}" height="${height}" style="display:block;height:${height}px;max-width:240px;border:0;${style}" />`
  if (ctx.banner === 'logo_beside_name') {
    return td('padding:20px 28px;', `<table role="presentation" cellpadding="0" cellspacing="0" border="0"><tr><td style="vertical-align:middle;padding-inline-end:14px;">${img(48, '')}</td><td style="vertical-align:middle;">${name}</td></tr></table>`)
  }
  if (ctx.banner === 'logo_only') return td(centred, img(64, 'margin:0 auto;', bannerName))
  return td(centred, img(48, 'margin:0 auto 14px;') + name)
}

export function layout(ctx: SiteMailContext, lang: string, bodyHtml: string, footer: FooterLinks = {}, opts: { test?: boolean } = {}): string {
  const dir = languageDir(lang)
  const header = bannerCell(ctx, dir)
  const signature = ctx.signature[lang] || ctx.signature[ctx.defaultLanguage] || ''
  const smallPrint = footerIn(ctx, lang)
  const links: string[] = []
  if (footer.manageUrl) links.push(`<a href="${escapeHtml(footer.manageUrl)}" style="color:#52525b;">${escapeHtml(emailT(lang, 'footer.manage'))}</a>`)
  if (!footer.hideMy) links.push(`<a href="${escapeHtml(`${platformOrigin()}/my`)}" style="color:#52525b;">${escapeHtml(emailT(lang, 'footer.my'))}</a>`)
  if (footer.stopSeriesUrl) links.push(`<a href="${escapeHtml(footer.stopSeriesUrl)}" style="color:#52525b;">${escapeHtml(emailT(lang, 'footer.stop_series'))}</a>`)
  if (footer.unsubscribeUrl) links.push(`<a href="${escapeHtml(footer.unsubscribeUrl)}" style="color:#52525b;">${escapeHtml(emailT(lang, unsubscribeKey(footer)))}</a>`)
  const testBanner = opts.test
    ? `<div style="background:#fef3c7;color:#78350f;padding:10px 16px;font-size:13px;">${escapeHtml(emailT(lang, 'test.banner'))}</div>`
    : ''
  return `<!doctype html>
<html lang="${escapeHtml(lang)}" dir="${dir}">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${escapeHtml(ctx.siteName)}</title></head>
<body style="margin:0;padding:0;background:#f4f4f5;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;color:#18181b;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f4f5;padding:24px 0;"><tr><td align="center">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:600px;background:#ffffff;border-radius:12px;overflow:hidden;">
${testBanner ? `<tr><td>${testBanner}</td></tr>` : ''}
${header}
<tr><td style="padding:28px;" dir="${dir}">${bodyHtml}${signature ? `<div style="margin-top:24px;color:#3f3f46;font-size:15px;white-space:pre-line;">${escapeHtml(signature)}</div>` : ''}</td></tr>
<tr><td style="padding:20px 28px;border-top:1px solid #e4e4e7;font-size:12px;line-height:1.6;color:#71717a;" dir="${dir}">
${smallPrint ? `<p style="margin:0 0 8px;white-space:pre-line;">${escapeHtml(smallPrint)}</p>` : ''}
<p style="margin:0 0 8px;">${escapeHtml(footer.reason ?? emailT(lang, 'footer.why', { site: ctx.siteName }))}</p>
<p style="margin:0;">${links.join(' · ')}</p>
${platformConfig().donateUrl ? `<p style="margin:8px 0 0;"><a href="${escapeHtml(platformConfig().donateUrl)}" style="color:#71717a;">${escapeHtml(emailT(lang, 'footer.give'))}</a></p>` : ''}
</td></tr>
</table></td></tr></table>
</body></html>`
}

function unsubscribeKey(footer: FooterLinks): string {
  return footer.stopReminders ? 'footer.stop_reminders' : 'footer.unsubscribe'
}

function footerIn(ctx: SiteMailContext, lang: string): string {
  return ctx.footer?.[lang] || ctx.footer?.[ctx.defaultLanguage] || ''
}

export function footerText(ctx: SiteMailContext, lang: string, footer: FooterLinks): string {
  const smallPrint = footerIn(ctx, lang)
  const lines = ['', '—', ...(smallPrint ? [smallPrint] : []), footer.reason ?? emailT(lang, 'footer.why', { site: ctx.siteName })]
  if (footer.manageUrl) lines.push(`${emailT(lang, 'footer.manage')}: ${footer.manageUrl}`)
  if (!footer.hideMy) lines.push(`${emailT(lang, 'footer.my')}: ${platformOrigin()}/my`)
  if (footer.stopSeriesUrl) lines.push(`${emailT(lang, 'footer.stop_series')}: ${footer.stopSeriesUrl}`)
  if (footer.unsubscribeUrl) lines.push(`${emailT(lang, unsubscribeKey(footer))}: ${footer.unsubscribeUrl}`)
  return lines.join('\n')
}

function heading(text: string): string {
  return `<h1 style="margin:0 0 16px;font-size:22px;line-height:1.3;">${escapeHtml(text)}</h1>`
}

// A campaign's own email text in the email's language, else in the site's
// default language, else none.
function lineIn(t: TranslatableText | undefined, lang: string, defaultLang: string): string | null {
  return t?.values[lang]?.trim() || t?.values[defaultLang]?.trim() || null
}

function docIn(docs: Record<string, TiptapDoc> | undefined, lang: string, defaultLang: string): TiptapDoc | null {
  for (const l of [lang, defaultLang]) {
    const doc = docs?.[l]
    if (doc && !isEmptyDoc(doc)) return doc
  }
  return null
}

// ── Messages ───────────────────────────────────────────────────────────────

export function verificationEmail(ctx: SiteMailContext, lang: string, verifyUrl: string, opts: { test?: boolean } = {}): Rendered {
  const vars = { site: ctx.siteName }
  const body = heading(emailT(lang, 'verify.heading'))
    + paragraph(emailT(lang, 'verify.body', vars))
    + button(ctx, verifyUrl, emailT(lang, 'verify.button'))
    + `<p style="margin:0;font-size:13px;color:#71717a;">${escapeHtml(emailT(lang, 'verify.ignore'))}</p>`
  return {
    subject: emailT(lang, 'verify.subject', vars),
    html: layout(ctx, lang, body, { hideMy: true }, opts),
    text: `${emailT(lang, 'verify.heading')}\n\n${emailT(lang, 'verify.body', vars)}\n\n${emailT(lang, 'verify.button')}: ${verifyUrl}\n\n${emailT(lang, 'verify.ignore')}${footerText(ctx, lang, { hideMy: true })}`
  }
}

export interface PrayerTime {
  kind: 'recurring' | 'dates'
  frequency: 'daily' | 'weekly' | 'monthly' | null
  days_of_week: (number | string)[]
  day_of_month?: number | null
  time: string
  timezone: string
  duration_min: number | null
  dates: (Date | string)[]
}

const MAX_LISTED_DATES = 10

function formatTimeOfDay(hhmm: string, lang: string): string {
  const [h, m] = hhmm.split(':').map(Number)
  try {
    return new Intl.DateTimeFormat(lang, { hour: 'numeric', minute: '2-digit', timeZone: 'UTC' }).format(new Date(Date.UTC(2024, 0, 1, h, m)))
  } catch {
    return hhmm.slice(0, 5)
  }
}

function weekdayList(days: number[], lang: string): string {
  const fmt = new Intl.DateTimeFormat(lang, { weekday: 'long', timeZone: 'UTC' })
  const names = [...days].sort().map(d => fmt.format(new Date(Date.UTC(2024, 0, 7 + d))))
  try {
    return new Intl.ListFormat(lang, { type: 'conjunction' }).format(names)
  } catch {
    return names.join(', ')
  }
}

// One line per prayer time ("Every day at 7:00 AM (America/Chicago) · 15 minutes");
// a list of chosen dates is shown one per line, up to MAX_LISTED_DATES. In a
// one-day campaign (`onlyDay`) a daily time is shown with its date.
export function prayerTimeLines(times: PrayerTime[], lang: string, onlyDay: string | null = null): string[] {
  const lines: string[] = []
  for (const t of times) {
    const minutes = t.duration_min ? ` · ${emailT(lang, 'reminder.duration', { minutes: t.duration_min })}` : ''
    const day = t.kind === 'recurring' && t.frequency === 'daily' ? onlyDay : null
    if (t.kind === 'dates' || day) {
      const fmt = new Intl.DateTimeFormat(lang, { dateStyle: 'medium', timeStyle: 'short', timeZone: t.timezone })
      const dates = (day ? [zonedInstant(day, t.time.slice(0, 5), t.timezone)] : t.dates).map(d => new Date(d)).sort((a, b) => a.getTime() - b.getTime())
      for (const d of dates.slice(0, MAX_LISTED_DATES)) lines.push(`${fmt.format(d)} (${t.timezone})${minutes}`)
      if (dates.length > MAX_LISTED_DATES) lines.push(emailT(lang, 'welcome.more', { n: dates.length - MAX_LISTED_DATES }))
      continue
    }
    const time = formatTimeOfDay(t.time, lang)
    const rule = t.frequency === 'monthly'
      ? emailT(lang, 'welcome.monthly_at', { day: emailT(lang, t.day_of_month ? `month_day.${t.day_of_month}` : `first_weekday.${t.days_of_week[0]}`), time })
      : t.frequency === 'weekly'
        ? emailT(lang, 'welcome.weekly_at', { days: weekdayList(t.days_of_week.map(Number), lang), time })
        : emailT(lang, 'welcome.daily_at', { time })
    lines.push(`${rule} (${t.timezone})${minutes}`)
  }
  return lines
}

export interface WelcomeDetails {
  campaignName: string
  name: string | null
  // ISO date, set while the campaign has not started yet.
  startsOn: string | null
  times: string[]
  prayUrl: string
  calendarUrl: string | null
  shareUrl: string | null
  manageUrl: string
  unsubscribeUrl: string
  emailText: CampaignEmailText | null
}

// Sent once a web signup's email is verified.
export function welcomeEmail(ctx: SiteMailContext, lang: string, d: WelcomeDetails, opts: { test?: boolean } = {}): Rendered {
  const vars = { site: ctx.siteName, campaign: d.campaignName, name: d.name ?? '' }
  const title = emailT(lang, d.name ? 'welcome.heading_name' : 'welcome.heading', vars)
  const starts = d.startsOn
    ? emailT(lang, 'welcome.starts', { date: new Intl.DateTimeFormat(lang, { dateStyle: 'long', timeZone: 'UTC' }).format(new Date(`${d.startsOn}T00:00:00Z`)) })
    : null
  const tagline = lineIn(d.emailText?.tagline, lang, ctx.defaultLanguage)
  const note = docIn(d.emailText?.welcome, lang, ctx.defaultLanguage)
  const html = heading(title)
    + (tagline ? paragraph(tagline) : '')
    + paragraph(emailT(lang, 'welcome.body', vars))
    + (starts ? paragraph(starts) : '')
    + (d.times.length
      ? `<p style="margin:0 0 8px;font-size:16px;font-weight:600;">${escapeHtml(emailT(lang, 'welcome.times'))}</p>`
        + `<ul style="margin:0 0 16px;padding-inline-start:20px;font-size:15px;line-height:1.6;">${d.times.map(t => `<li>${escapeHtml(t)}</li>`).join('')}</ul>`
      : '')
    + (note ? tiptapToHtml(note, { mode: 'email', color: ctx.color }) : '')
    + button(ctx, d.prayUrl, emailT(lang, 'welcome.button'))
    + (d.calendarUrl ? `<p style="margin:0 0 16px;"><a href="${escapeHtml(d.calendarUrl)}" style="color:${ctx.color};font-weight:600;">${escapeHtml(emailT(lang, 'welcome.calendar'))}</a></p>` : '')
    + (d.shareUrl ? paragraph(emailT(lang, 'welcome.share')) + `<p style="margin:0 0 16px;"><a href="${escapeHtml(d.shareUrl)}" style="color:${ctx.color};">${escapeHtml(d.shareUrl)}</a></p>` : '')
    + paragraph(emailT(lang, 'welcome.manage'))
  const text = [
    title,
    tagline ?? '',
    emailT(lang, 'welcome.body', vars),
    starts ?? '',
    d.times.length ? `${emailT(lang, 'welcome.times')}:\n${d.times.map(t => `- ${t}`).join('\n')}` : '',
    note ? tiptapToText(note) : '',
    `${emailT(lang, 'welcome.button')}: ${d.prayUrl}`,
    d.calendarUrl ? `${emailT(lang, 'welcome.calendar')}: ${d.calendarUrl}` : '',
    d.shareUrl ? `${emailT(lang, 'welcome.share')}\n${d.shareUrl}` : '',
    emailT(lang, 'welcome.manage')
  ].filter(Boolean).join('\n\n')
  const footer = { manageUrl: d.manageUrl, unsubscribeUrl: d.unsubscribeUrl, stopReminders: true }
  return {
    subject: emailT(lang, 'welcome.subject', vars),
    html: layout(ctx, lang, html, footer, opts),
    text: text + footerText(ctx, lang, footer)
  }
}

export interface ReminderDetails {
  campaignName: string
  cadence: Cadence
  day: number | null
  minutes: number | null
  // Set when the reminder goes out ahead of the prayer time, which it then names.
  prayerAt?: { at: Date, timezone: string } | null
  prayUrl: string
  manageUrl: string
  unsubscribeUrl: string
  emailText: CampaignEmailText | null
}

function formatClock(at: Date, timezone: string, lang: string): string {
  try {
    return new Intl.DateTimeFormat(lang, { hour: 'numeric', minute: '2-digit', timeZone: timezone }).format(at)
  } catch {
    return at.toISOString().slice(11, 16)
  }
}

// Reminders link to the day's prayer content; they never contain it.
export function reminderEmail(ctx: SiteMailContext, lang: string, d: ReminderDetails, opts: { test?: boolean } = {}): Rendered {
  const k = (key: string) => `reminder.${d.prayerAt ? 'upcoming_' : ''}${key}`
  const vars: Record<string, string> = d.prayerAt
    ? { site: ctx.siteName, campaign: d.campaignName, time: formatClock(d.prayerAt.at, d.prayerAt.timezone, lang), timezone: d.prayerAt.timezone }
    : { site: ctx.siteName, campaign: d.campaignName }
  const meta = [
    d.day ? emailT(lang, d.cadence === 'monthly' ? 'reminder.month' : d.cadence === 'weekly' ? 'reminder.week' : 'reminder.day', { day: d.day }) : null,
    d.minutes ? emailT(lang, 'reminder.duration', { minutes: d.minutes }) : null
  ].filter(Boolean).join(' · ')
  const note = docIn(d.emailText?.reminder, lang, ctx.defaultLanguage)
  const body = heading(emailT(lang, k('heading'), vars))
    + paragraph(emailT(lang, k('body'), vars))
    + (note ? tiptapToHtml(note, { mode: 'email', color: ctx.color }) : '')
    + (meta ? `<p style="margin:0 0 8px;color:#52525b;font-size:14px;">${escapeHtml(meta)}</p>` : '')
    + button(ctx, d.prayUrl, emailT(lang, k('button')))
  const footer: FooterLinks = { manageUrl: d.manageUrl, unsubscribeUrl: d.unsubscribeUrl, stopReminders: true, hideMy: true }
  return {
    subject: emailT(lang, k('subject'), vars),
    html: layout(ctx, lang, body, footer, opts),
    text: `${emailT(lang, k('heading'), vars)}\n\n${emailT(lang, k('body'), vars)}${note ? `\n\n${tiptapToText(note)}` : ''}${meta ? `\n${meta}` : ''}\n\n${emailT(lang, k('button'))}: ${d.prayUrl}${footerText(ctx, lang, footer)}`
  }
}

export function checkinEmail(ctx: SiteMailContext, lang: string, urls: { yes: string, sometimes: string, no: string, manageUrl: string, unsubscribeUrl: string }, opts: { reminder?: boolean, test?: boolean } = {}): Rendered {
  const vars = { site: ctx.siteName }
  const body = heading(emailT(lang, 'checkin.heading'))
    + paragraph(emailT(lang, 'checkin.body', vars))
    + button(ctx, urls.yes, emailT(lang, 'checkin.yes'))
    + `<p style="margin:0 0 12px;"><a href="${escapeHtml(urls.sometimes)}" style="color:${ctx.color};font-weight:600;">${escapeHtml(emailT(lang, 'checkin.sometimes'))}</a></p>`
    + `<p style="margin:0 0 12px;"><a href="${escapeHtml(urls.no)}" style="color:#52525b;">${escapeHtml(emailT(lang, 'checkin.no'))}</a></p>`
  return {
    subject: emailT(lang, opts.reminder ? 'checkin.reminder_subject' : 'checkin.subject', vars),
    html: layout(ctx, lang, body, { manageUrl: urls.manageUrl, unsubscribeUrl: urls.unsubscribeUrl, stopReminders: true }, opts),
    text: `${emailT(lang, 'checkin.heading')}\n\n${emailT(lang, 'checkin.body', vars)}\n\n${emailT(lang, 'checkin.yes')}: ${urls.yes}\n${emailT(lang, 'checkin.sometimes')}: ${urls.sometimes}\n${emailT(lang, 'checkin.no')}: ${urls.no}${footerText(ctx, lang, { ...urls, stopReminders: true })}`
  }
}

export interface ThanksDetails {
  campaignName: string
  personal: boolean
  prayers: number
  minutes: number
  message: string | null
  next: NextStep | null
  // The campaign's page, with everyone's totals and the form to share a story.
  pageUrl: string | null
  manageUrl: string | null
  unsubscribeUrl: string | null
}

export function thankYouEmail(ctx: SiteMailContext, lang: string, d: ThanksDetails, opts: { test?: boolean } = {}): Rendered {
  const vars = { site: ctx.siteName, campaign: d.campaignName }
  const bodyKey = d.personal ? 'thanks.body_personal' : 'thanks.body'
  const stats = d.prayers > 0 ? emailT(lang, 'thanks.stats', { prayers: d.prayers, minutes: d.minutes }) : null
  const cta = d.next?.kind === 'cta' && d.next.label ? { label: d.next.label, url: d.next.url }
    : d.next?.kind === 'join' ? { label: emailT(lang, 'thanks.keep_praying', { campaign: d.next.campaign }), url: `${ctx.siteUrl}${d.next.path}` }
      : null
  const note = d.next?.kind === 'praying' ? emailT(lang, 'thanks.still_praying', { campaign: d.next.campaign }) : null
  const body = heading(emailT(lang, 'thanks.heading'))
    + paragraph(emailT(lang, bodyKey, vars))
    + (stats ? paragraph(stats) : '')
    + (d.pageUrl ? `<p style="margin:0 0 16px;font-size:16px;line-height:1.6;">${escapeHtml(emailT(lang, 'thanks.page'))} <a href="${escapeHtml(d.pageUrl)}" style="color:inherit;">${escapeHtml(emailT(lang, 'thanks.page_link'))}</a></p>` : '')
    + (d.message ? `<div style="margin:0 0 16px;font-size:16px;line-height:1.6;white-space:pre-line;">${escapeHtml(d.message)}</div>` : '')
    + (cta ? button(ctx, cta.url, cta.label) : '')
    + (note ? paragraph(note) : '')
  return {
    subject: emailT(lang, 'thanks.subject', vars),
    html: layout(ctx, lang, body, { manageUrl: d.manageUrl, unsubscribeUrl: d.unsubscribeUrl, stopReminders: true }, opts),
    text: [emailT(lang, 'thanks.heading'), '', emailT(lang, bodyKey, vars), stats ?? '', d.pageUrl ? `${emailT(lang, 'thanks.page')} ${emailT(lang, 'thanks.page_link')}: ${d.pageUrl}` : '', d.message ?? '', cta ? `${cta.label}: ${cta.url}` : '', note ?? ''].filter(Boolean).join('\n\n')
      + footerText(ctx, lang, { manageUrl: d.manageUrl, unsubscribeUrl: d.unsubscribeUrl, stopReminders: true })
  }
}

export function manageLinkEmail(ctx: SiteMailContext, lang: string, manageUrl: string): Rendered {
  const vars = { site: ctx.siteName }
  const body = heading(emailT(lang, 'manage.heading')) + paragraph(emailT(lang, 'manage.body', vars)) + button(ctx, manageUrl, emailT(lang, 'manage.button'))
  return {
    subject: emailT(lang, 'manage.subject', vars),
    html: layout(ctx, lang, body),
    text: `${emailT(lang, 'manage.heading')}\n\n${emailT(lang, 'manage.body', vars)}\n\n${manageUrl}${footerText(ctx, lang, {})}`
  }
}

// Sent when the signup form asks for prayer times for an address already
// confirmed on the site: the times are added only once its owner confirms.
export function addTimesEmail(ctx: SiteMailContext, lang: string, d: { campaignName: string, times: string[], confirmUrl: string }): Rendered {
  const vars = { site: ctx.siteName, campaign: d.campaignName }
  const html = heading(emailT(lang, 'add.heading'))
    + paragraph(emailT(lang, 'add.body', vars))
    + `<ul style="margin:0 0 16px;padding-inline-start:20px;font-size:15px;line-height:1.6;">${d.times.map(t => `<li>${escapeHtml(t)}</li>`).join('')}</ul>`
    + button(ctx, d.confirmUrl, emailT(lang, 'add.button'))
    + `<p style="margin:0;font-size:13px;color:#71717a;">${escapeHtml(emailT(lang, 'add.ignore'))}</p>`
  const text = [
    emailT(lang, 'add.heading'),
    emailT(lang, 'add.body', vars),
    d.times.map(t => `- ${t}`).join('\n'),
    `${emailT(lang, 'add.button')}: ${d.confirmUrl}`,
    emailT(lang, 'add.ignore')
  ].join('\n\n')
  return {
    subject: emailT(lang, 'add.subject', vars),
    html: layout(ctx, lang, html, { hideMy: true }),
    text: text + footerText(ctx, lang, { hideMy: true })
  }
}

// Sent from the "notify me" form: the request counts only once confirmed.
export function notifyConfirmEmail(ctx: SiteMailContext, lang: string, d: { campaignName: string, confirmUrl: string }): Rendered {
  const vars = { site: ctx.siteName, campaign: d.campaignName }
  const html = heading(emailT(lang, 'notify.heading'))
    + paragraph(emailT(lang, 'notify.body', vars))
    + button(ctx, d.confirmUrl, emailT(lang, 'notify.button'))
    + `<p style="margin:0;font-size:13px;color:#71717a;">${escapeHtml(emailT(lang, 'notify.ignore'))}</p>`
  const text = [
    emailT(lang, 'notify.heading'),
    emailT(lang, 'notify.body', vars),
    `${emailT(lang, 'notify.button')}: ${d.confirmUrl}`,
    emailT(lang, 'notify.ignore')
  ].join('\n\n')
  return {
    subject: emailT(lang, 'notify.subject', vars),
    html: layout(ctx, lang, html, { hideMy: true }),
    text: text + footerText(ctx, lang, { hideMy: true })
  }
}

// Sent by a site's team to someone who unsubscribed themselves and asked to
// start again: reminders restart only once the person uses the link.
export function restartEmail(ctx: SiteMailContext, lang: string, d: { restartUrl: string }): Rendered {
  const vars = { site: ctx.siteName }
  const html = heading(emailT(lang, 'restart.heading'))
    + paragraph(emailT(lang, 'restart.body', vars))
    + button(ctx, d.restartUrl, emailT(lang, 'restart.button'))
    + `<p style="margin:0;font-size:13px;color:#71717a;">${escapeHtml(emailT(lang, 'restart.ignore'))}</p>`
  const text = [
    emailT(lang, 'restart.heading'),
    emailT(lang, 'restart.body', vars),
    `${emailT(lang, 'restart.button')}: ${d.restartUrl}`,
    emailT(lang, 'restart.ignore')
  ].join('\n\n')
  return {
    subject: emailT(lang, 'restart.subject', vars),
    html: layout(ctx, lang, html, { hideMy: true }),
    text: text + footerText(ctx, lang, { hideMy: true })
  }
}

// Sent once to a confirmed "notify me" request when the next run is published.
export function runsAgainEmail(ctx: SiteMailContext, lang: string, d: { campaignName: string, startsOn: string | null, signupUrl: string }): Rendered {
  const vars = { site: ctx.siteName, campaign: d.campaignName }
  const starts = d.startsOn
    ? emailT(lang, 'welcome.starts', { date: new Intl.DateTimeFormat(lang, { dateStyle: 'long', timeZone: 'UTC' }).format(new Date(`${d.startsOn}T00:00:00Z`)) })
    : null
  const footer = { hideMy: true, reason: emailT(lang, 'again.why', vars) }
  const html = heading(emailT(lang, 'again.heading', vars))
    + paragraph(emailT(lang, 'again.body', vars))
    + (starts ? paragraph(starts) : '')
    + button(ctx, d.signupUrl, emailT(lang, 'again.button'))
  const text = [
    emailT(lang, 'again.heading', vars),
    emailT(lang, 'again.body', vars),
    starts ?? '',
    `${emailT(lang, 'again.button')}: ${d.signupUrl}`
  ].filter(Boolean).join('\n\n')
  return {
    subject: emailT(lang, 'again.subject', vars),
    html: layout(ctx, lang, html, footer),
    text: text + footerText(ctx, lang, footer)
  }
}

export function acknowledgementEmail(ctx: SiteMailContext, lang: string, kind: 'contact' | 'story'): Rendered {
  const vars = { site: ctx.siteName }
  const body = paragraph(emailT(lang, `${kind}.body`, vars))
  return {
    subject: emailT(lang, `${kind}.subject`, vars),
    html: layout(ctx, lang, body, { reason: emailT(lang, `${kind}.body`, vars) }),
    text: emailT(lang, `${kind}.body`, vars)
  }
}

// The My prayer link is a platform email (no site branding).
// With `minutes`, the expiry is worded in minutes instead of hours.
export function myPrayerEmail(lang: string, url: string, hours: number, minutes?: number): Rendered {
  const ctx: SiteMailContext = {
    orgId: '', slug: '', siteName: 'Prayer.Tools', siteUrl: platformOrigin(), color: '#2f6f5e', textOnColor: '#ffffff',
    logoUrl: null, fromName: 'Prayer.Tools', fromLocal: 'my', replyTo: null, signature: {}, defaultLanguage: 'en'
  }
  const bodyText = minutes ? emailT(lang, 'my.body_minutes', { minutes }) : emailT(lang, 'my.body', { hours })
  const body = heading(emailT(lang, 'my.heading')) + paragraph(bodyText) + button(ctx, url, emailT(lang, 'my.button'))
  return {
    subject: emailT(lang, 'my.subject'),
    html: layout(ctx, lang, body, { reason: bodyText }),
    text: `${emailT(lang, 'my.heading')}\n\n${bodyText}\n\n${url}`
  }
}

// The code that proves an address typed into the app. The code leads the
// subject, so a notification shows it without opening the email.
export function appEmailCodeEmail(lang: string, code: string, minutes: number): Rendered {
  const ctx: SiteMailContext = {
    orgId: '', slug: '', siteName: 'Prayer.Tools', siteUrl: platformOrigin(), color: '#2f6f5e', textOnColor: '#ffffff',
    logoUrl: null, fromName: 'Prayer.Tools', fromLocal: 'my', replyTo: null, signature: {}, defaultLanguage: 'en'
  }
  const bodyText = emailT(lang, 'app_code.body', { minutes })
  return {
    subject: emailT(lang, 'app_code.subject', { code }),
    html: layout(ctx, lang, `<p dir="ltr" style="margin:0 0 16px;font-size:32px;font-weight:700;letter-spacing:6px;text-align:center;">${escapeHtml(code)}</p>${paragraph(bodyText)}`, { reason: bodyText, hideMy: true }),
    text: `${code}\n\n${bodyText}`
  }
}

// Confirms a new address for the person's account; a platform email like
// the My prayer link.
// To the current address when a change to another one is asked for.
export function emailChangeNoticeEmail(lang: string, url: string, newEmail: string, days: number): Rendered {
  const ctx: SiteMailContext = {
    orgId: '', slug: '', siteName: 'Prayer.Tools', siteUrl: platformOrigin(), color: '#2f6f5e', textOnColor: '#ffffff',
    logoUrl: null, fromName: 'Prayer.Tools', fromLocal: 'my', replyTo: null, signature: {}, defaultLanguage: 'en'
  }
  const bodyText = emailT(lang, 'email_notice.body', { email: newEmail, days })
  const body = heading(emailT(lang, 'email_notice.heading')) + paragraph(bodyText) + button(ctx, url, emailT(lang, 'email_notice.button'))
  return {
    subject: emailT(lang, 'email_notice.subject'),
    html: layout(ctx, lang, body, { reason: bodyText, hideMy: true }),
    text: `${emailT(lang, 'email_notice.heading')}\n\n${bodyText}\n\n${url}`
  }
}

export function emailChangeEmail(lang: string, url: string, minutes: number): Rendered {
  const ctx: SiteMailContext = {
    orgId: '', slug: '', siteName: 'Prayer.Tools', siteUrl: platformOrigin(), color: '#2f6f5e', textOnColor: '#ffffff',
    logoUrl: null, fromName: 'Prayer.Tools', fromLocal: 'my', replyTo: null, signature: {}, defaultLanguage: 'en'
  }
  const bodyText = emailT(lang, 'email_change.body', { minutes })
  const body = heading(emailT(lang, 'email_change.heading')) + paragraph(bodyText) + button(ctx, url, emailT(lang, 'email_change.button'))
  return {
    subject: emailT(lang, 'email_change.subject'),
    html: layout(ctx, lang, body, { reason: bodyText, hideMy: true }),
    text: `${emailT(lang, 'email_change.heading')}\n\n${bodyText}\n\n${url}`
  }
}

// The link that finishes a Google / Apple sign-in to an account with admin
// access; a platform email like the My prayer link. `provider` is the brand name.
export function identityLinkEmail(lang: string, url: string, provider: string, minutes: number): Rendered {
  const ctx: SiteMailContext = {
    orgId: '', slug: '', siteName: 'Prayer.Tools', siteUrl: platformOrigin(), color: '#2f6f5e', textOnColor: '#ffffff',
    logoUrl: null, fromName: 'Prayer.Tools', fromLocal: 'my', replyTo: null, signature: {}, defaultLanguage: 'en'
  }
  const vars = { provider, minutes }
  const bodyText = emailT(lang, 'identity_link.body', vars)
  const body = heading(emailT(lang, 'identity_link.heading')) + paragraph(bodyText) + button(ctx, url, emailT(lang, 'identity_link.button'))
  return {
    subject: emailT(lang, 'identity_link.subject', vars),
    html: layout(ctx, lang, body, { reason: bodyText, hideMy: true }),
    text: `${emailT(lang, 'identity_link.heading')}\n\n${bodyText}\n\n${url}`
  }
}

