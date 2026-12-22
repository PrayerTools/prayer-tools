// "Notify me when this campaign runs again": once the next run in a campaign's
// series is published, each confirmed request is claimed and emailed once, at
// the address that confirmed it and only while that is the contact's primary
// email. The claim commits before the send, so a crash or retry never emails
// twice; a send that fails is released for the next sweep. Requests whose
// address is suppressed or no longer accepts site updates keep waiting.
// Requests made in the app are answered the same way with a push to the
// account's phones; one whose phone takes no pushes keeps waiting. Someone who
// asked both ways hears both ways.
import { sql, type RawBuilder } from 'kysely'
import { forEachOrg, type Tx } from '@prayertools/shared/db/scope'
import { campaignSegment, loadCampaigns } from '@prayertools/shared/campaigns'
import { primaryEmailOf, PURPOSE_SITE_UPDATES } from '@prayertools/shared/crm'
import { todayIn } from '@prayertools/shared/dates'
import { suppressedAmong } from '@prayertools/shared/email/suppression'
import { emailT } from '@prayertools/shared/i18n/email'
import { loadSiteMailContext, runsAgainEmail } from '@prayertools/shared/email/templates'
import type { OutgoingMail } from '@prayertools/shared/email/mail'
import { countedRequests, nextRun } from '@prayertools/shared/notify-requests'
import { sitePath } from '@prayertools/shared/paths'
import { pickCurrentCampaign } from '@prayertools/shared/setup'
import type { CampaignRow } from '@prayertools/shared/subscriptions'
import type { WorkerContext } from '../context'
import type { Logger } from '../log'
import { personLanguage, siteMail, siteRow } from '../mail'
import { mapPool } from '../util'

const SEND_CONCURRENCY = 10

// Sites with a waiting request (`requests`: org_id, campaign_id) and another
// published campaign, upcoming or running, that a relaunch may link to the one
// asked on; `nextRun` settles it.
async function dueSites(ctx: WorkerContext, requests: RawBuilder<unknown>): Promise<string[]> {
  const due = await sql<{ org_id: string }>`
    SELECT DISTINCT r.org_id::text AS org_id
    FROM (${requests}) r
    JOIN pt_site s ON s.org_id = r.org_id AND s.status = 'published'
    JOIN pt_campaign asked ON asked.id = r.campaign_id
    WHERE EXISTS (
        SELECT 1 FROM pt_campaign k
        WHERE k.org_id = r.org_id AND k.id <> asked.id
          AND (k.relaunch_of IS NOT NULL OR asked.relaunch_of IS NOT NULL)
          AND k.published_at IS NOT NULL AND k.ended_at IS NULL
          AND NOT (k.end_mode = 'date' AND k.end_date IS NOT NULL
            AND k.end_date < (${ctx.now().toISOString()}::timestamptz AT TIME ZONE k.timezone)::date)
      )
  `.execute(ctx.admin)
  return due.rows.map(r => r.org_id)
}

// The next run for each campaign asked on.
async function nextRuns(tx: Tx, campaignIds: Iterable<string>, now: Date): Promise<Map<string, CampaignRow | null>> {
  const next = new Map<string, CampaignRow | null>()
  for (const id of new Set(campaignIds)) next.set(id, await nextRun(tx, id, now))
  return next
}

export async function announceRunsAgain(ctx: WorkerContext, log: Logger): Promise<Record<string, number>> {
  const now = ctx.now()
  const emailed = await dueSites(ctx, sql`SELECT org_id, campaign_id FROM pt_notify_request WHERE confirmed_at IS NOT NULL AND notified_at IS NULL`)


  let skipped = 0
  const claimed = await forEachOrg(ctx.app, emailed, async (tx, orgId) => {
    const site = await siteRow(tx)
    if (site?.status !== 'published') return []
    const requests = await countedRequests(tx)
      .select(['n.id', 'n.contact_id', 'n.campaign_id', 'n.language', 'n.confirmed_email'])
      .orderBy('n.id')
      .execute()
    const next = await nextRuns(tx, requests.map(r => r.campaign_id), now)
    const answered = requests.filter(r => next.get(r.campaign_id))
    if (!answered.length) return []

    const emails = new Map<string, { channelId: string, email: string }>()
    for (const r of answered) {
      const e = await primaryEmailOf(tx, r.contact_id)
      if (e && e.email === r.confirmed_email) emails.set(r.id, e)
    }
    const channelIds = [...new Set([...emails.values()].map(e => e.channelId))]
    const consented = new Set(channelIds.length
      ? (await tx.selectFrom('crm_channel_consents').select('channel_id').where('channel_id', 'in', channelIds).where('purpose', '=', PURPOSE_SITE_UPDATES).where('status', '=', 'opt_in').execute()).map(c => c.channel_id)
      : [])
    const suppressed = await suppressedAmong(tx, [...emails.values()].map(e => e.email), orgId)

    const mctx = await loadSiteMailContext(tx, orgId)
    const current = pickCurrentCampaign(await loadCampaigns(tx), now)?.campaign
    const out: { id: string, mail: OutgoingMail }[] = []
    const told = new Set<string>()
    for (const r of answered) {
      const to = emails.get(r.id)
      if (!to || !consented.has(to.channelId) || suppressed.has(to.email)) {
        skipped++
        continue
      }
      const run = next.get(r.campaign_id)!
      const marked = await tx.updateTable('pt_notify_request')
        .set({ notified_at: now, notified_campaign_id: run.id })
        .where('id', '=', r.id)
        .where('notified_at', 'is', null)
        .returning('id')
        .executeTakeFirst()
      if (!marked) continue
      // One email per person and run, on however many campaigns of the series they asked.
      if (told.has(`${r.contact_id}:${run.id}`)) continue
      told.add(`${r.contact_id}:${run.id}`)
      const lang = personLanguage(r.language, site)
      const path = sitePath({ lang, defaultLang: site.default_language, campaignSlug: campaignSegment(run, current?.id), page: 'signup' })
      const rendered = runsAgainEmail(mctx, lang, {
        campaignName: run.name,
        startsOn: run.start_mode === 'date' && run.start_date && run.start_date > todayIn(run.timezone, now) ? run.start_date : null,
        signupUrl: `${mctx.siteUrl}${path}`
      })
      out.push({ id: r.id, mail: siteMail(mctx, to.email, rendered, null) })
    }
    return out
  }, (orgId, err) => log.error('runs_again.claim_failed', { site: orgId, err }))

  let sent = 0
  let failed = 0
  for (const [orgId, mails] of claimed) {
    const results = await mapPool(mails, SEND_CONCURRENCY, async m => await ctx.sendMail(m.mail))
    const released = mails.filter((_, i) => !results[i]!.ok).map(m => m.id)
    sent += mails.length - released.length
    failed += released.length
    if (released.length) {
      log.error('runs_again.send_failed', { site: orgId, count: released.length })
      await forEachOrg(ctx.app, [orgId], tx => tx.updateTable('pt_notify_request')
        .set({ notified_at: null, notified_campaign_id: null })
        .where('id', 'in', released)
        .where('notified_at', '=', now)
        .execute(), (id, err) => log.error('runs_again.release_failed', { site: id, err }))
    }
  }
  return { sent, skipped, failed, ...await pushRunsAgain(ctx, log, now) }
}

