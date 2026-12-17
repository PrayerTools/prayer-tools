// Email series (packages/shared/src/email/series.ts): the sweep that sends
// each enrollment's next email at 9am local time, and the job that starts
// champions on a series when they create a campaign. Due enrollments and the
// person's series emails on other sites are found on the admin connection;
// everything else happens inside one org at a time.
import { sql } from 'kysely'
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { pgArray } from '@prayertools/shared/db/json'
import { addDays, localDateOf, toIsoDate } from '@prayertools/shared/dates'
import { accountById } from '@prayertools/shared/accounts'
import { platformConfig } from '@prayertools/shared/config'
import { linkContactToAccount } from '@prayertools/shared/accounts'
import { primaryEmailOf, upsertContact } from '@prayertools/shared/crm'
import { campaignSegment, campaignUrl, loadCampaigns } from '@prayertools/shared/campaigns'
import { pickCurrentCampaign } from '@prayertools/shared/setup'
import { isSuppressed } from '@prayertools/shared/email/suppression'
import { MailNotSent, PT_STREAMS, type OutgoingMail } from '@prayertools/shared/email/mail'
import { loadOrgMailContext, loadSiteMailContext } from '@prayertools/shared/email/templates'
import { logEmails } from '@prayertools/shared/email/log'
import { championSeriesStopUrl, manageUrl, prayUrl, seriesStopUrl, unsubscribeUrl } from '@prayertools/shared/links'
import { championAdminLinks, firstName, isSeriesKey, pickSeriesEmail, renderSeriesEmail, SERIES, seriesDateLabel, seriesPurpose, seriesSendAt, type SeriesDef, type SeriesVars } from '@prayertools/shared/email/series'
import { championSeriesState, seriesDates, seriesOfCampaign, seriesSchedule, startChampionSeries, type SeriesCampaign } from '@prayertools/shared/email/series-enroll'
import { seriesCommon, seriesText } from '@prayertools/shared/i18n/email-series'
import { siteUrlFor } from '@prayertools/shared/site'
import { UI_LANGUAGES } from '@prayertools/shared/languages'
import type { Goal } from '@prayertools/shared/db/schema'
import type { WorkerContext } from './context'
import type { Logger } from './log'
import { personLanguage, siteMail, siteRow } from './mail'
import { ensureStaffOrg } from '@prayertools/shared/staff-org'
import { groupBy, HOUR } from './util'
import { requireString, type JobContext } from './jobs/registry'

const CLAIM_LEASE_MINUTES = 10
// Never two series emails to one person this close together, across sites.
const MIN_GAP_MS = 20 * HOUR

export type SeriesOutcome = 'sent' | 'waiting' | 'deferred' | 'finished' | 'stopped' | 'skipped' | 'changed' | 'failed'

interface Claimed {
  id: string
  org_id: string
  user_id: string
  series: string
  period: string
  campaign_org_id: string
  campaign_id: string
  next_at: Date
  created_at: Date
}

export async function claimDueSeries(ctx: WorkerContext, now: Date, limit: number): Promise<Claimed[]> {
  const res = await sql<Claimed>`
    WITH due AS (
      SELECT e.id FROM pt_series_enrollment e
      WHERE e.next_at IS NOT NULL AND e.next_at <= ${now}::timestamptz
        AND (e.claimed_at IS NULL OR e.claimed_at < ${now}::timestamptz - make_interval(mins => ${CLAIM_LEASE_MINUTES}))
      ORDER BY e.next_at, e.created_at, e.id
      LIMIT ${limit}
      FOR UPDATE SKIP LOCKED
    )
    UPDATE pt_series_enrollment e SET claimed_at = ${now}::timestamptz
    FROM due WHERE e.id = due.id
    RETURNING e.id::text AS id, e.org_id::text AS org_id, e.user_id::text AS user_id, e.series, e.period,
      e.campaign_org_id::text AS campaign_org_id, e.campaign_id::text AS campaign_id, e.next_at, e.created_at
  `.execute(ctx.admin)
  // RETURNING doesn't keep the claim's order: oldest enrollment first when several are due together.
  return res.rows
    .map(r => ({ ...r, next_at: new Date(r.next_at), created_at: new Date(r.created_at) }))
    .sort((a, b) => a.next_at.getTime() - b.next_at.getTime() || a.created_at.getTime() - b.created_at.getTime() || a.id.localeCompare(b.id))
}

