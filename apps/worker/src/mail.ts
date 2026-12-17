// Language choice, personal links and the envelope for site emails to intercessors.
import type { Tx } from '@prayertools/shared/db/scope'
import { PT_STREAMS, type OutgoingMail } from '@prayertools/shared/email/mail'
import type { Rendered, SiteMailContext } from '@prayertools/shared/email/templates'
import { primaryEmailOf } from '@prayertools/shared/crm'
import { subscriptionEmail } from '@prayertools/shared/subscriptions'
import { manageUrl, unsubscribeUrl } from '@prayertools/shared/links'

export interface SiteRow {
  status: 'draft' | 'published' | 'archived'
  languages: string[]
  default_language: string
  settings: Record<string, unknown>
}

export async function siteRow(tx: Tx): Promise<SiteRow | null> {
  const row = await tx.selectFrom('pt_site').select(['status', 'languages', 'default_language', 'settings']).executeTakeFirst()
  return row ? { ...row, settings: (row.settings ?? {}) as Record<string, unknown> } : null
}

// The person's language when the site still offers it, else the site default.
export function personLanguage(language: string | null | undefined, site: Pick<SiteRow, 'languages' | 'default_language'>): string {
  return language && site.languages.includes(language) ? language : site.default_language
}

export function personLinks(ctx: SiteMailContext, sub: { id: string, manage_version: number }): { manageUrl: string, unsubscribeUrl: string } {
  return {
    manageUrl: manageUrl(ctx.siteUrl, ctx.orgId, sub.id, sub.manage_version),
    unsubscribeUrl: unsubscribeUrl(ctx.siteUrl, ctx.orgId, sub.id)
  }
}

// The site's mail to one intercessor, on the site stream.
export function siteMail(ctx: SiteMailContext, to: string, rendered: Rendered, unsubscribe: string | null): OutgoingMail {
  return {
    stream: PT_STREAMS.site.id,
    orgId: ctx.orgId,
    to,
    fromName: ctx.fromName,
    fromLocal: ctx.fromLocal,
    replyTo: ctx.replyTo ?? undefined,
    subject: rendered.subject,
    html: rendered.html,
    text: rendered.text,
    unsubscribeUrl: unsubscribe ?? undefined
  }
}

// The address a subscription's mail goes to: its contact's, or for an app
// subscription the account's it is signed in to.
export async function mailAddressOf(tx: Tx, sub: { delivery: string, user_id: string | null, contact_id: string | null, verified_at: Date | string | null }): Promise<string | null> {
  if (sub.delivery === 'app') return await subscriptionEmail(tx, sub as Parameters<typeof subscriptionEmail>[1])
  return sub.contact_id ? (await primaryEmailOf(tx, sub.contact_id))?.email ?? null : null
}
