// Host routing. `api.` serves only the app API, `go.` short links, the
// platform host My prayer; every other host must resolve to a site (unknown
// hosts get a 404, never a default site).
import type { H3Event } from 'h3'
import { classifyHost } from '@prayertools/shared/site'
import { platformConfig } from '@prayertools/shared/config'
import { withOrg } from '@prayertools/shared/db/scope'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { previewKeyMatches } from '@prayertools/shared/links'
import { siteUrlFor } from '@prayertools/shared/site'
import { useDb } from '../utils/db'
import { NOT_FOUND_CACHE, PRIVATE_CACHE, limit, requestHost, setCache } from '../utils/request'
import { buildSiteContext, resolveSiteCached } from '../utils/site-context'
import { PREVIEW_COOKIE, previewCookieMatches, setPreviewCookie } from '../utils/cookies'
import { addTimesLink, checkinAnswer, exchangeManageLink, leaveCampaignPost, leaveLink, legacyManage, legacyRedirect, notifyLink, restartPost, unsubscribePost, verifyLink } from '../utils/actions'
import { isLegacyPath } from '../utils/legacy-paths'
import { isHealthPath } from '../lib/health'
import { siteAliasTarget } from '../utils/site-alias'
import { editorAccess } from '../utils/editor'
import { setFrameHeaders } from '../utils/framing'
import { claimAppHandoff, claimHandoff, confirmEmailChange, confirmSocialSignIn, continueToAdmin, continueToSite, exchangeSignInLink, signInFromSite, undoEmailChange } from '../utils/account-links'
import { finishSocialSignIn, startedIdentityLink, startSocialSignIn } from '../utils/social-sign-in'
import { championSeriesStopPost, seriesStopPost } from '../utils/series-stop'
import { platformPagePath } from '../utils/platform-pages'

const ASSET_PREFIXES = ['/_nuxt/', '/__nuxt', '/@', '/node_modules/', '/_fonts/', '/__vite', '/api/_nuxt_icon/', '/_i18n/', '/email-images/']

function isAsset(path: string): boolean {
  return ASSET_PREFIXES.some(p => path.startsWith(p)) || path === '/favicon.ico' || path === '/apple-touch-icon.png'
}

export function notFound(event: H3Event, cacheable = true) {
  setResponseStatus(event, 404)
  setResponseHeader(event, 'content-type', 'text/html; charset=utf-8')
  setCache(event, cacheable ? NOT_FOUND_CACHE : PRIVATE_CACHE)
  return '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Not found</title></head>'
    + '<body style="font-family:system-ui,sans-serif;max-width:32rem;margin:4rem auto;padding:0 1rem;color:#1c1917"><h1>Page not found</h1>'
    + '<p>There is no prayer campaign at this address.</p><p><a href="https://prayer.tools">Prayer.Tools</a></p></body></html>'
}

// Every `*.prayer.tools` host is the same site to the browser, so SameSite
// cookies don't stop a page on one site posting to another; writes to the
// cookie-backed /api routes must come from the host's own pages.
function crossOriginWrite(event: H3Event, host: string): boolean {
  const fetchSite = getRequestHeader(event, 'sec-fetch-site')
  if (fetchSite) return fetchSite !== 'same-origin'
  const origin = getRequestHeader(event, 'origin')
  if (!origin) return false
  try {
    return new URL(origin).host.toLowerCase() !== host
  } catch {
    return true
  }
}

function marketingUrl(): string {
  return process.env.PT_MARKETING_URL || 'https://prayer.tools'
}