// General series still running for someone who has since started a Ramadan
// series of the same audience, on any site, stop.
export async function stopReplacedGeneral(ctx: WorkerContext, now: Date, log: Logger): Promise<number> {
  let n = 0
  const failed: string[] = []
  for (let batch = 0; batch < 20; batch++) {
    const res = await sql<{ id: string, org_id: string }>`
      SELECT g.id::text AS id, g.org_id::text AS org_id FROM pt_series_enrollment g
      WHERE g.next_at IS NOT NULL AND g.series LIKE 'general-%'
        AND g.org_id <> ALL(${pgArray(failed, 'uuid')})
        AND EXISTS (
          SELECT 1 FROM pt_series_enrollment r
          WHERE r.user_id = g.user_id AND r.series = replace(g.series, 'general-', 'ramadan-')
            AND r.created_at > g.created_at AND r.stopped_at IS NULL
        )
      ORDER BY g.created_at
      LIMIT 1000
    `.execute(ctx.admin)
    for (const [orgId, rows] of groupBy(res.rows, r => r.org_id)) {
      try {
        await withOrg(ctx.app, orgId, async (tx) => {
          const r = await tx.updateTable('pt_series_enrollment')
            .set({ next_at: null, claimed_at: null, stopped_at: now, stop_reason: 'ramadan' })
            .where('id', 'in', rows.map(x => x.id))
            .executeTakeFirst()
          n += Number(r.numUpdatedRows ?? 0)
        })
      } catch (err) {
        failed.push(orgId)
        log.error('series.replace_failed', { site: orgId, err })
      }
    }
    if (res.rows.length < 1000) break
  }
  return n
}

// The person's series emails on every site, for the repeat rule and the
// one-a-day limit.
async function ledgerOf(ctx: WorkerContext, userId: string, period: string): Promise<{ received: Set<string>, lastAt: Date | null }> {
  const rows = await ctx.admin.selectFrom('pt_series_sent').select(['email_id', 'period', 'sent_at']).where('user_id', '=', userId).execute()
  let lastAt: Date | null = null
  for (const r of rows) if (!lastAt || r.sent_at > lastAt) lastAt = r.sent_at
  return { received: new Set(rows.filter(r => r.period === period).map(r => r.email_id)), lastAt }
}

type Enrollment = Awaited<ReturnType<typeof loadEnrollment>>

async function loadEnrollment(tx: Tx, c: Claimed) {
  const e = await tx.selectFrom('pt_series_enrollment').selectAll().where('id', '=', c.id).executeTakeFirst()
  return e && e.next_at && e.next_at.getTime() === c.next_at.getTime() ? e : null
}

async function stop(tx: Tx, id: string, reason: string, now: Date): Promise<'stopped'> {
  await tx.updateTable('pt_series_enrollment').set({ next_at: null, claimed_at: null, stopped_at: now, stop_reason: reason }).where('id', '=', id).execute()
  return 'stopped'
}

async function reschedule(tx: Tx, id: string, position: number, nextAt: Date | null, now: Date, extra: { last_sent_on?: string } = {}): Promise<void> {
  await tx.updateTable('pt_series_enrollment')
    .set({ position, next_at: nextAt, claimed_at: null, finished_at: nextAt ? null : now, ...extra })
    .where('id', '=', id)
    .execute()
}

async function optedOut(tx: Tx, channelIds: string[], purpose: string): Promise<boolean> {
  if (!channelIds.length) return false
  const row = await tx.selectFrom('crm_channel_consents').select('id')
    .where('channel_id', 'in', channelIds).where('purpose', '=', purpose).where('status', '=', 'opt_out')
    .executeTakeFirst()
  return !!row
}

interface Ready {
  mail: OutgoingMail
  index: number
  today: string
  sentId: string
  campaign: Pick<SeriesCampaign, 'start_date' | 'end_date'>
  log: { subscriptionId: string, subject: string, campaignId: string } | null
}

type Step = { outcome: Exclude<SeriesOutcome, 'sent' | 'failed'> } | { outcome: 'send', ready: Ready }

