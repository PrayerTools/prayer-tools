// The marketing layer's host for prayer.tools, used by the admin app and the
// worker: campaign sites get the campaign host, any other org (the staff org)
// the layer's generic host.
import { createGenericMarketingHost } from '../apps/marketing/lib/generic-host'
import { routeMarketingHost } from '../apps/marketing/lib/route-host'
import { isCampaignSite, ptMarketingHost, ptOrgMarketingOptions } from '@prayertools/shared/marketing-host'

const orgHost = createGenericMarketingHost(ptOrgMarketingOptions)

export const ptMarketingHosts = routeMarketingHost({
  shared: ptMarketingHost,
  pick: async (tx, orgId) => await isCampaignSite(tx, orgId) ? ptMarketingHost : orgHost
})
