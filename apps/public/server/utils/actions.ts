// Link targets that act and then redirect: manage links, email verification,
// check-in answers, restart links, draft previews and the WordPress-era URL shapes.
import type { H3Event } from 'h3'
import { withOrg } from '@prayertools/shared/db/scope'
import { parseLink, personalToken, unsubscribeToken } from '@prayertools/shared/links'
import { hashToken } from '@prayertools/shared/tokens'
import { createWebSignup, leaveCampaign, recordActivity, restartSubscription, setSubscriptionStatus, signupTarget, stopCommitment, updateCommitment, verifySubscription } from '@prayertools/shared/subscriptions'
import { primaryEmailOf } from '@prayertools/shared/crm'
import { recordEvent } from '@prayertools/shared/stats'
import { sitePath } from '@prayertools/shared/paths'
import { campaignSegment } from '@prayertools/shared/campaigns'
import { confirmNotify } from '@prayertools/shared/notify-requests'
import { unsubscribeEverywhere } from '@prayertools/shared/unsubscribe-all'
import type { CheckinResponse } from '@prayertools/shared/db/schema'
import { useDb } from './db'
import type { SiteContext } from './site-context'
import { setManageCookie } from './cookies'
import { forwardInBackground } from './analytics'
import { deliver } from './mail'
import { background, clientIp } from './request'
import { grantPlatformNews, staffOrgId } from './staff'
import { prepareWelcomeMail } from './welcome'
import { loadSiteData, stateOf } from './site-data'
import { takeSignupRequest } from './signup-request'
import { legacyTarget, type LegacySite } from './legacy-paths'
import { sessionUserId, startAccountSession } from './account-session'
import { isUuid } from '../lib/input'

// Renders another page path in place of the requested one.
export function rewriteView(event: H3Event, path: string, status = 200): void {
  event.context.viewPath = path
  event.context.viewStatus = status
}

export async function exchangeManageLink(event: H3Event, ctx: SiteContext, token: string) {
  const link = parseLink(token, 'm')
  if (!link || link.expired || link.orgId !== ctx.orgId) return
  const sub = await withOrg(useDb(), ctx.orgId, tx => tx.selectFrom('pt_subscription').select(['id', 'manage_version']).where('id', '=', link.subscriptionId).where('anonymized_at', 'is', null).executeTakeFirst())
  if (!sub || sub.manage_version !== link.version) return
  setManageCookie(event, ctx.orgId, sub.id, sub.manage_version)
  return sendRedirect(event, '/manage', 302)
}

// Opening a link emailed to the address proves the person holds it, as a sign-in link does.
async function signInSubscriber(event: H3Event, userId: string | null): Promise<void> {
  if (userId && (await sessionUserId(event)) !== userId) await startAccountSession(event, userId)
}

// Consent confirmed by opening a signup's email link.
function signupCapture(event: H3Event, ctx: SiteContext, language: string) {
  return { surface: 'web_signup', source: ctx.host, ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null, language }
}

