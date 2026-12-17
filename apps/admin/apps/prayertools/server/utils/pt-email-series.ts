// Communication › Email › Email series: what a site's intercessors get after
// joining the campaign chosen in the switcher, or, in the staff org, what
// champions get after creating a campaign. Read-only, with previews and test
// sends that carry sample details and no live personal links.
import { sql, type Transaction } from 'kysely'
import type { Database } from '#core/server/database/schema'
import type { TenantContext } from '#tenant/server'
import { platformConfig } from '@prayertools/shared/config'
import { addDays, todayIn, toIsoDate } from '@prayertools/shared/dates'
import { campaignById, loadCampaigns } from '@prayertools/shared/campaigns'
import { GOALS, pickCurrentCampaign, RAMADAN_START_DATES } from '@prayertools/shared/setup'
import { UI_LANGUAGES } from '@prayertools/shared/languages'
import { loadOrgMailContext, loadSiteMailContext, type Rendered } from '@prayertools/shared/email/templates'
import { championAdminLinks, firstName, hasGoalBlocks, renderSeriesEmail, SERIES, seriesDateLabel, seriesEmail, type SeriesDef, type SeriesVars } from '@prayertools/shared/email/series'
import { seriesOfCampaign } from '@prayertools/shared/email/series-enroll'
import { seriesCommon, seriesText } from '@prayertools/shared/i18n/email-series'
import type { CampaignRow } from '@prayertools/shared/subscriptions'
import { STAFF_ORG_SLUG } from '@prayertools/shared/staff-org'

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i

interface Scope {
  kind: 'site' | 'staff'
  campaign: CampaignRow | null
  languages: string[]
  defaultLanguage: string
}

async function scopeOf(tx: Transaction<Database>, ctx: TenantContext, campaignId: unknown): Promise<Scope | null> {
  if (typeof campaignId === 'string' && campaignId && !UUID.test(campaignId)) ptBadRequest('That campaign link is not valid.')
  const site = await tx.selectFrom('pt_site').select(['languages', 'default_language']).executeTakeFirst()
  if (site) {
    const campaign = typeof campaignId === 'string' && campaignId
      ? await campaignById(ptTx(tx), campaignId, { drafts: true })
      : pickCurrentCampaign(await loadCampaigns(ptTx(tx), { drafts: true }))?.campaign ?? null
    return { kind: 'site', campaign, languages: site.languages, defaultLanguage: site.default_language }
  }
  if (ctx.orgSlug === STAFF_ORG_SLUG) return { kind: 'staff', campaign: null, languages: [...UI_LANGUAGES], defaultLanguage: 'en' }
  return null
}

function seriesShown(scope: Scope): SeriesDef[] {
  if (scope.kind === 'staff') return [SERIES['ramadan-champion'], SERIES['general-champion']]
  return scope.campaign ? [seriesOfCampaign('intercessor', scope.campaign).def] : []
}

export async function ptSeriesOverview(tx: Transaction<Database>, ctx: TenantContext, campaignId: unknown) {
  const scope = await scopeOf(tx, ctx, campaignId)
  if (!scope) return { kind: 'none' as const, series: [] }
  const shown = seriesShown(scope)
  const keys = shown.map(d => d.key)
  const series = keys.length ? keys : ['']
  let counted = tx.selectFrom('pt_series_enrollment')
    .select([
      'series',
      sql<string>`count(*) filter (where next_at is not null)`.as('running'),
      sql<string>`count(*) filter (where stopped_at is not null)`.as('stopped'),
      sql<string>`count(*) filter (where next_at is null and stopped_at is null)`.as('done')
    ])
    .where('series', 'in', series)
    .groupBy('series')
  if (scope.campaign) counted = counted.where('campaign_id', '=', scope.campaign.id)
  let sentQuery = tx.selectFrom('pt_series_sent as s')
    .innerJoin('pt_series_enrollment as e', 'e.id', 's.enrollment_id')
    .select(['s.email_id', eb => eb.fn.countAll<string>().as('n')])
    .where('e.series', 'in', series)
    .groupBy('s.email_id')
  if (scope.campaign) sentQuery = sentQuery.where('e.campaign_id', '=', scope.campaign.id)
  const counts = await counted.execute()
  const sent = await sentQuery.execute()
  const countsBy = new Map(counts.map(c => [c.series, c]))
  const sentBy = new Map(sent.map(s => [s.email_id, Number(s.n)]))
  return {
    kind: scope.kind,
    campaign: scope.campaign ? { id: scope.campaign.id, name: scope.campaign.name } : null,
    languages: scope.languages,
    defaultLanguage: scope.defaultLanguage,
    series: shown.map((def) => {
      const c = countsBy.get(def.key)
      return {
        key: def.key,
        audience: def.audience,
        ramadan: def.ramadan,
        running: Number(c?.running ?? 0),
        stopped: Number(c?.stopped ?? 0),
        done: Number(c?.done ?? 0),
        emails: def.emails.map(e => ({
          id: e.id,
          subject: seriesText('en', e.id)?.subject ?? e.id,
          anchor: e.anchor,
          days: e.days,
          otherwise: e.otherwise ?? null,
          leadUpOnly: !!e.leadUpOnly,
          moreThanDaysAhead: e.moreThanDaysAhead ?? null,
          byGoal: hasGoalBlocks(seriesText('en', e.id)?.body ?? ''),
          sent: sentBy.get(e.id) ?? 0
        }))
      }
    })
  }
}

