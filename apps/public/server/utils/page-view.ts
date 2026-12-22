import type { H3Event } from 'h3'
import { negotiateLanguage } from '@prayertools/shared/languages'
import { platformConfig } from '@prayertools/shared/config'
import type { MyConfirmSiteView, PlatformResponse, ViewResponse } from '../../shared/view'
import { buildSiteResponse } from './views'
import { buildMyView } from './my'
import { sessionAccount, sessionUserId } from './account-session'
import { siteForHandoff } from './account-links'
import { isSocialProvider, socialProviderName, socialProviders, type SocialProvider } from './social-sign-in'
import { peekAuthCode, safeReturnPath } from '@prayertools/shared/auth-codes'
import { useDb } from './db'
import { UI_LANGUAGES, feedbackConfig } from './site-data'
import type { SiteContext } from './site-context'
import { NOT_FOUND_CACHE, PRIVATE_CACHE, SHARED_CACHE, setCache } from './request'
import { championStopAccount } from './series-stop'
import { RAMADAN_YEARS, nextRamadanDates, platformPagePath, ramadanOnHome, ramadanYear, type PlatformPagePath } from './platform-pages'
import { listedRamadanCampaigns } from './ramadan-campaigns'

const NOTICES = new Set(['link_invalid', 'link_sent', 'signed_out', 'deleted', 'deleted_kept_operator', 'deleted_kept_team', 'deleted_kept_app', 'deleted_kept_admin_sign_in', 'deleted_kept_records', 'stopped_reminders', 'stopped_all', 'email_changed', 'email_taken', 'email_kept', 'reauth', 'social_failed', 'identity_link_sent', 'series_stopped'])

function confirmSiteView(host: string, name: string, returnTo: string): MyConfirmSiteView {
  return { host, name, returnTo, siteUrl: `${platformConfig().siteScheme}://${host}${returnTo}` }
}

async function platformPage(page: Exclude<PlatformPagePath, { kind: 'redirect' }>): Promise<PlatformResponse['page']> {
  const adminUrl = platformConfig().adminUrl
  if (page.kind === 'give') return { kind: 'give', adminUrl, turnstileSiteKey: process.env.NUXT_PUBLIC_TURNSTILE_SITE_KEY || null }
  if (page.kind === 'ramadan_champions') return { kind: 'ramadan_champions', dates: nextRamadanDates(), last: { ...ramadanYear(RAMADAN_YEARS[1]!)!, campaigns: [] }, adminUrl }
  if (page.kind !== 'ramadan') return { kind: page.kind, adminUrl }
  const ramadan = ramadanYear(page.year)
  if (ramadan) return { kind: 'ramadan', ramadan, years: RAMADAN_YEARS, adminUrl }
  return { kind: 'ramadan_next', dates: nextRamadanDates(), campaigns: await listedRamadanCampaigns(), years: RAMADAN_YEARS, adminUrl }
}

export async function buildPlatformResponse(event: H3Event, fullPath: string): Promise<PlatformResponse> {
  const url = new URL(fullPath, 'http://x')
  const wanted = url.searchParams.get('lang')
  const lang = wanted && UI_LANGUAGES.includes(wanted) ? wanted : negotiateLanguage(getRequestHeader(event, 'accept-language'), UI_LANGUAGES, 'en')
  if (url.pathname === '/') return { host: 'platform', lang, donateUrl: platformConfig().donateUrl, page: { kind: 'home', adminUrl: platformConfig().adminUrl, ramadan: ramadanOnHome(new Date().toISOString().slice(0, 10)), feedback: feedbackConfig(), account: (await sessionAccount(event))?.email ?? null }, status: 200, cache: 'private', title: 'Prayer.Tools' }
  // Legal pages are written in English only.
  if (url.pathname === '/privacy' || url.pathname === '/terms') return { host: 'platform', lang: 'en', donateUrl: platformConfig().donateUrl, page: { kind: 'legal', doc: url.pathname === '/privacy' ? 'privacy' : 'terms' }, status: 200, cache: 'private', title: 'Prayer.Tools' }
  const page = platformPagePath(url.pathname)
  if (page && page.kind !== 'redirect') return { host: 'platform', lang: 'en', donateUrl: platformConfig().donateUrl, page: await platformPage(page), status: 200, cache: 'private', title: 'Prayer.Tools' }
  const confirmPath = url.pathname.match(/^\/my\/confirm\/([^/]+)$/)
  if (confirmPath) {
    // The provider's name for a code that still works; null shows the page's invalid-link notice.
    const code = decodeURIComponent(confirmPath[1]!)
    const row = await peekAuthCode(useDb(), code, 'identity_link')
    const provider = row?.provider && isSocialProvider(row.provider) ? socialProviderName(row.provider) : null
    return { host: 'platform', lang, donateUrl: platformConfig().donateUrl, page: { kind: 'confirm_identity', code, provider }, status: 200, cache: 'private', title: 'Prayer.Tools' }
  }
  const seriesStop = url.pathname.match(/^\/my\/series\/([^/]+)$/)
  if (seriesStop) {
    const token = decodeURIComponent(seriesStop[1]!)
    return { host: 'platform', lang, donateUrl: platformConfig().donateUrl, page: { kind: 'series_stop', token, valid: !!await championStopAccount(token) }, status: 200, cache: 'private', title: 'Prayer.Tools' }
  }
  if (url.pathname !== '/my') return { host: 'platform', lang, donateUrl: platformConfig().donateUrl, page: { kind: 'not_found' }, status: 404, cache: 'private', title: 'Prayer.Tools' }
  const notice = url.searchParams.get('notice')
  // Where to go once signed in: a hand-off to a site or the admin app.
  const continueTo = safeReturnPath(url.searchParams.get('continue'), '')
  const userId = await sessionUserId(event)
  const confirm = userId ? await siteForHandoff(url.searchParams.get('confirm')) : null
  return {
    host: 'platform',
    lang,
    donateUrl: platformConfig().donateUrl,
    page: {
      kind: 'my',
      my: await buildMyView(userId),
      notice: notice && NOTICES.has(notice) ? notice : null,
      noticeProvider: isSocialProvider(url.searchParams.get('provider')) ? socialProviderName(url.searchParams.get('provider') as SocialProvider) : null,
      continueTo: continueTo.startsWith('/my/') ? continueTo : null,
      confirmSite: confirm ? confirmSiteView(confirm.host, confirm.name, safeReturnPath(url.searchParams.get('return'))) : null,
      signIn: socialProviders(),
      feedback: feedbackConfig()
    },
    status: 200,
    cache: 'private',
    title: 'Prayer.Tools'
  }
}

export async function buildView(event: H3Event, fullPath: string): Promise<ViewResponse> {
  if (event.context.hostKind === 'platform') return await buildPlatformResponse(event, fullPath)
  const ctx = event.context.site as SiteContext | undefined
  if (!ctx) throw createError({ statusCode: 404, statusMessage: 'Not found' })
  return await buildSiteResponse(event, ctx, fullPath)
}

export function applyViewHeaders(event: H3Event, view: ViewResponse): void {
  setCache(event, view.cache !== 'shared' ? PRIVATE_CACHE : view.status === 404 ? NOT_FOUND_CACHE : SHARED_CACHE)
  if (view.host === 'site' && view.robots) setResponseHeader(event, 'x-robots-tag', view.robots)
}