// Everything up to the send, inside the sending org: what's next, the
// one-a-day limit, and the reservation that keeps the email from going twice.
async function pickAndReserve(
  tx: Tx, e: NonNullable<Enrollment>, def: SeriesDef, campaign: SeriesCampaign, now: Date,
  ledger: { received: Set<string>, lastAt: Date | null }, sentThisRun: boolean,
  build: (emailId: string) => Promise<Omit<Ready, 'index' | 'today' | 'sentId' | 'campaign'> | null>
): Promise<Step> {
  const today = localDateOf(now, e.timezone)
  const dates = seriesDates(toIsoDate(e.joined_on)!, campaign)
  const lastSentOn = toIsoDate(e.last_sent_on)
  const pick = pickSeriesEmail(def, dates, e.position, lastSentOn, today, ledger.received)
  if (pick.kind === 'done') {
    await reschedule(tx, e.id, def.emails.length, null, now)
    return { outcome: 'finished' }
  }
  if (pick.kind === 'wait') {
    await reschedule(tx, e.id, pick.index, seriesSendAt(pick.on, e.timezone), now)
    return { outcome: 'waiting' }
  }
  if (sentThisRun || (ledger.lastAt && now.getTime() - ledger.lastAt.getTime() < MIN_GAP_MS)) {
    await reschedule(tx, e.id, pick.index, seriesSendAt(addDays(today, 1), e.timezone), now)
    return { outcome: 'deferred' }
  }
  const emailId = def.emails[pick.index]!.id
  const reserved = await tx.insertInto('pt_series_sent')
    .values({ enrollment_id: e.id, user_id: e.user_id, email_id: emailId, period: e.period, sent_at: now })
    .onConflict(oc => oc.doNothing())
    .returning('id')
    .executeTakeFirst()
  // Another sweep is sending this email: leave the enrollment claimed for it.
  if (!reserved) return { outcome: 'changed' }
  const built = await build(emailId)
  if (!built) {
    await tx.deleteFrom('pt_series_sent').where('id', '=', reserved.id).execute()
    const next = seriesSchedule(def, dates, pick.index + 1, lastSentOn, e.timezone)
    await reschedule(tx, e.id, next.position, next.nextAt, now)
    return { outcome: 'skipped' }
  }
  return { outcome: 'send', ready: { ...built, index: pick.index, today, sentId: reserved.id, campaign } }
}

async function prepareIntercessor(ctx: WorkerContext, c: Claimed, def: SeriesDef, now: Date, ledger: { received: Set<string>, lastAt: Date | null }, sentThisRun: boolean): Promise<Step> {
  return await withOrg(ctx.app, c.org_id, async (tx) => {
    const e = await loadEnrollment(tx, c)
    if (!e) return { outcome: 'changed' }
    const sub = e.subscription_id ? await tx.selectFrom('pt_subscription').selectAll().where('id', '=', e.subscription_id).executeTakeFirst() : null
    if (!sub || (sub.status !== 'active' && sub.status !== 'completed') || sub.delivery !== 'email' || !sub.verified_at || sub.anonymized_at) return { outcome: await stop(tx, e.id, 'unsubscribed', now) }
    const praying = await tx.selectFrom('pt_commitment').select('id').where('subscription_id', '=', sub.id).where('campaign_id', '=', e.campaign_id).where('left_at', 'is', null).executeTakeFirst()
    if (!praying) return { outcome: await stop(tx, e.id, 'left', now) }
    const campaigns = await loadCampaigns(tx)
    const campaign = campaigns.find(k => k.id === e.campaign_id)
    if (!campaign) return { outcome: await stop(tx, e.id, 'campaign_deleted', now) }
    const site = await siteRow(tx)
    const org = await tx.selectFrom('orgs').select('suspended_at').where('id', '=', c.org_id).executeTakeFirst()
    if (!site || site.status === 'archived' || !org) return { outcome: await stop(tx, e.id, 'site_closed', now) }
    const email = sub.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
    if (!email) return { outcome: await stop(tx, e.id, 'no_email', now) }
    if (await optedOut(tx, [email.channelId], seriesPurpose('intercessor'))) return { outcome: await stop(tx, e.id, 'stopped_by_person', now) }
    if (org.suspended_at) {
      await reschedule(tx, e.id, e.position, seriesSendAt(addDays(localDateOf(now, e.timezone), 1), e.timezone), now)
      return { outcome: 'deferred' }
    }

    return await pickAndReserve(tx, e, def, campaign, now, ledger, sentThisRun, async (emailId) => {
      if (await isSuppressed(tx, email.email, c.org_id)) return null
      const mctx = await loadSiteMailContext(tx, c.org_id)
      const lang = personLanguage(sub.language, site)
      const current = pickCurrentCampaign(campaigns)?.campaign.id ?? null
      const contact = await tx.selectFrom('records_entries').select('name').where('id', '=', sub.contact_id!).executeTakeFirst()
      const stopUrl = seriesStopUrl(mctx.siteUrl, c.org_id, sub.id)
      const manage = manageUrl(mctx.siteUrl, c.org_id, sub.id, sub.manage_version)
      const vars: SeriesVars = {
        name: firstName(contact?.name),
        site: mctx.siteName,
        campaign: campaign.name,
        starts_on: seriesDateLabel(campaign.start_date, seriesText(lang, emailId)?.lang ?? 'en'),
        pray_url: prayUrl(mctx.siteUrl, campaignSegment(campaign, current), null, lang === site.default_language ? null : lang, c.org_id, sub.id),
        share_url: `${campaignUrl(mctx.siteUrl, campaign, current)}?invite=${encodeURIComponent(sub.referral_code ?? '')}`,
        story_url: `${mctx.siteUrl}/story`,
        manage_url: manage,
        goal: campaign.goal
      }
      const rendered = renderSeriesEmail(mctx, lang, emailId, vars, {
        manageUrl: manage,
        stopSeriesUrl: stopUrl,
        unsubscribeUrl: unsubscribeUrl(mctx.siteUrl, c.org_id, sub.id)
      })
      return { mail: siteMail(mctx, email.email, rendered, stopUrl), log: { subscriptionId: sub.id, subject: rendered.subject, campaignId: campaign.id } }
    })
  })
}

