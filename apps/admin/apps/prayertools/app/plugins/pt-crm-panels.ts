// Adds the prayer.tools panels to CRM contact pages.
import { registerRecordsDetailPanel } from '#records'
import PtSubscriptionPanel from '../components/PtSubscriptionPanel.vue'
import PtContactSitesPanel from '../components/PtContactSitesPanel.vue'

export default defineNuxtPlugin(() => {
  registerRecordsDetailPanel({
    id: 'pt-subscription',
    recordTypes: ['contacts'],
    component: PtSubscriptionPanel,
    order: 10
  })
  registerRecordsDetailPanel({
    id: 'pt-contact-sites',
    recordTypes: ['contacts'],
    component: PtContactSitesPanel,
    order: 20
  })
})
