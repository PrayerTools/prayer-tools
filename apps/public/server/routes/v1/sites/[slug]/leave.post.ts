// Leaves one campaign on the site, as the web's manage page and My prayer
// do: the device's prayer times in it end today and stop reminding, but stay
// on record. Once prayed in, the campaign and what was prayed in it show in
// the app's past campaigns; one left without a prayer doesn't, as on My
// prayer. Leaving a campaign the device has no prayer times in does nothing.
import { withOrg } from '@prayertools/shared/db/scope'
import { useDb } from '../../../../utils/db'
import { readJson } from '../../../../utils/request'
import { isUuid } from '../../../../lib/input'
import { leaveOwnCampaign } from '../../../../utils/sub-actions'
import { apiSite, appSubscription, requireDevice } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  const site = await apiSite(getRouterParam(event, 'slug'))
  const body = await readJson(event, 1024)
  if (!isUuid(body.campaign)) throw createError({ statusCode: 400, statusMessage: 'campaign' })
  await withOrg(useDb(), site.orgId, async (tx) => {
    const sub = await appSubscription(tx, device.userId)
    if (!sub) throw createError({ statusCode: 404, statusMessage: 'Not found' })
    await leaveOwnCampaign(tx, sub, body.campaign)
  })
  return { ok: true }
})