export async function verifyLink(event: H3Event, ctx: SiteContext, token: string) {
  const result = await withOrg(useDb(), ctx.orgId, async (tx) => {
    const before = await tx.selectFrom('pt_subscription').select(['id', 'verified_at']).where('verify_token_hash', '=', hashToken(token)).executeTakeFirst()
    if (!before) return null
    const sub = await verifySubscription(tx, token)
    if (!sub) return null
    const data = await loadSiteData(tx)
    const latest = await tx.selectFrom('pt_commitment').select('campaign_id').where('subscription_id', '=', sub.id).orderBy('created_at', 'desc').executeTakeFirst()
    const email = sub.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
    const firstTime = !before.verified_at
    if (firstTime) await recordEvent(tx, { campaignId: latest?.campaign_id ?? null, type: 'campaign_signup_verified', meta: { subscription_id: sub.id } })
    const welcome = firstTime ? await prepareWelcomeMail(tx, ctx.orgId, sub) : null
    const campaign = data.campaigns.find(c => c.id === latest?.campaign_id)
    const joined = campaign ? { slug: campaignSegment(campaign, data.current?.campaign.id) } : null
    // News from Prayer.Tools asked for at signup, now that the address is verified.
    let news: { email: string, name: string | null } | null = null
    if (sub.platform_news_requested_at && email && sub.contact_id) {
      await tx.updateTable('pt_subscription').set({ platform_news_requested_at: null }).where('id', '=', sub.id).execute()
      const contact = await tx.selectFrom('records_entries').select('name').where('id', '=', sub.contact_id).executeTakeFirst()
      news = { email: email.email, name: contact?.name ?? null }
    }
    return { sub, defaultLanguage: data.site.default_language, campaignId: latest?.campaign_id ?? null, email: email?.email ?? null, firstTime, welcome, joined, news, campaign: campaign ?? null }
  })
  if (!result) return
  const { sub } = result
  setManageCookie(event, ctx.orgId, sub.id, sub.manage_version)
  await signInSubscriber(event, sub.user_id)
  if (result.news) background(event, grantPlatformNews(result.news.email, result.news.name, signupCapture(event, ctx, sub.language), result.campaign))
  if (result.firstTime) {
    background(event, deliver(result.welcome))
    forwardInBackground(event, { orgId: ctx.orgId, slug: ctx.slug, host: ctx.host }, {
      event_type: 'campaign_signup_verified',
      email: result.email,
      language: sub.language,
      campaignId: result.campaignId,
      metadata: { subscription_id: sub.id }
    })
  }
  // Subscribers land on their prayer times, in the campaign they just joined.
  const path = sitePath({ lang: sub.language, defaultLang: result.defaultLanguage, campaignSlug: result.joined?.slug, page: 'manage' })
  return sendRedirect(event, `${path}?confirmed=1`, 302)
}

// Confirm link from the email sent when the signup form asked for prayer
// times for an address already confirmed on the site: adds them and lands on
// the campaign, like a first confirmation.
export async function addTimesLink(event: H3Event, ctx: SiteContext, token: string) {
  const result = await withOrg(useDb(), ctx.orgId, async (tx) => {
    const taken = await takeSignupRequest(tx, token)
    if (!taken) return null
    const data = await loadSiteData(tx)
    const campaign = data.campaigns.find(c => c.id === taken.campaignId)
    const state = campaign ? stateOf(data, campaign) : null
    if (!campaign || (state !== 'active' && state !== 'upcoming') || data.site.status === 'archived') return null
    const { subscription: owner } = await signupTarget(tx, taken.request.email)
    if (owner?.id !== taken.subscriptionId) return null
    const res = await createWebSignup(tx, { ...taken.request, campaign, preVerified: true })
    return {
      news: taken.request.consents.platformNews ? { email: taken.request.email, name: taken.request.name ?? null } : null,
      sub: res.subscription,
      welcome: await prepareWelcomeMail(tx, ctx.orgId, res.subscription),
      defaultLanguage: data.site.default_language,
      slug: campaignSegment(campaign, data.current?.campaign.id),
      campaign,
      timeKept: res.timeKept
    }
  })
  if (!result) return sendRedirect(event, '/notice/link_invalid', 302)
  const { sub } = result
  setManageCookie(event, ctx.orgId, sub.id, sub.manage_version)
  await signInSubscriber(event, sub.user_id)
  if (result.news) background(event, grantPlatformNews(result.news.email, result.news.name, signupCapture(event, ctx, sub.language), result.campaign))
  background(event, deliver(result.welcome))
  const path = sitePath({ lang: sub.language, defaultLang: result.defaultLanguage, campaignSlug: result.slug, page: 'manage' })
  return sendRedirect(event, `${path}?confirmed=1${result.timeKept ? `&kept=${result.timeKept}` : ''}`, 302)
}

// Confirm link from the "notify me" email: the request starts counting, and
// the address that opened it gets the site-updates consent.
export async function notifyLink(event: H3Event, ctx: SiteContext, token: string) {
  const capture = { surface: 'notify_form', source: ctx.host, ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null }
  const ok = await withOrg(useDb(), ctx.orgId, async tx => !!(await confirmNotify(tx, token, capture)))
  return sendRedirect(event, ok ? '/notice/notify_confirmed' : '/notice/link_invalid', 302)
}

