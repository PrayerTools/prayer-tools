// Tells every Prayer.Tools operator, in English, that a site's marketing email
// paused itself for a high complaint or unsubscribe rate.
import { platformConfig, platformOrigin } from '@prayertools/shared/config'
import { button, layout, paragraph, type Rendered, type SiteMailContext } from '@prayertools/shared/email/templates'
import { escapeHtml } from '@prayertools/shared/tiptap'
import { PT_STREAMS } from '@prayertools/shared/email/mail'
import { requireString, type JobContext } from './registry'

const REASONS: Record<string, string> = {
  complaint_rate: 'too many recipients marked its email as spam',
  unsubscribe_rate: 'an unusually large share of recipients unsubscribed'
}

export function marketingPauseEmail(d: { siteName: string, siteSlug: string, reason: string, rate: number, emails: number }): Rendered {
  const ctx: SiteMailContext = {
    orgId: '', slug: '', siteName: 'Prayer.Tools', siteUrl: platformOrigin(), color: '#2f6f5e', textOnColor: '#ffffff',
    logoUrl: null, fromName: 'Prayer.Tools', fromLocal: 'noreply', replyTo: null, signature: {}, defaultLanguage: 'en'
  }
  const url = `${platformConfig().adminUrl}/admin/pt/email`
  const why = REASONS[d.reason] ?? d.reason
  const intro = `Email from ${d.siteName} (${d.siteSlug}) paused itself because ${why} this week (${(d.rate * 100).toFixed(1)}%). ${d.emails === 1 ? 'One email is' : `${d.emails} emails are`} on hold.`
  const body = `<h1 style="margin:0 0 16px;font-size:22px;line-height:1.3;">${escapeHtml(d.siteName)}'s email paused</h1>`
    + paragraph(intro)
    + paragraph('Check what the site sent, and pause the site\'s email if it was misused.')
    + button(ctx, url, 'Open site email')
  return {
    subject: `Email paused on ${d.siteName}`,
    html: layout(ctx, 'en', body, { reason: 'You are receiving this because you are a Prayer.Tools operator.', hideMy: true }),
    text: `${intro}\n\nCheck what the site sent, and pause the site's email if it was misused.\n\nOpen site email: ${url}`
  }
}

export async function marketingPauseAlertJob(ctx: JobContext, payload: Record<string, unknown>) {
  const reason = requireString(payload, 'reason')
  const orgId = ctx.job.org_id
  if (!orgId) return { skipped: 'no_org' }
  const org = await ctx.admin.selectFrom('orgs').select(['name', 'slug']).where('id', '=', orgId).executeTakeFirst()
  if (!org) return { skipped: 'no_org' }
  const operators = await ctx.admin.selectFrom('users').select('email')
    .where('is_admin', '=', true).where('email', 'is not', null)
    .$narrowType<{ email: string }>().execute()
  const progress = await ctx.progress<{ sent: string[] }>()
  const sent = new Set(progress.sent ?? [])
  const rendered = marketingPauseEmail({ siteName: org.name, siteSlug: org.slug, reason, rate: Number(payload.rate) || 0, emails: Number(payload.emails) || 0 })
  for (const { email } of operators) {
    if (sent.has(email)) continue
    await ctx.sendMail({ stream: PT_STREAMS.platform.id, orgId, to: email, fromName: 'Prayer.Tools', fromLocal: 'noreply', subject: rendered.subject, html: rendered.html, text: rendered.text })
    sent.add(email)
    await ctx.saveProgress({ sent: [...sent] })
  }
  return { recipients: operators.length }
}
