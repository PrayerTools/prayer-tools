// prayer.tools is the marketing layer's host: campaign sites use the shared
// campaign adapter, other orgs the layer's generic host.
import { registerMarketingHost } from '#marketing/server'
import { ptMarketingHosts } from '../marketing-hosts'

export default defineNitroPlugin(() => {
  registerMarketingHost(ptMarketingHosts)
})
