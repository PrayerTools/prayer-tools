// The slots of a 24/7 campaign on one of the person's sites, for picking
// prayer times on My prayer, which isn't on the site's own host.
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { campaignCoverage } from '../../../../utils/coverage'
import { withMySubscription } from '../../../../utils/my'
import { limit } from '../../../../utils/request'

export default defineEventHandler(async (event) => {
  limit(event, 'my', 60, 60_000)
  const wanted = getQuery(event).campaign
  const result = await withMySubscription(event, async tx => campaignCoverage(tx, (await loadCampaigns(tx)).find(c => c.id === wanted)))
  if (!result) throw createError({ statusCode: 404, statusMessage: 'Not found' })
  return result
})