// The button on /restart/<token>, from the link a site's team emails to
// someone who unsubscribed themselves: the person's own press restarts their
// reminders. Opening the page (a GET) changes nothing.
export async function restartPost(event: H3Event, ctx: SiteContext, token: string) {
  const path = await withOrg(useDb(), ctx.orgId, async (tx) => {
    const site = await tx.selectFrom('pt_site').select(['status', 'languages', 'default_language']).executeTakeFirst()
    if (!site || site.status === 'archived') return null
    const sub = await restartSubscription(tx, token)
    if (!sub) return null
    return sitePath({ lang: site.languages.includes(sub.language) ? sub.language : null, defaultLang: site.default_language, page: 'notice', rest: ['restarted'] })
  })
  return sendRedirect(event, path ?? '/notice/link_invalid', 303)
}

const ANSWERS: CheckinResponse[] = ['yes', 'sometimes', 'no']

export async function checkinAnswer(event: H3Event, ctx: SiteContext, token: string, answer: string) {
  if (!ANSWERS.includes(answer as CheckinResponse)) return sendRedirect(event, '/notice/link_invalid', 302)
  const ok = await withOrg(useDb(), ctx.orgId, async (tx) => {
    const checkin = await tx.selectFrom('pt_checkin').select(['id', 'subscription_id']).where('token_hash', '=', hashToken(token)).executeTakeFirst()
    if (!checkin) return false
    const now = new Date()
    await tx.updateTable('pt_checkin').set({ response: answer as CheckinResponse, responded_at: now }).where('id', '=', checkin.id).execute()
    const sub = await tx.selectFrom('pt_subscription').select(['status']).where('id', '=', checkin.subscription_id).executeTakeFirst()
    if (!sub) return false
    if (answer === 'no') {
      if (sub.status !== 'unsubscribed') await setSubscriptionStatus(tx, checkin.subscription_id, 'unsubscribed', 'person')
    } else {
      await tx.updateTable('pt_subscription').set({ checkin_cycle_started_at: now, last_activity_at: now, updated_at: now }).where('id', '=', checkin.subscription_id).execute()
      if (sub.status === 'inactive') await recordActivity(tx, checkin.subscription_id)
    }
    return true
  })
  return sendRedirect(event, ok ? `/notice/checkin_${answer}` : '/notice/link_invalid', 302)
}

export async function legacySubscription(orgId: string, kind: 'manage' | 'fuel' | 'ics', key: string): Promise<{ id: string, manage_version: number } | null> {
  if (!key) return null
  const legacy = await useDb()
    .selectFrom('pt_legacy_key')
    .select('subscription_id')
    .where('org_id', '=', orgId)
    .where('kind', '=', kind)
    .where('key_hash', '=', hashToken(key))
    .executeTakeFirst()
  if (!legacy?.subscription_id) return null
  const subId = legacy.subscription_id
  const sub = await withOrg(useDb(), orgId, tx => tx.selectFrom('pt_subscription').select(['id', 'manage_version']).where('id', '=', subId).where('anonymized_at', 'is', null).executeTakeFirst())
  return sub ?? null
}

export async function legacyManage(event: H3Event, ctx: SiteContext, key: string) {
  const sub = await legacySubscription(ctx.orgId, 'manage', key)
  if (!sub) return rewriteView(event, '/notice/link_invalid', 404)
  setManageCookie(event, ctx.orgId, sub.id, sub.manage_version)
  return sendRedirect(event, '/manage', 302)
}

// WordPress-era addresses (see legacy-paths.ts). True when it redirected.
export async function legacyRedirect(event: H3Event, ctx: SiteContext, segments: string[], site: LegacySite): Promise<boolean> {
  const target = legacyTarget(segments, getRequestURL(event).searchParams, site)
  if (!target) return false
  if (target.kind === 'redirect') {
    await sendRedirect(event, target.to, 301)
    return true
  }
  const sub = await legacySubscription(ctx.orgId, 'fuel', target.key)
  await sendRedirect(event, sub ? `${target.base}#p=${personalToken(ctx.orgId, sub.id)}` : target.base, sub ? 302 : 301)
  return true
}