// Sample start and end dates for a preview: the campaign's own, else the
// next Ramadan or a month from today.
function sampleDates(campaign: CampaignRow | null, ramadan: boolean, today: string): { start: string, end: string } {
  const start = toIsoDate(campaign?.start_date) ?? (ramadan ? RAMADAN_START_DATES.find(d => d >= today) : null) ?? addDays(today, 30)
  return { start, end: toIsoDate(campaign?.end_date) ?? addDays(start, 29) }
}

// `goal` picks the goal-only blocks in Prayer.Tools' champion emails; a site's own campaign has its goal.
export async function ptSeriesPreview(tx: Transaction<Database>, ctx: TenantContext, emailId: unknown, language: unknown, campaignId: unknown, goal: unknown, opts: { test?: boolean } = {}): Promise<Rendered & { stream: 'site' | 'platform' }> {
  const found = typeof emailId === 'string' ? seriesEmail(emailId) : null
  if (!found) ptBadRequest('Unknown email.')
  const scope = await scopeOf(tx, ctx, campaignId)
  if (!scope || !seriesShown(scope).some(d => d.key === found.def.key)) ptBadRequest('This email isn\'t sent here.')
  const lang = typeof language === 'string' && scope.languages.includes(language) ? language : scope.defaultLanguage
  const user = await tx.selectFrom('users').select(['display_name']).where('id', '=', ctx.userId).executeTakeFirst()
  const name = firstName(user?.display_name)
  if (scope.kind === 'site') {
    const mail = await loadSiteMailContext(ptTx(tx), ctx.orgId)
    const dead = `${mail.siteUrl}/#test-email`
    const dates = sampleDates(scope.campaign, found.def.ramadan, todayIn(scope.campaign?.timezone ?? 'UTC'))
    const vars: SeriesVars = { name, site: mail.siteName, campaign: scope.campaign?.name ?? mail.siteName, starts_on: seriesDateLabel(dates.start, lang), pray_url: dead, manage_url: dead, share_url: dead, story_url: dead, goal: scope.campaign?.goal ?? null }
    return { ...renderSeriesEmail(mail, lang, found.email.id, vars, { manageUrl: dead, stopSeriesUrl: dead, unsubscribeUrl: dead }, opts), stream: 'site' }
  }
  const mail = await loadOrgMailContext(ptTx(tx), ctx.orgId)
  const dead = `${platformConfig().adminUrl}/#test-email`
  const dates = sampleDates(null, found.def.ramadan, todayIn('UTC'))
  const vars: SeriesVars = {
    name,
    site: 'Your site',
    campaign: found.def.ramadan ? `Ramadan ${dates.start.slice(0, 4)}` : 'Your campaign',
    starts_on: seriesDateLabel(dates.start, lang),
    story_url: dead,
    campaign_url: dead,
    ui_languages: UI_LANGUAGES.length,
    goal: GOALS.find(g => g === goal) ?? 'people',
    ...championAdminLinks(platformConfig().adminUrl, 'your-site')
  }
  return { ...renderSeriesEmail(mail, lang, found.email.id, vars, { stopSeriesUrl: dead, reason: seriesCommon(lang).champion_reason }, opts), stream: 'platform' }
}
