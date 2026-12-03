// Campaign stats from the daily rollups: people, goal progress, commitments,
// prayer activity, praying now, anonymous app users, visitors, sources,
// countries and shares.
// Counts only; no personal data.
import { sql } from 'kysely'
import { goalProgress, prayingNow, statTotals, activeRules } from '@prayertools/shared/stats'
import { buildGrid, coverageCalendar } from '@prayertools/shared/coverage'
import { campaignStatus, displayLength, slotMinutes } from '@prayertools/shared/setup'
import { toIsoDate } from '@prayertools/shared/dates'
import { campaignById } from '@prayertools/shared/campaigns'
import { unsummedPrayerDays } from '@prayertools/shared/prayer-stats'

export default definePtHandler('pt.stats.read', async (event, tx) => {
  const q = getQuery(event)
  const site = await ptSite(tx)
  const t = ptTx(tx)
  const campaign = await campaignById(t, q.campaign, { drafts: true })
  const totals = await statTotals(t, campaign?.id ?? null)
  const series = await tx.selectFrom('pt_stat_daily').select(['day', 'metric', 'value'])
    .$if(!!campaign, qb => qb.where('campaign_id', '=', campaign!.id))
    .where('day', '>=', sql<string>`(current_date - interval '120 days')::date`)
    .orderBy('day').execute()
  // Prayers and prayer seconds of days not yet summed into the daily rows.
  const liveCampaigns = campaign ? [campaign] : await t.selectFrom('pt_campaign').select(['id', 'timezone', 'stats_through']).execute()
  const live: { day: string, metric: string, value: number }[] = []
  for (const c of liveCampaigns) {
    for (const d of await unsummedPrayerDays(t, c)) {
      live.push({ day: d.day, metric: 'prayers', value: d.prayers }, { day: d.day, metric: 'prayer_seconds', value: d.seconds })
      totals.prayers = (totals.prayers ?? 0) + d.prayers
      totals.prayer_seconds = (totals.prayer_seconds ?? 0) + d.seconds
    }
  }
  const dims = await tx.selectFrom('pt_stat_dim_daily').select(['dim', 'key', eb => eb.fn.sum<string>('value').as('total')])
    .$if(!!campaign, qb => qb.where('campaign_id', '=', campaign!.id))
    .groupBy(['dim', 'key']).execute()
  const topDims: Record<string, { key: string, total: number }[]> = {}
  for (const d of dims) (topDims[d.dim] ??= []).push({ key: d.key, total: Number(d.total) })
  for (const k of Object.keys(topDims)) topDims[k] = topDims[k]!.sort((a, b) => b.total - a.total).slice(0, 15)
  let progress = null
  let coverage = null
  let coverageSlots = null
  let commitments = 0
  if (campaign) {
    progress = await goalProgress(t, campaign, site.settings_merged.default_duration_min)
    const cRow = await tx.selectFrom('pt_commitment').select(eb => eb.fn.countAll<string>().as('n')).where('campaign_id', '=', campaign.id).executeTakeFirst()
    commitments = Number(cRow?.n ?? 0)
    if (campaign.goal === 'coverage' && campaign.start_date && campaign.end_date) {
      const grid = buildGrid(campaign.start_date, campaign.end_date, campaign.timezone, await activeRules(t, campaign.id), site.settings_merged.default_duration_min, slotMinutes(campaign))
      const { days, ...slots } = coverageCalendar(grid, campaign.start_date, campaign.end_date, campaign.timezone)
      coverage = days
      coverageSlots = slots
    }
  }
  const anon = await tx.selectFrom('pt_subscription as s').select(eb => eb.fn.countAll<string>().as('n'))
    .where('s.contact_id', 'is', null).where('s.delivery', '=', 'app').where('s.status', '=', 'active')
    .$if(!!campaign, qb => qb.where(eb => eb.exists(eb.selectFrom('pt_commitment as c').select('c.id').whereRef('c.subscription_id', '=', 's.id').where('c.campaign_id', '=', campaign!.id))))
    .executeTakeFirst()
  return {
    campaign: campaign ? { ...campaign, status: campaignStatus(campaign), length: displayLength(campaign) } : null,
    totals,
    series: sumByDay([...series.map(s => ({ day: toIsoDate(s.day as unknown as Date)!, metric: s.metric, value: Number(s.value) })), ...live]),
    dims: topDims,
    progress,
    coverage,
    coverageSlots,
    commitments,
    prayingNow: await prayingNow(t),
    anonymousApp: Number(anon?.n ?? 0)
  }
})

// One value per day and metric: the site-wide view has a row per campaign.
function sumByDay(rows: { day: string, metric: string, value: number }[]) {
  const out = new Map<string, { day: string, metric: string, value: number }>()
  for (const r of rows) {
    const key = `${r.day}|${r.metric}`
    const hit = out.get(key)
    if (hit) hit.value += r.value
    else out.set(key, { ...r })
  }
  return [...out.values()].sort((a, b) => a.day.localeCompare(b.day))
}
