// Universal links for the app. The app asks for `*.<base>`, whose file Apple
// reads from the platform host, and for the go host, which serves its own. Not
// on custom domains (the host middleware refuses them). 404 until configured.
import { appLinkComponents } from '../../utils/app-links'
import { setCache } from '../../utils/request'

export default defineEventHandler((event) => {
  const ids = (process.env.PT_APPLE_APP_IDS || '').split(',').map(s => s.trim()).filter(Boolean)
  if (!ids.length) throw createError({ statusCode: 404 })
  setResponseHeader(event, 'content-type', 'application/json')
  setCache(event, 'public, max-age=3600, s-maxage=86400')
  return {
    applinks: { details: [{ appIDs: ids, components: appLinkComponents(event.context.hostKind === 'go' ? 'go' : 'site') }] },
    webcredentials: { apps: ids }
  }
})
