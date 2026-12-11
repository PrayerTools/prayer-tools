// Adds a library to a campaign on one of the user's sites, chosen by slug,
// without changing the site the admin has open.
import { listUserOrgs, withOrgScope } from '#tenant/server'

export default defineEventHandler(async (event) => {
  const user = await ptUser(event)
  const id = getRouterParam(event, 'id')!
  const b = await ptBody<{ site?: string, campaignId?: string }>(event)
  const orgs = await listUserOrgs(user.userId, { appId: 'site', permission: 'pt.content.write' as never })
  const org = orgs.find(o => o.slug === b.site)
  if (!org) ptNotFound('Site not found.')
  return await withOrgScope(org.id, tx => ptAddCampaignContent(tx, { userId: user.userId }, { campaignId: b.campaignId, libraryId: id }))
})
