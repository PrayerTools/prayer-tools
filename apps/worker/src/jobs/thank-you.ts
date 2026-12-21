// End-of-campaign thank-you by email (and push when OneSignal is set). The campaign-wide job stores a
// cursor plus the ids sent in the current batch, so a retry never sends twice.
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { isSuppressed, suppressedAmong } from '@prayertools/shared/email/suppression'
import { logEmails, type EmailLogEntry } from '@prayertools/shared/email/log'
import { loadSiteMailContext, thankYouEmail, type SiteMailContext } from '@prayertools/shared/email/templates'
import { emailT } from '@prayertools/shared/i18n/email'
import { textIn } from '@prayertools/shared/translatable'
import { campaignSegment, loadCampaigns } from '@prayertools/shared/campaigns'
import { pickCurrentCampaign } from '@prayertools/shared/setup'
import { sitePath } from '@prayertools/shared/paths'
import { appReachedByEmail, thankYouAudience } from '@prayertools/shared/campaign-end'
import { nextStep, nextStepCampaign, prayingIn, type NextCampaign } from '@prayertools/shared/next-step'
import type { PtCampaignTable, PtSubscriptionTable } from '@prayertools/shared/db/schema'
import { sql, type Selectable } from 'kysely'
import { mailAddressOf, personLanguage, personLinks, siteMail, siteRow, type SiteRow } from '../mail'
import { mapPool } from '../util'
import { JobDeferred, JobError, requireString, type JobContext } from './registry'

type Campaign = Selectable<PtCampaignTable>
type Sub = Selectable<PtSubscriptionTable>

export const THANK_YOU_BATCH = 100
const SEND_CONCURRENCY = 10

interface Totals { prayers: number, seconds: number }

async function totalsFor(tx: Tx, campaignId: string, subIds: string[]): Promise<Map<string, Totals>> {
  if (subIds.length === 0) return new Map()
  const rows = await tx
    .selectFrom('pt_person_total')
    .select(['subscription_id', 'prayers', 'seconds'])
    .where('campaign_id', '=', campaignId)
    .where('subscription_id', 'in', subIds)
    .execute()
  return new Map(rows.map(r => [r.subscription_id, { prayers: Number(r.prayers), seconds: Number(r.seconds) }]))
}

function renderFor(mctx: SiteMailContext, site: SiteRow, campaign: Campaign, main: NextCampaign | null, sub: Sub, totals: Totals | undefined, personal: boolean, praying: boolean, segment: string | null) {
  const lang = personLanguage(sub.language, site)
  const links = personLinks(mctx, sub)
  const message = textIn(campaign.end_message, lang, site.default_language) || null
  const rendered = thankYouEmail(mctx, lang, {
    campaignName: campaign.name,
    personal,
    prayers: totals?.prayers ?? 0,
    minutes: Math.round((totals?.seconds ?? 0) / 60),
    message,
    next: nextStep(campaign, main, { lang, defaultLang: site.default_language, praying }),
    pageUrl: `${mctx.siteUrl}${sitePath({ lang, defaultLang: site.default_language, campaignSlug: segment })}`,
    manageUrl: links.manageUrl,
    unsubscribeUrl: links.unsubscribeUrl
  })
  return { rendered, links, lang }
}

function pushText(campaign: Campaign, site: SiteRow, lang: string, siteName: string, personal: boolean) {
  const vars = { site: siteName, campaign: campaign.name }
  return {
    heading: emailT(lang, 'thanks.heading'),
    body: textIn(campaign.end_message, lang, site.default_language) || emailT(lang, personal ? 'thanks.body_personal' : 'thanks.body', vars)
  }
}

// `main` is the campaign the thank-you invites people to, if any.
async function loadCampaign(tx: Tx, campaignId: string): Promise<{ campaign: Campaign, main: NextCampaign | null, site: SiteRow, mctx: SiteMailContext, orgId: string, segment: string | null }> {
  const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirst()
  if (!campaign) throw new JobError(`Campaign ${campaignId} not found`, false)
  const site = await siteRow(tx)
  if (!site) throw new JobError('Site not found', false)
  const campaigns = await loadCampaigns(tx)
  const main = nextStepCampaign(campaign, campaigns)
  // The campaign's own page path: none for the campaign on the site's root address.
  const segment = campaignSegment(campaign, pickCurrentCampaign(campaigns)?.campaign.id)
  return { campaign, main, site, mctx: await loadSiteMailContext(tx, campaign.org_id), orgId: campaign.org_id, segment }
}

