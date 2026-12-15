// Prayer.Tools' own links, for the app's Settings: where to give (null when
// PT_DONATE_URL is unset), and the privacy and terms pages. Server-side so
// they can change without an app release.
import { platformConfig, platformOrigin } from '@prayertools/shared/config'
import { setCache } from '../../utils/request'

export default defineEventHandler((event) => {
  setCache(event, 'public, max-age=3600, s-maxage=3600')
  return {
    donate_url: platformConfig().donateUrl || null,
    privacy_url: `${platformOrigin()}/privacy`,
    terms_url: `${platformOrigin()}/terms`
  }
})
