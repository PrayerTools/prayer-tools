// A 24/7 campaign's slots, with how many people have each: the app's slot
// picker. Public and edge-cacheable, as the website's `/api/coverage.json`.
import { withOrg } from '@prayertools/shared/db/scope'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { useDb } from '../../../../utils/db'
import { campaignCoverage } from '../../../../utils/coverage'
import { SHORT_CACHE, setCache, str } from '../../../../utils/request'
import { apiSite } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const site = await apiSite(getRouterParam(event, 'slug'))
  const wanted = str(getQuery(event).campaign, 200)
  const coverage = await withOrg(useDb(), site.orgId, async tx =>
    campaignCoverage(tx, (await loadCampaigns(tx)).find(c => c.id === wanted || c.slug === wanted)))
  if (!coverage) throw createError({ statusCode: 404, statusMessage: 'Not found' })
  setCache(event, SHORT_CACHE)
  return coverage
})