interface Progress extends Record<string, unknown> {
  cursor: string | null
  batch_sent: string[]
  sent: number
  skipped: number
  push_cursor: string | null
  pushed: number
}

async function thankYou(ctx: JobContext, payload: Record<string, unknown>) {
  const campaignId = requireString(payload, 'campaignId')
  const orgId = ctx.job.org_id
  if (!orgId) throw new JobError('org_id is required', false)
  const saved = await ctx.progress<Progress>()
  const p: Progress = {
    cursor: saved.cursor ?? null,
    batch_sent: saved.batch_sent ?? [],
    sent: saved.sent ?? 0,
    skipped: saved.skipped ?? 0,
    push_cursor: saved.push_cursor ?? null,
    pushed: saved.pushed ?? 0
  }

  for (;;) {
    if (ctx.stopping()) {
      await ctx.saveProgress(p)
      throw new JobDeferred()
    }
    const batch = await withOrg(ctx.app, orgId, async (tx) => {
      const base = await loadCampaign(tx, campaignId)
      let q = thankYouAudience(tx, campaignId)
        .selectAll('s')
        .orderBy('s.id')
        .limit(THANK_YOU_BATCH)
      if (p.cursor) q = q.where('s.id', '>', p.cursor)
      const subs = await q.execute()
      const emails = new Map<string, string>()
      for (const s of subs) {
        const e = await mailAddressOf(tx, s)
        if (e) emails.set(s.id, e)
      }
      const suppressed = await suppressedAmong(tx, [...emails.values()], orgId)
      const totals = await totalsFor(tx, campaignId, subs.map(s => s.id))
      const praying = base.main ? await prayingIn(tx, base.main.id, subs.map(s => s.id)) : new Set<string>()
      return { ...base, subs, emails, suppressed, totals, praying }
    })
    if (batch.subs.length === 0) break

    const done = new Set(p.batch_sent)
    const sentLog: EmailLogEntry[] = []
    const results = await mapPool(batch.subs, SEND_CONCURRENCY, async (sub) => {
      if (done.has(sub.id)) return 'already'
      const to = batch.emails.get(sub.id)
      if (!to || batch.suppressed.has(to.trim().toLowerCase())) return 'skipped'
      const { rendered, links } = renderFor(batch.mctx, batch.site, batch.campaign, batch.main, sub, batch.totals.get(sub.id), false, batch.praying.has(sub.id), batch.segment)
      await ctx.sendMail(siteMail(batch.mctx, to, rendered, links.unsubscribeUrl))
      done.add(sub.id)
      sentLog.push({ subscriptionId: sub.id, kind: 'thank_you', subject: rendered.subject, campaignId })
      return 'sent'
    })
    await withOrg(ctx.app, orgId, tx => logEmails(tx, sentLog))
    let failure: unknown = null
    for (const r of results) {
      if (!r.ok) failure ??= r.error
      else if (r.value === 'sent') p.sent++
      else if (r.value === 'skipped') p.skipped++
    }
    if (failure) {
      p.batch_sent = [...done]
      await ctx.saveProgress(p)
      throw failure
    }
    p.cursor = batch.subs[batch.subs.length - 1]!.id
    p.batch_sent = []
    await ctx.saveProgress(p)
    ctx.log.info('thank_you.batch', { sent: p.sent, skipped: p.skipped })
  }

  if (ctx.push) await pushCampaign(ctx, orgId, campaignId, p)
  return { sent: p.sent, skipped: p.skipped, pushed: p.pushed }
}

