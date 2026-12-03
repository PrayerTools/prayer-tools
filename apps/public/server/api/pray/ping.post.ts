import { withOrg } from '@prayertools/shared/db/scope'
import { campaignById } from '@prayertools/shared/campaigns'
import { openEntry } from '@prayertools/shared/progress'
import { recordPing } from '@prayertools/shared/pings'
import { prayingNowCached } from '@prayertools/shared/stats'
import { useDb } from '../../utils/db'
import { limit, readJson } from '../../utils/request'
import { siteContext } from '../../utils/site-context'
import { sessionUserId } from '../../utils/account-session'
import { prayerMinutes, prayingSubscription, visitorKey } from '../../utils/prayer'
import { isUuid } from '../../lib/input'
import { forwardInBackground } from '../../utils/analytics'

export default defineEventHandler(async (event) => {
  const ctx = siteContext(event)
  limit(event, 'ping', 20, 60_000)
  const body = await readJson(event, 4096)
  if (!isUuid(body.id) || !isUuid(body.campaign)) throw createError({ statusCode: 400 })
  const day = Number.isInteger(body.day) && (body.day as number) > 0 ? body.day as number : null
  const source = body.source === 'manage' ? 'manage' : 'porch'
  const userId = await sessionUserId(event)
  const result = await withOrg(useDb(), ctx.orgId, async (tx) => {
    const subscriptionId = await prayingSubscription(tx, event, ctx.orgId, body.p, userId)
    const ping = await recordPing(tx, {
      id: body.id as string,
      campaignId: body.campaign as string,
      day,
      language: typeof body.language === 'string' ? body.language.slice(0, 10) : null,
      source,
      subscriptionId,
      userId: null,
      visitor: visitorKey(ctx.orgId, body.visitor),
      country: getRequestHeader(event, 'cf-ipcountry')?.slice(0, 2) ?? null
    })
    if (!ping) throw createError({ statusCode: 404 })
    const campaign = ping.first && ping.subscriptionId ? await campaignById(tx, body.campaign) : null
    const position = campaign && ping.subscriptionId ? await openEntry(tx, ping.subscriptionId, campaign, day) : null
    // The prayer timer asks once for how long the person said they would pray.
    const minutes = body.minutes === true && subscriptionId ? await prayerMinutes(tx, subscriptionId, body.campaign as string) : null
    // The one pinging is praying, whatever the cached count says.
    return { ping, position, minutes, now: Math.max(1, await prayingNowCached(tx, ctx.orgId)) }
  })
  if (result.ping.first) {
    forwardInBackground(event, { orgId: ctx.orgId, slug: ctx.slug, host: ctx.host }, {
      event_type: 'prayer_fuel_viewed',
      language: typeof body.language === 'string' ? body.language : null,
      campaignId: body.campaign as string,
      metadata: { source, content_day: day, subscription_id: result.ping.subscriptionId ?? undefined }
    })
  }
  return { ok: true, praying_now: result.now, position: result.position, minutes: result.minutes }
})
