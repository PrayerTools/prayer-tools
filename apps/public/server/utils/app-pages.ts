// A campaign's landing or about page for the app (`/v1/sites/<slug>/pages/…`):
// the same view model the site's own `/api/view` returns, built for the
// site's address whatever host the request came in on, in the language the
// app asks for when the site offers it.
import type { H3Event } from 'h3'
import { withOrg } from '@prayertools/shared/db/scope'
import { sitePath } from '@prayertools/shared/paths'
import { subdomainUrl } from '@prayertools/shared/site'
import type { SiteResponse } from '../../shared/view'
import { apiSite } from './app-api'
import { useDb } from './db'
import { editorDefaults } from './editor'
import { applyViewHeaders } from './page-view'
import { buildSiteContext, resolveSiteCached } from './site-context'
import { buildSiteResponse } from './views'

// `text`: the campaign's section titles, button labels and share message as
// the website words them in this language, the champion's wording first, so
// the app keeps no copy of them.
export interface AppPageResponse extends SiteResponse {
  text: Record<string, string>
}

export async function appCampaignPage(event: H3Event, page: '' | 'about' | 'stats'): Promise<AppPageResponse> {
  const site = await apiSite(getRouterParam(event, 'slug'))
  const campaignSlug = decodeURIComponent(getRouterParam(event, 'campaign') ?? '')
  const host = new URL(subdomainUrl(site.slug)).host
  const resolved = await resolveSiteCached(host)
  if (!resolved || resolved.suspended) throw createError({ statusCode: 404, statusMessage: 'Site not found' })
  const ctx = buildSiteContext(event, resolved.activeDomain ?? host, resolved.activeDomain ? 'custom' : 'site', { ...resolved, shouldRedirect: false })
  const q = getQuery(event).language
  const row = await withOrg(useDb(), site.orgId, tx => tx.selectFrom('pt_site').select(['languages', 'default_language']).executeTakeFirstOrThrow())
  const lang = typeof q === 'string' && row.languages.includes(q) ? q : row.default_language
  const view = await buildSiteResponse(event, ctx, sitePath({ lang, defaultLang: row.default_language, campaignSlug, page }))
  // Only a campaign's own pages: no site home page for an unknown campaign.
  if (view.status === 404 || view.page.kind === 'not_found' || view.site.campaign?.slug !== campaignSlug) {
    throw createError({ statusCode: 404, statusMessage: 'Page not found' })
  }
  applyViewHeaders(event, view)
  const template = 'template' in view.page ? view.page.template ?? null : null
  return { ...view, text: { ...editorDefaults(view.site.uiLang, template), ...view.site.strings } }
}