// Unsubscribe: the confirm form on /u/<token> and RFC 8058 one-click
// (`List-Unsubscribe=One-Click`) from mail clients. Handled in middleware so
// GET /u/<token> still renders the confirm page. For a subscription linked to
// an account, the form's `scope=all` stops that account's reminders on every
// site, and `scope=all_emails` also withdraws its marketing emails.
// `scope=stop`, `pause` or `resume` acts on only the prayer time named by `time`.
export async function unsubscribePost(event: H3Event, ctx: SiteContext, token: string) {
  const raw = (await readRawBody(event, 'utf8')) ?? ''
  const oneClick = raw.includes('List-Unsubscribe=One-Click')
  const form = new URLSearchParams(raw)
  const scope = oneClick ? null : form.get('scope')
  const all = scope === 'all' || scope === 'all_emails'
  const link = parseLink(token, 'u')
  if (scope === 'stop' || scope === 'pause' || scope === 'resume') {
    const time = form.get('time')
    const done = link && link.orgId === ctx.orgId && isUuid(time)
      ? await withOrg(useDb(), ctx.orgId, async (tx) => {
        if (scope === 'stop') return await stopCommitment(tx, link.subscriptionId, time)
        const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', link.subscriptionId).executeTakeFirst()
        return !!sub && !!(await updateCommitment(tx, sub, time, { paused: scope === 'pause' }))
      })
      : false
    return sendRedirect(event, done ? `/u/${token}?done=${scope}` : '/notice/link_invalid', 303)
  }
  const found = link && link.orgId === ctx.orgId
    ? await withOrg(useDb(), ctx.orgId, async (tx) => {
      const sub = await tx.selectFrom('pt_subscription').select(['id', 'status', 'user_id']).where('id', '=', link.subscriptionId).where('anonymized_at', 'is', null).executeTakeFirst()
      if (!sub) return null
      if (sub.status !== 'unsubscribed') await setSubscriptionStatus(tx, sub.id, 'unsubscribed', 'person')
      return { userId: sub.user_id }
    })
    : null
  const ok = !!found
  const userId = all ? found?.userId ?? null : null
  if (userId) {
    await unsubscribeEverywhere(useDb(), userId, {
      newsOrgId: await staffOrgId(),
      remindersOnly: scope === 'all',
      capture: { wording: { key: 'unsubscribe.all_emails' }, surface: 'unsubscribe_page', source: ctx.host, ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null }
    })
  }
  if (oneClick) {
    setResponseStatus(event, ok ? 200 : 404)
    setResponseHeader(event, 'content-type', 'text/plain; charset=utf-8')
    return ok ? 'Unsubscribed' : 'Not found'
  }
  return sendRedirect(event, !ok ? '/notice/link_invalid' : !userId ? '/notice/unsubscribed' : scope === 'all' ? '/notice/unsubscribed_all' : '/notice/unsubscribed_all_emails', 303)
}

// Opening the one-click address of a reminder shows the subscription's stop
// reminders page.
export function leaveLink(event: H3Event, ctx: SiteContext, token: string) {
  const link = parseLink(token, 'l')
  return sendRedirect(event, link && link.orgId === ctx.orgId ? `/u/${unsubscribeToken(ctx.orgId, link.subscriptionId)}` : '/notice/link_invalid', 302)
}

// Leaving one campaign from a reminder: one-click from mail clients, handled
// like unsubscribePost.
export async function leaveCampaignPost(event: H3Event, ctx: SiteContext, token: string) {
  const raw = (await readRawBody(event, 'utf8')) ?? ''
  const oneClick = raw.includes('List-Unsubscribe=One-Click')
  const link = parseLink(token, 'l')
  let ok = false
  if (link?.campaignId && link.orgId === ctx.orgId) {
    const campaignId = link.campaignId
    ok = await withOrg(useDb(), ctx.orgId, async (tx) => {
      const sub = await tx.selectFrom('pt_subscription').select('id').where('id', '=', link.subscriptionId).where('anonymized_at', 'is', null).executeTakeFirst()
      if (!sub) return false
      await leaveCampaign(tx, sub.id, campaignId)
      return true
    })
  }
  if (oneClick) {
    setResponseStatus(event, ok ? 200 : 404)
    setResponseHeader(event, 'content-type', 'text/plain; charset=utf-8')
    return ok ? 'Unsubscribed' : 'Not found'
  }
  return sendRedirect(event, ok ? '/notice/left_campaign' : '/notice/link_invalid', 303)
}