// The app's requests, claimed per site and pushed in each person's language.
async function pushRunsAgain(ctx: WorkerContext, log: Logger, now: Date): Promise<Record<string, number>> {
  if (!ctx.push) return {}
  let pushed = 0
  let failed = 0
  const due = await dueSites(ctx, sql`
    SELECT org_id, campaign_id FROM pt_app_notify_request a WHERE notified_at IS NULL
      AND EXISTS (SELECT 1 FROM pt_user_device d WHERE d.user_id = a.user_id AND d.push_id IS NOT NULL AND d.notifications)
  `)
  const claimed = await forEachOrg(ctx.app, due, async (tx, orgId) => {
    const site = await siteRow(tx)
    if (site?.status !== 'published') return []
    const rows = await tx
      .selectFrom('pt_app_notify_request as a')
      .innerJoin('pt_user_device as d', 'd.user_id', 'a.user_id')
      .select(['a.id', 'a.campaign_id', 'a.language', 'd.push_id'])
      .where('a.notified_at', 'is', null)
      .where('d.push_id', 'is not', null)
      .where('d.notifications', '=', true)
      .execute()
    const next = await nextRuns(tx, rows.map(r => r.campaign_id), now)
    const org = await tx.selectFrom('orgs').select(['slug', 'name']).where('id', '=', orgId).executeTakeFirstOrThrow()
    // One push per run and language; a phone that asked on several campaigns
    // of the series is in it once.
    const groups = new Map<string, { run: CampaignRow, lang: string, site: { slug: string, name: string }, ids: Set<string>, pushIds: Set<string> }>()
    for (const r of rows) {
      const run = next.get(r.campaign_id)
      if (!run) continue
      const lang = personLanguage(r.language, site)
      const key = `${run.id}:${lang}`
      const group = groups.get(key) ?? { run, lang, site: org, ids: new Set<string>(), pushIds: new Set<string>() }
      group.ids.add(r.id)
      group.pushIds.add(r.push_id!)
      groups.set(key, group)
    }
    for (const g of groups.values()) {
      await tx.updateTable('pt_app_notify_request').set({ notified_at: now, notified_campaign_id: g.run.id }).where('id', 'in', [...g.ids]).execute()
    }
    return [...groups.values()]
  }, (orgId, err) => log.error('runs_again.push_claim_failed', { site: orgId, err }))

  for (const [orgId, groups] of claimed) {
    for (const g of groups) {
      const vars = { site: g.site.name, campaign: g.run.name }
      try {
        await ctx.push({
          pushIds: [...g.pushIds],
          heading: emailT(g.lang, 'again.heading', vars),
          body: emailT(g.lang, 'again.body', vars),
          data: { kind: 'runs_again', site: orgId, campaign: g.run.id, site_slug: g.site.slug, campaign_slug: g.run.slug }
        })
        pushed += g.pushIds.size
      } catch (err) {
        failed += g.pushIds.size
        log.error('runs_again.push_failed', { site: orgId, count: g.pushIds.size, err })
        await forEachOrg(ctx.app, [orgId], tx => tx.updateTable('pt_app_notify_request')
          .set({ notified_at: null, notified_campaign_id: null })
          .where('id', 'in', [...g.ids])
          .execute(), (id, e) => log.error('runs_again.push_release_failed', { site: id, err: e }))
      }
    }
  }
  return { pushed, push_failed: failed }
}
