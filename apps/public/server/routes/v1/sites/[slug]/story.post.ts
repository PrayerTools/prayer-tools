// A story for the champion from the app, as the website's story form sends it.
// The phone's credential and its own limits stand in for the bot check.
import { limit, limitBy, readJson } from '../../../../utils/request'
import { appFormSite, requireDevice } from '../../../../utils/app-api'
import { submitStory } from '../../../../utils/story-form'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-story', 30, 3_600_000)
  const device = await requireDevice(event)
  limitBy(event, 'v1-story-device', device.userId, 5, 3_600_000)
  const site = await appFormSite(getRouterParam(event, 'slug'))
  return await submitStory(event, site, await readJson(event, 64 * 1024))
})
