// 24/7 coverage: per-day percent and per-slot counts from the commitments,
// computed in real instants (DST-exact) and cached briefly at the edge.
import { withOrg } from '@prayertools/shared/db/scope'
import { pickCurrentCampaign } from '@prayertools/shared/setup'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { campaignCoverage } from '../utils/coverage'
import { useDb } from '../utils/db'
import { SHORT_CACHE, setCache } from '../utils/request'
import { siteContext } from '../utils/site-context'
import { isUuid } from '../lib/input'

export default defineEventHandler(async (event) => {
  const ctx = siteContext(event)
  const wanted = getQuery(event).campaign
  const result = await withOrg(useDb(), ctx.orgId, async (tx) => {
    const campaigns = await loadCampaigns(tx)
    const campaign = isUuid(wanted) ? campaigns.find(c => c.id === wanted) : pickCurrentCampaign(campaigns)?.campaign
    return await campaignCoverage(tx, campaign)
  })
  if (!result) throw createError({ statusCode: 404, statusMessage: 'Not found' })
  setCache(event, SHORT_CACHE)
  return result
})