export default defineEventHandler(async (event) => {
  const pathname = event.path.split('?')[0]!
  if (isAsset(pathname) || isHealthPath(pathname)) return
  const host = requestHost(event)
  const kind = classifyHost(host)
  event.context.hostKind = kind.kind
  setCache(event, PRIVATE_CACHE)
  setResponseHeader(event, 'x-content-type-options', 'nosniff')
  setResponseHeader(event, 'referrer-policy', 'strict-origin-when-cross-origin')
  const isGet = event.method === 'GET' || event.method === 'HEAD'

  if (kind.kind === 'api') {
    if (pathname.startsWith('/v1/') || pathname === '/v1' || pathname.startsWith('/.well-known/') || pathname === '/robots.txt') return
    return notFound(event)
  }

  if (kind.kind === 'go') {
    if (pathname.startsWith('/.well-known/') || pathname === '/robots.txt') return
    const segs = pathname.split('/').filter(Boolean)
    if (!segs.length) return sendRedirect(event, marketingUrl(), 302)
    const slug = segs[0]!.toLowerCase()
    const org = await useDb().selectFrom('orgs').select(['id', 'slug', 'suspended_at']).where('slug', '=', slug).executeTakeFirst()
    if (!org || org.suspended_at) return notFound(event)
    const target = await withOrg(useDb(), org.id, async (tx) => {
      const site = await tx.selectFrom('pt_site').select('status').executeTakeFirst()
      if (!site || site.status === 'draft') return null
      return await siteUrlFor(tx, org.id, org.slug)
    })
    if (!target) return notFound(event)
    const query = event.path.includes('?') ? event.path.slice(event.path.indexOf('?')) : ''
    setCache(event, 'public, max-age=300, s-maxage=300')
    return sendRedirect(event, `${target}/${segs.slice(1).join('/')}${query}`.replace(/\/(\?|$)/, '$1'), 302)
  }

  if (!isGet && pathname.startsWith('/api/') && crossOriginWrite(event, host)) {
    throw createError({ statusCode: 403, statusMessage: 'Cross-origin request' })
  }

  if (kind.kind === 'platform') {
    // The app's link files for every `*.<base>` host are read from here.
    if (pathname === '/.well-known/apple-app-site-association' || pathname === '/.well-known/assetlinks.json') return
    // My prayer's confirm buttons must not be clickable from inside another site's frame.
    setResponseHeader(event, 'content-security-policy', "frame-ancestors 'none'")
    // With PT_MARKETING_URL set, the marketing site owns "/"; otherwise the landing view renders.
    if ((pathname === '/' || pathname === '') && process.env.PT_MARKETING_URL) return sendRedirect(event, marketingUrl(), 302)
    if (pathname === '/' || pathname === '' || pathname === '/robots.txt' || pathname === '/privacy' || pathname === '/terms') return
    const page = isGet ? platformPagePath(pathname) : null
    if (page?.kind === 'redirect') return sendRedirect(event, `${page.to}${getRequestURL(event).search}`, 302)
    if (page) return
    const confirm = pathname.match(/^\/my\/confirm\/([^/]+)$/)
    if (confirm && event.method === 'POST') {
      // The button signs this browser in, so another site must not press it.
      if (crossOriginWrite(event, host)) throw createError({ statusCode: 403, statusMessage: 'Cross-origin request' })
      limit(event, 'confirm', 30, 60_000)
      return await confirmSocialSignIn(event, decodeURIComponent(confirm[1]!))
    }
    // Opened in the browser that started the sign-in, the link needs no button press.
    if (confirm && event.method === 'GET' && startedIdentityLink(event, decodeURIComponent(confirm[1]!))) {
      limit(event, 'confirm', 30, 60_000)
      return await confirmSocialSignIn(event, decodeURIComponent(confirm[1]!))
    }
    const m = pathname.match(/^\/my\/(login|email|email-undo)\/([^/]+)$/)
    if (m && isGet) {
      const code = decodeURIComponent(m[2]!)
      if (m[1] === 'login') return await exchangeSignInLink(event, code)
      return m[1] === 'email' ? await confirmEmailChange(event, code) : await undoEmailChange(event, code)
    }
    const seriesStop = pathname.match(/^\/my\/series\/([^/]+)$/)
    if (seriesStop && event.method === 'POST') {
      limit(event, 'unsubscribe', 30, 60_000)
      return await championSeriesStopPost(event, decodeURIComponent(seriesStop[1]!))
    }
    const claim = pathname.match(/^\/my\/claim\/([^/]+)$/)
    if (claim && isGet) {
      limit(event, 'claim', 30, 60_000)
      return await claimAppHandoff(event, decodeURIComponent(claim[1]!))
    }
    if (pathname === '/my/continue' && isGet) return await continueToSite(event)
    if (pathname === '/my/admin' && isGet) return await continueToAdmin(event)
    const social = pathname.match(/^\/my\/(google|apple)(\/callback)?$/)
    if (social && !social[2] && isGet) return startSocialSignIn(event, social[1] as 'google' | 'apple')
    if (social?.[2] && (isGet || event.method === 'POST')) return await finishSocialSignIn(event, social[1] as 'google' | 'apple')
    if (pathname === '/my' || pathname.startsWith('/my/') || pathname.startsWith('/api/my/') || pathname === '/api/view' || pathname === '/api/feedback-sign-in' || pathname === '/api/platform-contact') return
    return notFound(event)
  }

  // Site subdomains and custom domains.
  const resolved = await resolveSiteCached(host)
  // A site's former hostname redirects to the same path on its address.
  if (!resolved && kind.kind === 'custom') {
    const target = await siteAliasTarget(kind.hostname)
    if (target) {
      setCache(event, 'public, max-age=3600, s-maxage=3600')
      return sendRedirect(event, `${target}${event.path}`, 301)
    }
  }
  if (!resolved || resolved.suspended) return notFound(event)
  const ctx = buildSiteContext(event, host, kind.kind, resolved)
  event.context.site = ctx

  if (resolved.shouldRedirect && isGet && !pathname.startsWith('/.well-known/')) {
    return sendRedirect(event, `https://${resolved.activeDomain}${event.path}`, 301)
  }
  if (pathname.startsWith('/v1/') || pathname === '/v1' || pathname === '/my' || pathname.startsWith('/my/') || pathname.startsWith('/api/my/')) return notFound(event)
  if (pathname.startsWith('/.well-known/') && kind.kind !== 'site') return notFound(event)

  const segs = pathname.split('/').filter(Boolean).map(s => decodeURIComponent(s))

  // `/admin`, and WordPress's admin paths for champions used to them, open the site in the admin app.
  if (segs.length === 1 && ['admin', 'wp-admin', 'wp-login.php'].includes(segs[0]!) && isGet) {
    return sendRedirect(event, `${new URL(platformConfig().adminUrl).origin}/@${resolved.slug}/site`, 302)
  }

  // Signing in comes before the draft gate: the hand-off carries no preview key,
  // and the page it returns to still passes the gate.
  if (isGet && segs[0] === 'account' && segs.length === 2 && segs[1] === 'sign-in') return signInFromSite(event, ctx)
  if (isGet && segs[0] === 'account' && segs.length === 3 && segs[1] === 'claim') return await claimHandoff(event, ctx, segs[2]!)

  ctx.editor = editorAccess(event, ctx.orgId)
  if (ctx.editor) {
    ctx.preview = true
    setResponseHeader(event, 'x-robots-tag', 'noindex')
  }

  // A draft site shows only with its preview key; a published site uses it to
  // also show its draft campaigns. `?preview=<key>` stays in the address, so the
  // page can be shared, and sets the cookie that keeps the key while browsing.
  const query = getQuery(event).preview
  const key = typeof query === 'string' ? query : null
  if (!ctx.editor && (resolved.status === 'draft' || key || getCookie(event, PREVIEW_COOKIE))) {
    const nonce = (await withOrg(useDb(), ctx.orgId, tx => tx.selectFrom('pt_site').select('preview_token_hash').executeTakeFirst()))?.preview_token_hash ?? null
    const keyMatches = previewKeyMatches(key, ctx.orgId, nonce)
    if (keyMatches) setPreviewCookie(event, key!)
    const matches = keyMatches || previewCookieMatches(event, ctx.orgId, nonce)
    if (!matches && resolved.status === 'draft') return notFound(event, false)
    if (matches) {
      ctx.preview = true
      setResponseHeader(event, 'x-robots-tag', 'noindex')
    }
  }

  // The embed widget's page lifts this once its view is built (02.view).
  setFrameHeaders(event, ctx.editor ? 'editor' : 'page')

  const [first, second, third] = segs
  if (event.method === 'POST' && first === 'u' && second && segs.length === 2) {
    limit(event, 'unsubscribe', 30, 60_000)
    return await unsubscribePost(event, ctx, second)
  }
  if (event.method === 'POST' && first === 'l' && second && segs.length === 2) {
    limit(event, 'unsubscribe', 30, 60_000)
    return await leaveCampaignPost(event, ctx, second)
  }
  if (event.method === 'POST' && first === 'x' && second && segs.length === 2) {
    limit(event, 'unsubscribe', 30, 60_000)
    return await seriesStopPost(event, ctx, second)
  }
  if (event.method === 'POST' && first === 'restart' && second && segs.length === 2) {
    limit(event, 'restart', 30, 60_000)
    return await restartPost(event, ctx, second)
  }
  if (!isGet) return
  if (first === 'm' && second && segs.length === 2) return await exchangeManageLink(event, ctx, second)
  if (first === 'l' && second && segs.length === 2) return leaveLink(event, ctx, second)
  if (first === 'verify' && second && segs.length === 2) return await verifyLink(event, ctx, second)
  if (first === 'add' && second && segs.length === 2) return await addTimesLink(event, ctx, second)
  if (first === 'notify' && second && segs.length === 2) return await notifyLink(event, ctx, second)
  if (first === 'checkin' && second && third && segs.length === 3) return await checkinAnswer(event, ctx, second, third)
  if (first === 'subscriptions_app' && second === 'manage') return await legacyManage(event, ctx, third ?? '')
  if (isLegacyPath(segs, getRequestURL(event).searchParams)) {
    const site = await withOrg(useDb(), ctx.orgId, async (tx) => {
      const row = await tx.selectFrom('pt_site').select(['languages', 'default_language']).executeTakeFirst()
      return { languages: row?.languages ?? [], defaultLanguage: row?.default_language ?? 'en', campaignSlugs: (await loadCampaigns(tx)).map(c => c.slug) }
    })
    if (await legacyRedirect(event, ctx, segs, site)) return
  }
})
