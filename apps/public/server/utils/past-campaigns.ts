// The campaigns on a site that are behind a person: ones they have prayer
// times in or have prayed in, other than the ones still current for them,
// with what they prayed in each. My prayer's "Past" list and the app's
// (`GET /v1/me/subscriptions`) both come from here, so they agree.
import type { Tx } from '@prayertools/shared/db/scope'
import type { CampaignRow } from '@prayertools/shared/subscriptions'

export interface PastCampaign {
  campaign: CampaignRow
  prayers: number
  minutes: number
}

// `joinedIds` are the campaigns the person has current prayer times in;
// `currentIds` the campaigns still current for them, which are left out.
export async function pastCampaigns(tx: Tx, subscriptionId: string, campaigns: CampaignRow[], joinedIds: Iterable<string>, currentIds: Set<string>): Promise<PastCampaign[]> {
  const totals = await tx.selectFrom('pt_person_total').selectAll().where('subscription_id', '=', subscriptionId).execute()
  const ids = new Set([...joinedIds, ...totals.map(t => t.campaign_id)].filter(id => !currentIds.has(id)))
  return campaigns.filter(c => ids.has(c.id)).map((campaign) => {
    const t = totals.find(x => x.campaign_id === campaign.id)
    return { campaign, prayers: t?.prayers ?? 0, minutes: Math.round(Number(t?.seconds ?? 0) / 60) }
  })
}
