// Records a check-in (token stored hashed) and sends it in one org transaction, so a failed send leaves no row.
// Web sign-ups get an email. App users get a push, and the email too once signed in, unless their web
// subscription on the site gets one.
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { sql } from 'kysely'
import { appReachedByEmail } from '@prayertools/shared/campaign-end'
import { emailT } from '@prayertools/shared/i18n/email'
import { isSuppressed } from '@prayertools/shared/email/suppression'
import { logEmails } from '@prayertools/shared/email/log'
import { checkinEmail, loadSiteMailContext } from '@prayertools/shared/email/templates'
import type { CheckinKind } from '@prayertools/shared/db/schema'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { mailAddressOf, personLanguage, personLinks, siteMail, siteRow } from '../mail'
import { JobError, requireString, type JobContext } from './registry'

const KINDS: CheckinKind[] = ['checkin', 'reminder', 'manual']

export function checkinUrls(siteUrl: string, token: string) {
  return {
    yes: `${siteUrl}/checkin/${token}/yes`,
    sometimes: `${siteUrl}/checkin/${token}/sometimes`,
    no: `${siteUrl}/checkin/${token}/no`
  }
}

// What the app opens from the push: the campaign the person signed up to last.
async function pushData(tx: Tx, orgId: string, subscriptionId: string): Promise<Record<string, string>> {
  const org = await tx.selectFrom('orgs').select('slug').where('id', '=', orgId).executeTakeFirstOrThrow()
  const campaign = await tx
    .selectFrom('pt_commitment as c')
    .innerJoin('pt_campaign as k', 'k.id', 'c.campaign_id')
    .select('k.slug')
    .where('c.subscription_id', '=', subscriptionId)
    .where('c.left_at', 'is', null)
    .where('k.ended_at', 'is', null)
    .orderBy('c.created_at', 'desc')
    .executeTakeFirst()
  return { kind: 'checkin', site: orgId, site_slug: org.slug, ...(campaign ? { campaign_slug: campaign.slug } : {}) }
}

export async function checkinEmailJob(ctx: JobContext, payload: Record<string, unknown>) {
  const subscriptionId = requireString(payload, 'subscriptionId')
  const kind = payload.kind as CheckinKind
  if (!KINDS.includes(kind)) throw new JobError(`Unknown check-in kind ${String(kind)}`, false)
  const orgId = ctx.job.org_id
  if (!orgId) throw new JobError('org_id is required', false)
  if ((await ctx.progress<{ sent: boolean }>()).sent) return { already: true }

  return await withOrg(ctx.app, orgId, async (tx) => {
    const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirst()
    if (!sub || sub.anonymized_at || (sub.delivery === 'email' && !sub.verified_at)) return { skipped: 'not_eligible' }
    // Automatic check-ins go only to active people; a manual one may reach
    // an inactive person, never an unsubscribed one.
    if (kind === 'manual' ? sub.status === 'unsubscribed' : sub.status !== 'active') return { skipped: 'status' }
    const app = sub.delivery === 'app'
    const byEmail = !app || !!(await tx.selectFrom('pt_subscription as s').select('s.id').where('s.id', '=', sub.id).where(appReachedByEmail(sql.ref('s'))).executeTakeFirst())
    const address = byEmail ? await mailAddressOf(tx, sub) : null
    const email = address && !(await isSuppressed(tx, address, orgId)) ? address : null
    const pushIds = app && ctx.push && sub.user_id
      ? (await tx.selectFrom('pt_user_device').select('push_id').where('user_id', '=', sub.user_id).where('push_id', 'is not', null).execute()).map(d => d.push_id!)
      : []
    if (!email && !pushIds.length) return { skipped: address ? 'suppressed' : 'no_email' }
    const site = await siteRow(tx)
    if (!site) return { skipped: 'no_site' }

    const token = randomToken(24)
    const row = await tx
      .insertInto('pt_checkin')
      .values({ subscription_id: sub.id, kind, token_hash: hashToken(token), sent_at: ctx.now() })
      .returning('id')
      .executeTakeFirstOrThrow()
    const mctx = await loadSiteMailContext(tx, orgId)
    const lang = personLanguage(sub.language, site)
    const links = personLinks(mctx, sub)
    const rendered = checkinEmail(mctx, lang, { ...checkinUrls(mctx.siteUrl, token), ...links }, { reminder: kind === 'reminder' })
    if (email) {
      await ctx.sendMail(siteMail(mctx, email, rendered, links.unsubscribeUrl))
      await logEmails(tx, [{ subscriptionId: sub.id, kind: 'checkin', subject: rendered.subject, sentAt: ctx.now() }])
    }
    if (pushIds.length) {
      try {
        await ctx.push!({ pushIds, heading: emailT(lang, 'checkin.heading'), body: emailT(lang, 'checkin.body', { site: mctx.siteName }), data: await pushData(tx, orgId, sub.id) })
      } catch (err) {
        // With the email out, a retry would send it twice.
        if (!email) throw err
        ctx.log.error('checkin.push_failed', { site: orgId, err })
      }
    }
    await ctx.saveProgress({ sent: true, checkin_id: row.id })
    return { checkin_id: row.id }
  })
}
