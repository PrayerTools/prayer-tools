// The ways an email header can arrange the logo and name, and the one site
// emails use until a site picks another.
import type { EmailBanner } from '../db/schema'

export const EMAIL_BANNERS: readonly EmailBanner[] = ['logo_and_name', 'logo_beside_name', 'logo_only', 'name_only']
export const DEFAULT_SITE_EMAIL_BANNER: EmailBanner = 'logo_beside_name'
