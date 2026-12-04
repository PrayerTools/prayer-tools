// Imported signups still waiting for their confirmation email: finding them
// across sites, and queuing the email for one inside its site.
import type { Db, Tx } from '@prayertools/shared/db/scope'
import { normalizeEmail, primaryEmailOf } from '@prayertools/shared/crm'
import { VERIFY_TOKEN_DAYS } from '@prayertools/shared/subscriptions'
import { verificationEmail, type SiteMailContext } from '@prayertools/shared/email/templates'
import { enqueuePtMail, PT_STREAMS } from '@prayertools/shared/email/mail'
import { logEmails } from '@prayertools/shared/email/log'
import { hashToken, randomToken } from '@prayertools/shared/tokens'

const WINDOW_MS = VERIFY_TOKEN_DAYS * 86_400_000

// Subscriptions created before this are past their confirmation window: the
// nightly cleanup deletes them while unconfirmed.
export function windowStart(now: Date): Date {
  return new Date(now.getTime() - WINDOW_MS)
}

// `--sites a,b` as slugs; null when no site is named.
export function parseSites(arg: string | undefined): string[] | null {
  const slugs = [...new Set((arg ?? '').split(',').map(s => s.trim().toLowerCase()).filter(Boolean))]
  return slugs.length ? slugs : null
}

// Env the script can't run without. Queuing renders site links and seals the
// mail for the outbox, as the public server does.
export function missingEnv(env: Record<string, string | undefined>, send: boolean): string[] {
  const names = ['DATABASE_URL', 'APP_DATABASE_URL', 'PT_SITE_BASE_HOST', ...(send ? ['MAIL_OUTBOX_PUBLIC_KEY', 'PT_SECRET'] : [])]
  return names.filter(n => !env[n])
}

export interface PendingRow { id: string, orgId: string, slug: string, createdAt: Date }

// A site's waiting subscriptions, and when the first of them leaves its window.
export interface PendingSite { orgId: string, slug: string, ids: string[], closes: Date }

export function bySite(rows: PendingRow[]): PendingSite[] {
  const sites = new Map<string, PendingSite>()
  for (const r of rows) {
    const closes = new Date(r.createdAt.getTime() + WINDOW_MS)
    const site = sites.get(r.orgId)
    if (!site) sites.set(r.orgId, { orgId: r.orgId, slug: r.slug, ids: [r.id], closes })
    else {
      site.ids.push(r.id)
      if (closes < site.closes) site.closes = closes
    }
  }
  return [...sites.values()].sort((a, b) => a.slug.localeCompare(b.slug))
}

// Unconfirmed email subscriptions inside their window that hold no
// confirmation link and have no confirmation email logged. A signup on v3 gets
// its link in the transaction that creates it, so these are imported ones.
export async function findPending(db: Db, now: Date, slugs: string[] | null): Promise<PendingRow[]> {
  let q = db.selectFrom('pt_subscription as s')
    .innerJoin('orgs as o', 'o.id', 's.org_id')
    .select(['s.id', 's.org_id', 'o.slug', 's.created_at'])
    .where('s.verified_at', 'is', null)
    .where('s.delivery', '=', 'email')
    .where('s.status', '=', 'active')
    .where('s.verify_token_hash', 'is', null)
    .where('s.created_at', '>=', windowStart(now))
    .where(eb => eb.not(eb.exists(eb.selectFrom('pt_email_log as l').select('l.id').whereRef('l.subscription_id', '=', 's.id').where('l.kind', '=', 'verify'))))
  if (slugs) q = q.where('o.slug', 'in', slugs)
  const rows = await q.orderBy('o.slug').orderBy('s.created_at').execute()
  return rows.map(r => ({ id: r.id, orgId: r.org_id, slug: r.slug, createdAt: new Date(r.created_at) }))
}

// Gives one subscription a confirmation link valid for VERIFY_TOKEN_DAYS,
// queues the email in its language and logs it. Runs inside the site's org.
// The link is claimed in one update, so a subscription confirmed or given a
// link since it was found is left alone; returns whether the email was queued.
export async function queueConfirmation(tx: Tx, mail: SiteMailContext, subscriptionId: string, now: Date): Promise<boolean> {
  const sub = await tx.selectFrom('pt_subscription').select(['contact_id', 'language']).where('id', '=', subscriptionId).executeTakeFirst()
  const email = sub?.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
  if (!sub || !email) return false
  const token = randomToken(24)
  const claimed = await tx.updateTable('pt_subscription')
    .set({ verify_token_hash: hashToken(token), verify_expires_at: new Date(now.getTime() + WINDOW_MS), verify_email: normalizeEmail(email.email).normalized })
    .where('id', '=', subscriptionId)
    .where('verified_at', 'is', null)
    .where('verify_token_hash', 'is', null)
    .returning('id')
    .executeTakeFirst()
  if (!claimed) return false
  const rendered = verificationEmail(mail, sub.language, `${mail.siteUrl}/verify/${token}`)
  await enqueuePtMail(tx, { stream: PT_STREAMS.confirmations.id, orgId: mail.orgId, to: email.email, fromName: mail.fromName, fromLocal: mail.fromLocal, replyTo: mail.replyTo ?? undefined, subject: rendered.subject, html: rendered.html, text: rendered.text })
  await logEmails(tx, [{ subscriptionId, kind: 'verify', subject: rendered.subject }])
  return true
}
