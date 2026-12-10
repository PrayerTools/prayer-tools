// The public directory entry's description and image, from the site's current campaign.
import type { CampaignBranding } from './db/schema'
import type { SitePlaceWording } from './place'
import { campaignDescription } from './i18n/landing'
import { placeholderVars } from './content'

export function directoryCampaignFields(
  campaign: { name: string, description?: unknown, landing?: unknown, template_key?: string | null, branding?: unknown, place_name?: string | null, place_wording?: unknown, people_group?: string | null } | null | undefined,
  language: string,
  siteName: string
): { description: string | null, image_url: string | null } {
  const vars = campaign ? placeholderVars({ siteName, campaignName: campaign.name, lang: language, place: campaign.place_name, placeWording: campaign.place_wording as SitePlaceWording | null, peopleGroup: campaign.people_group }) : undefined
  return {
    description: campaign ? campaignDescription(campaign as Parameters<typeof campaignDescription>[0], language, language, vars).slice(0, 500) || null : null,
    image_url: (campaign?.branding as CampaignBranding | null | undefined)?.image_url ?? null
  }
}