// App users of the campaign, grouped by language, one notification per group.
// Someone who already finished it was thanked then.
async function pushCampaign(ctx: JobContext, orgId: string, campaignId: string, p: Progress): Promise<void> {
  for (;;) {
    const batch = await withOrg(ctx.app, orgId, async (tx) => {
      const base = await loadCampaign(tx, campaignId)
      let q = tx
        .selectFrom('pt_subscription as s')
        .innerJoin('pt_user_device as d', 'd.user_id', 's.user_id')
        .select(['s.id', 's.language', 'd.push_id'])
        .where('s.delivery', '=', 'app')
        .where('s.status', '<>', 'unsubscribed')
        .where('d.push_id', 'is not', null)
        .where(eb => eb.exists(eb.selectFrom('pt_commitment as c').select('c.id').whereRef('c.subscription_id', '=', 's.id').where('c.campaign_id', '=', campaignId).where('c.left_at', 'is', null).where('c.finished_at', 'is', null)))
        .orderBy('s.id')
        .limit(500)
      if (p.push_cursor) q = q.where('s.id', '>', p.push_cursor)
      return { ...base, rows: await q.execute() }
    })
    if (batch.rows.length === 0) return
    const byLang = new Map<string, string[]>()
    for (const r of batch.rows) {
      const lang = personLanguage(r.language, batch.site)
      byLang.set(lang, [...(byLang.get(lang) ?? []), r.push_id!])
    }
    for (const [lang, ids] of byLang) {
      const t = pushText(batch.campaign, batch.site, lang, batch.mctx.siteName, false)
      await ctx.push!({ pushIds: ids, heading: t.heading, body: t.body, data: { site: orgId, campaign: campaignId, kind: 'thank_you' } })
      p.pushed += ids.length
    }
    p.push_cursor = batch.rows[batch.rows.length - 1]!.id
    await ctx.saveProgress(p)
  }
}

async function thankYouPerson(ctx: JobContext, payload: Record<string, unknown>) {
  const subscriptionId = requireString(payload, 'subscriptionId')
  const campaignId = requireString(payload, 'campaignId')
  const orgId = ctx.job.org_id
  if (!orgId) throw new JobError('org_id is required', false)
  const done = await ctx.progress<{ email_done: boolean, push_done: boolean }>()
  const work = await withOrg(ctx.app, orgId, async (tx) => {
    const base = await loadCampaign(tx, campaignId)
    const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirst()
    if (!sub || sub.status === 'unsubscribed' || sub.anonymized_at) return null
    const kept = await tx.selectFrom('pt_commitment').select('id').where('subscription_id', '=', sub.id).where('campaign_id', '=', campaignId).where('left_at', 'is', null).executeTakeFirst()
    if (!kept) return null
    const totals = await totalsFor(tx, campaignId, [sub.id])
    const byEmail = sub.delivery === 'email'
      ? !!sub.verified_at
      : !!(await tx.selectFrom('pt_subscription as s').select('s.id').where('s.id', '=', sub.id).where(appReachedByEmail(sql.ref('s'), sql`AND EXISTS (
          SELECT 1 FROM pt_commitment wc WHERE wc.subscription_id = w.id AND wc.campaign_id = ${campaignId} AND wc.left_at IS NULL
        )`)).executeTakeFirst())
    const email = byEmail ? await mailAddressOf(tx, sub) : null
    const suppressed = email ? await isSuppressed(tx, email, orgId) : false
    const pushIds = sub.delivery === 'app' && sub.user_id
      ? (await tx.selectFrom('pt_user_device').select('push_id').where('user_id', '=', sub.user_id).where('push_id', 'is not', null).execute()).map(d => d.push_id!)
      : []
    const praying = base.main ? (await prayingIn(tx, base.main.id, [sub.id])).has(sub.id) : false
    return { ...base, sub, totals, praying, email: suppressed ? null : email, pushIds }
  })
  if (!work) return { skipped: 1 }
  let sent = 0
  let pushed = 0
  if (work.email && !done.email_done) {
    const { rendered, links } = renderFor(work.mctx, work.site, work.campaign, work.main, work.sub, work.totals.get(work.sub.id), true, work.praying, work.segment)
    await ctx.sendMail(siteMail(work.mctx, work.email, rendered, links.unsubscribeUrl))
    await ctx.saveProgress({ ...done, email_done: true })
    await withOrg(ctx.app, orgId, tx => logEmails(tx, [{ subscriptionId: work.sub.id, kind: 'thank_you', subject: rendered.subject, campaignId }]))
    sent = 1
  }
  if (work.pushIds.length && ctx.push && !done.push_done) {
    const t = pushText(work.campaign, work.site, personLanguage(work.sub.language, work.site), work.mctx.siteName, true)
    await ctx.push({ pushIds: work.pushIds, heading: t.heading, body: t.body, data: { site: orgId, campaign: campaignId, kind: 'thank_you' } })
    pushed = work.pushIds.length
  }
  return { sent, pushed }
}

export const thankYouHandlers = { thank_you: thankYou, thank_you_person: thankYouPerson }