interface ChampionSite {
  slug: string
  name: string
  siteUrl: string
  campaign: SeriesCampaign & { name: string, goal: Goal }
}

// The champion's campaign and site, read inside the site's org.
async function championSite(ctx: WorkerContext, c: Pick<Claimed, 'campaign_org_id' | 'campaign_id'>): Promise<ChampionSite | null> {
  return await withOrg(ctx.app, c.campaign_org_id, async (tx) => {
    const org = await tx.selectFrom('orgs').select(['slug', 'name']).where('id', '=', c.campaign_org_id).executeTakeFirst()
    const site = await tx.selectFrom('pt_site').select(['status']).executeTakeFirst()
    const campaign = await tx.selectFrom('pt_campaign').select(['id', 'name', 'goal', 'template_key', 'start_date', 'end_date', 'timezone']).where('id', '=', c.campaign_id).executeTakeFirst()
    if (!org || !site || site.status === 'archived' || !campaign) return null
    return {
      slug: org.slug,
      name: org.name,
      siteUrl: await siteUrlFor(tx, c.campaign_org_id, org.slug),
      campaign: { ...campaign, start_date: toIsoDate(campaign.start_date), end_date: toIsoDate(campaign.end_date) }
    }
  })
}

// The series follows a campaign the champion still has: its own while they
// are on that site, else their newest other campaign in the same series.
async function championTarget(ctx: WorkerContext, c: Claimed): Promise<{ site: ChampionSite, moveTo: { orgId: string, campaignId: string } | null } | null> {
  const member = await ctx.admin.selectFrom('memberships').select('id').where('org_id', '=', c.campaign_org_id).where('user_id', '=', c.user_id).executeTakeFirst()
  const own = member ? await championSite(ctx, c) : null
  if (own) return { site: own, moveTo: null }
  const others = await ctx.admin
    .selectFrom('pt_campaign as k')
    .innerJoin('memberships as m', 'm.org_id', 'k.org_id')
    .innerJoin('pt_site as s', 's.org_id', 'k.org_id')
    .select(['k.id', 'k.org_id', 'k.template_key', 'k.start_date', 'k.end_date', 'k.timezone'])
    .where('m.user_id', '=', c.user_id)
    .where('s.status', '!=', 'archived')
    .where('k.id', '!=', c.campaign_id)
    .orderBy('k.created_at', 'desc')
    .execute()
  for (const k of others) {
    const { def, period } = seriesOfCampaign('champion', k)
    if (def.key !== c.series || period !== c.period) continue
    const site = await championSite(ctx, { campaign_org_id: k.org_id, campaign_id: k.id })
    if (site) return { site, moveTo: { orgId: k.org_id, campaignId: k.id } }
  }
  return null
}

