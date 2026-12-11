// Stopping an email series from the link in its emails: the confirm page's
// form and one-click unsubscribe from mail clients (RFC 8058). Intercessors'
// links live on the site, champions' on the platform host.
import type { H3Event } from 'h3'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountById } from '@prayertools/shared/accounts'
import { parseLink } from '@prayertools/shared/links'
import { setChampionSeries, stopIntercessorSeries } from '@prayertools/shared/email/series-enroll'
import { useDb } from './db'
import { clientIp, requestHost } from './request'
import { staffOrgId } from './staff'
import type { SiteContext } from './site-context'

function captureOf(event: H3Event, surface: string) {
  return { surface, source: requestHost(event), ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null }
}

async function reply(event: H3Event, ok: boolean, notice: string) {
  const raw = (await readRawBody(event, 'utf8')) ?? ''
  if (raw.includes('List-Unsubscribe=One-Click')) {
    setResponseStatus(event, ok ? 200 : 404)
    setResponseHeader(event, 'content-type', 'text/plain; charset=utf-8')
    return ok ? 'Unsubscribed' : 'Not found'
  }
  return sendRedirect(event, ok ? notice : notice.startsWith('/my') ? '/my' : '/notice/link_invalid', 303)
}

export async function seriesStopPost(event: H3Event, ctx: SiteContext, token: string) {
  const link = parseLink(token, 'x')
  const ok = !!link && link.orgId === ctx.orgId
    && await withOrg(useDb(), ctx.orgId, tx => stopIntercessorSeries(tx, link.subscriptionId, captureOf(event, 'series_stop_link')))
  return await reply(event, ok, '/notice/series_stopped')
}

// The account a champion's stop link names, when the link is for this server's staff org.
export async function championStopAccount(token: string): Promise<{ id: string, email: string | null } | null> {
  const link = parseLink(token, 'y')
  if (!link || link.orgId !== await staffOrgId()) return null
  return await accountById(useDb(), link.subscriptionId)
}

export async function championSeriesStopPost(event: H3Event, token: string) {
  const account = await championStopAccount(token)
  const ok = !!account && await withOrg(useDb(), await staffOrgId(), async (tx) => {
    await setChampionSeries(tx, account.id, account.email, false, captureOf(event, 'series_stop_link'))
    return true
  })
  return await reply(event, ok, '/my?notice=series_stopped')
}
