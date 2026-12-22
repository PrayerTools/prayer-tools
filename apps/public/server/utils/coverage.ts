// A 24/7 campaign's slots and how many people have each, from its prayer
// times, in real instants (DST-exact). For the website and the app alike.
import type { Tx } from '@prayertools/shared/db/scope'
import { activeRules } from '@prayertools/shared/stats'
import { buildGrid, coverageCalendar, coverageWindow, type CoverageCalendar } from '@prayertools/shared/coverage'
import { siteSettings } from '@prayertools/shared/site'
import { slotMinutes } from '@prayertools/shared/setup'
import type { CampaignRow } from '@prayertools/shared/subscriptions'

// Null for a campaign that isn't 24/7 or has no dates.
export async function campaignCoverage(tx: Tx, campaign: CampaignRow | null | undefined): Promise<CoverageCalendar | null> {
  if (!campaign || campaign.goal !== 'coverage' || !campaign.start_date || !campaign.end_date) return null
  const site = await tx.selectFrom('pt_site').select('settings').executeTakeFirstOrThrow()
  const window = coverageWindow(campaign.start_date, campaign.end_date, campaign.timezone)
  const grid = buildGrid(window.startDate, window.endDate, campaign.timezone, await activeRules(tx, campaign.id), siteSettings(site.settings).default_duration_min, slotMinutes(campaign))
  return coverageCalendar(grid, window.startDate, window.endDate, campaign.timezone)
}