async function prepareChampion(ctx: WorkerContext, c: Claimed, def: SeriesDef, now: Date, ledger: { received: Set<string>, lastAt: Date | null }, sentThisRun: boolean): Promise<Step> {
  const target = await championTarget(ctx, c)
  return await withOrg(ctx.app, c.org_id, async (tx) => {
    const e = await loadEnrollment(tx, c)
    if (!e) return { outcome: 'changed' }
    if (!target) return { outcome: await stop(tx, e.id, 'no_campaign', now) }
    const { site, moveTo } = target
    if (moveTo) await tx.updateTable('pt_series_enrollment').set({ campaign_org_id: moveTo.orgId, campaign_id: moveTo.campaignId }).where('id', '=', e.id).execute()
    const account = await accountById(tx, e.user_id)
    if (!account?.email) return { outcome: await stop(tx, e.id, 'no_email', now) }
    if (await championSeriesState(tx, e.user_id, account.email) === false) return { outcome: await stop(tx, e.id, 'stopped_by_person', now) }

    return await pickAndReserve(tx, e, def, site.campaign, now, ledger, sentThisRun, async (emailId) => {
      if (await isSuppressed(tx, account.email!, c.org_id)) return null
      const mctx = await loadOrgMailContext(tx, c.org_id)
      const lang = account.language ?? 'en'
      const stopUrl = championSeriesStopUrl(c.org_id, e.user_id)
      const vars: SeriesVars = {
        name: firstName(account.display_name),
        site: site.name,
        campaign: site.campaign.name,
        starts_on: seriesDateLabel(toIsoDate(site.campaign.start_date), seriesText(lang, emailId)?.lang ?? 'en'),
        story_url: `${site.siteUrl}/story`,
        campaign_url: site.siteUrl,
        goal: site.campaign.goal,
        ui_languages: UI_LANGUAGES.length,
        ...championAdminLinks(platformConfig().adminUrl, site.slug)
      }
      const rendered = renderSeriesEmail(mctx, lang, emailId, vars, { stopSeriesUrl: stopUrl, reason: seriesCommon(lang).champion_reason })
      const mail: OutgoingMail = {
        stream: PT_STREAMS.platform.id,
        orgId: c.org_id,
        to: account.email!,
        fromName: mctx.fromName,
        fromLocal: mctx.fromLocal,
        replyTo: mctx.replyTo ?? undefined,
        subject: rendered.subject,
        html: rendered.html,
        text: rendered.text,
        unsubscribeUrl: stopUrl
      }
      return { mail, log: null }
    })
  })
}

async function handleOne(ctx: WorkerContext, c: Claimed, now: Date, sentThisRun: boolean, log: Logger): Promise<SeriesOutcome> {
  if (!isSeriesKey(c.series)) {
    await withOrg(ctx.app, c.org_id, tx => stop(tx, c.id, 'unknown_series', now))
    return 'stopped'
  }
  const def = SERIES[c.series]
  const ledger = await ledgerOf(ctx, c.user_id, c.period)
  const step = def.audience === 'intercessor'
    ? await prepareIntercessor(ctx, c, def, now, ledger, sentThisRun)
    : await prepareChampion(ctx, c, def, now, ledger, sentThisRun)
  if (step.outcome !== 'send') return step.outcome
  const { mail, index, today, sentId, campaign } = step.ready
  try {
    const res = await ctx.sendMail(mail)
    if (res.status === 'suppressed') {
      await withOrg(ctx.app, c.org_id, async (tx) => {
        await tx.deleteFrom('pt_series_sent').where('id', '=', sentId).execute()
        await advanceAfter(tx, c.id, def, campaign, index, null, now)
      })
      return 'skipped'
    }
  } catch (err) {
    // A send that can't succeed later (refused by a guard, a permanent error)
    // skips that email and uses up the day, so the next waits for tomorrow.
    const permanent = err instanceof MailNotSent && !err.retryable
    await withOrg(ctx.app, c.org_id, async (tx) => {
      await tx.deleteFrom('pt_series_sent').where('id', '=', sentId).execute()
      if (permanent) await advanceAfter(tx, c.id, def, campaign, index, today, now)
    })
    log.error('series.send_failed', { site: c.org_id, enrollment: c.id, permanent, err })
    return permanent ? 'skipped' : 'failed'
  }
  await withOrg(ctx.app, c.org_id, async (tx) => {
    await advanceAfter(tx, c.id, def, campaign, index, today, now)
    const l = step.ready.log
    if (l) await logEmails(tx, [{ subscriptionId: l.subscriptionId, kind: 'series', subject: l.subject, campaignId: l.campaignId, sentAt: now }])
  })
  return 'sent'
}

