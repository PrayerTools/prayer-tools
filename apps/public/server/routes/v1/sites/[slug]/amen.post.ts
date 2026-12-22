// "Amen" from the app with a client-generated id, used as the session id:
// repeats are ignored, so prayers made offline sync later without double
// counting. A session that was pinged is completed, ending at `prayed_at`
// (within its start and now); otherwise one is
// recorded as a finished prayer at `prayed_at`. `group_size` ("Praying as a
// group?") counts the group's prayers once per session, whether it comes
// with the first Amen or with a later one for the same id.
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { campaignById } from '@prayertools/shared/campaigns'
import { openEntry } from '@prayertools/shared/progress'
import { countPastSession } from '@prayertools/shared/prayer-stats'
import { useDb } from '../../../../utils/db'
import { limit, readJson } from '../../../../utils/request'
import { apiSite, appSubscription, requireDevice } from '../../../../utils/app-api'
import { countPrayer, MAX_SESSION_SECONDS } from '../../../../utils/prayer'
import { isUuid } from '../../../../lib/input'
import { forwardInBackground } from '../../../../utils/analytics'
import { bumpStat } from '@prayertools/shared/stats'
import { localDateOf } from '@prayertools/shared/dates'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  limit(event, 'v1-amen', 60, 60_000)
  const site = await apiSite(getRouterParam(event, 'slug'))
  const body = await readJson(event, 4096)
  if (!isUuid(body.id) || !isUuid(body.campaign)) throw createError({ statusCode: 400 })
  const day = Number.isInteger(body.day) && (body.day as number) > 0 ? body.day as number : null
  const language = typeof body.language === 'string' ? body.language.slice(0, 10) : null
  const prayedAt = typeof body.prayed_at === 'string' && !Number.isNaN(Date.parse(body.prayed_at)) ? new Date(body.prayed_at) : new Date()
  if (prayedAt.getTime() > Date.now() + 300_000 || prayedAt.getTime() < Date.now() - 90 * 86_400_000) throw createError({ statusCode: 400, statusMessage: 'prayed_at' })
  const seconds = Math.min(MAX_SESSION_SECONDS, Math.max(0, Math.round(Number(body.seconds) || 0)))
  if (body.group_size !== undefined && body.group_size !== null && (!Number.isInteger(body.group_size) || (body.group_size as number) < 2 || (body.group_size as number) > 10_000)) {
    throw createError({ statusCode: 400, statusMessage: 'group_size' })
  }
  const groupSize = typeof body.group_size === 'number' ? body.group_size : null
  let groupCounted = false
  const created = await withOrg(useDb(), site.orgId, async (tx) => {
    const campaign = await campaignById(tx, body.campaign)
    if (!campaign) throw createError({ statusCode: 404 })
    // The group's prayers on the day they prayed, as the web's "Praying as a group?" counts them.
    const countGroup = async () => {
      await bumpStat(tx, campaign.id, localDateOf(prayedAt, campaign.timezone), 'group_prayers', groupSize!)
      groupCounted = true
    }
    const existing = await sql<{ completed: boolean, group_size: number }>`SELECT completed, group_size FROM pt_prayer_session WHERE id = ${body.id} LIMIT 1`.execute(tx)
    if (existing.rows[0]) {
      // Ends when the phone says Amen was said (an Amen sent late, after the
      // phone was offline, keeps its day), never before the session's start
      // or its last ping, nor in the future.
      if (!existing.rows[0].completed) await sql`UPDATE pt_prayer_session SET completed = true, last_ping_at = LEAST(now(), GREATEST(started_at, last_ping_at, ${prayedAt}::timestamptz)) WHERE id = ${body.id}`.execute(tx)
      // 1 (the column's default) until a group is counted.
      if (groupSize && existing.rows[0].group_size === 1) {
        await sql`UPDATE pt_prayer_session SET group_size = ${groupSize} WHERE id = ${body.id}`.execute(tx)
        await countGroup()
      }
      return false
    }
    const sub = await appSubscription(tx, device.userId)
    await tx.insertInto('pt_prayer_session').values({
      id: body.id as string, campaign_id: campaign.id, subscription_id: sub?.id ?? null, user_id: device.userId,
      source: 'app', day, language, country: getRequestHeader(event, 'cf-ipcountry')?.slice(0, 2) ?? null,
      started_at: prayedAt, last_ping_at: new Date(prayedAt.getTime() + seconds * 1000), seconds, completed: true, group_size: groupSize ?? 1
    }).execute()
    if (groupSize) await countGroup()
    await countPastSession(tx, campaign.id, prayedAt, seconds)
    await countPrayer(tx, campaign.id, sub?.id ?? null, 1, seconds)
    if (sub) await openEntry(tx, sub.id, campaign, day, new Date(), prayedAt)
    return true
  })
  if (groupCounted) {
    forwardInBackground(event, { orgId: site.orgId, slug: site.slug }, { event_type: 'prayer_recorded', value: groupSize!, campaignId: body.campaign as string, metadata: { source: 'app', content_day: day ?? undefined } })
  }
  if (created) {
    forwardInBackground(event, { orgId: site.orgId, slug: site.slug }, { event_type: 'prayer_fuel_viewed', anonymous_hash: device.deviceId, language, campaignId: body.campaign as string, metadata: { source: 'app', content_day: day, offline: true } })
  }
  return { ok: true, recorded: created }
})
