import { registerEmailBlock } from '../../../marketing/lib/blocks'
import { campaignCardBlock } from '../../email-blocks/campaign-card'

export default defineNuxtPlugin(() => {
  registerEmailBlock(campaignCardBlock)
})
