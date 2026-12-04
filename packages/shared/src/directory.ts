// The public directory entry's description and image, from the site's current campaign.
import type { CampaignBranding, TranslatableText } from './db/schema'
import { textIn } from './translatable'

export function directoryCampaignFields(
  campaign: { description?: unknown, branding?: unknown } | null | undefined,
  language: string
): { description: string | null, image_url: string | null } {
  return {
    description: textIn(campaign?.description as TranslatableText | null | undefined, language).slice(0, 500) || null,
    image_url: (campaign?.branding as CampaignBranding | null | undefined)?.image_url ?? null
  }
}