// Moves past the email at `index`; `sentOn` is set when it went out.
async function advanceAfter(tx: Tx, id: string, def: SeriesDef, campaign: Pick<SeriesCampaign, 'start_date' | 'end_date'>, index: number, sentOn: string | null, now: Date): Promise<void> {
  const e = await tx.selectFrom('pt_series_enrollment').select(['joined_on', 'last_sent_on', 'timezone']).where('id', '=', id).executeTakeFirst()
  if (!e) return
  const next = seriesSchedule(def, seriesDates(toIsoDate(e.joined_on)!, campaign), index + 1, sentOn ?? toIsoDate(e.last_sent_on), e.timezone)
  await reschedule(tx, id, next.position, next.nextAt, now, sentOn ? { last_sent_on: sentOn } : {})
}

export interface SeriesSweepResult {
  claimed: number
  replaced: number
  outcomes: Partial<Record<SeriesOutcome, number>>
}

// Claims and handles due enrollments, one person at a time so nobody gets two
// series emails in one run. A failed one stays claimed, so it is tried again
// once the claim lease runs out.
export async function runEmailSeries(ctx: WorkerContext, log: Logger, opts: { batchSize?: number, maxBatches?: number } = {}): Promise<Record<string, number>> {
  const { batchSize = 200, maxBatches = 50 } = opts
  const now = ctx.now()
  const outcomes: Partial<Record<SeriesOutcome, number>> = {}
  const replaced = await stopReplacedGeneral(ctx, now, log)
  let claimed = 0
  const sentTo = new Set<string>()
  for (let i = 0; i < maxBatches && !ctx.stopping(); i++) {
    const batch = await claimDueSeries(ctx, now, batchSize)
    if (!batch.length) break
    claimed += batch.length
    for (const c of batch) {
      let outcome: SeriesOutcome
      try {
        outcome = await handleOne(ctx, c, now, sentTo.has(c.user_id), log)
      } catch (err) {
        log.error('series.handle_failed', { site: c.org_id, enrollment: c.id, err })
        outcome = 'failed'
      }
      if (outcome === 'sent') sentTo.add(c.user_id)
      outcomes[outcome] = (outcomes[outcome] ?? 0) + 1
    }
  }
  const fields = { claimed, replaced, ...outcomes }
  if (claimed || replaced) log.info('series.sweep', fields)
  return fields
}

// ── Starting champions ──────────────────────────────────────────────────────

// The site's owner (its first admin with an address) and the campaign's
// creator when that's another member of the site.
async function championsOf(ctx: WorkerContext, orgId: string, creatorId: string | null): Promise<{ id: string, email: string, display_name: string }[]> {
  const rows = await ctx.admin
    .selectFrom('memberships as m')
    .innerJoin('users as u', 'u.id', 'm.user_id')
    .select(['u.id', 'u.email', 'u.display_name', sql<boolean>`m.roles && ARRAY['admin', 'owner']::text[]`.as('admin'), 'm.created_at'])
    .where('m.org_id', '=', orgId)
    .where('u.email', 'is not', null)
    .orderBy('m.created_at', 'asc')
    .$narrowType<{ email: string }>()
    .execute()
  const owner = rows.find(r => r.admin)
  const creator = creatorId ? rows.find(r => r.id === creatorId) : undefined
  return [owner, creator].filter((p, i, all): p is NonNullable<typeof p> => !!p && all.findIndex(q => q?.id === p.id) === i)
}

export async function emailSeriesChampionJob(ctx: JobContext, payload: Record<string, unknown>): Promise<Record<string, unknown>> {
  const orgId = requireString(payload, 'orgId')
  const campaignId = requireString(payload, 'campaignId')
  const creatorId = typeof payload.creatorId === 'string' ? payload.creatorId : null
  const campaign = await withOrg(ctx.app, orgId, tx => tx.selectFrom('pt_campaign').select(['id', 'template_key', 'start_date', 'end_date', 'timezone']).where('id', '=', campaignId).executeTakeFirst())
  if (!campaign) return { outcome: 'no_campaign' }
  const staffId = await ensureStaffOrg(ctx.admin)
  let started = 0
  for (const person of await championsOf(ctx, orgId, creatorId)) {
    const account = await accountById(ctx.admin, person.id)
    if (!account) continue
    await withOrg(ctx.app, staffId, async (tx) => {
      const { contactId } = await upsertContact(tx, { email: person.email, name: person.display_name, source: 'campaign_created', actorLabel: 'prayer.tools' })
      await linkContactToAccount(tx, contactId, account)
      if (await championSeriesState(tx, person.id, person.email) === false) return
      if (await startChampionSeries(tx, { userId: person.id, contactId, campaignOrgId: orgId, campaign }, ctx.now())) started++
    })
  }
  return { started }
}
