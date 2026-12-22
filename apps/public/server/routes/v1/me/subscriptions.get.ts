// The device person's subscriptions across sites, made on the web or in the
// app (each is marked synced to the app the first time it is listed), with each campaign's
// status so the app can stop reminders for ended campaigns or inactive
// subscriptions, and the campaigns behind them with what they prayed in
// each. Also the ended campaigns they asked to hear about when they run
// again. Listed in person scope; site details read per org.
// `?held=<site>:<subscription id>,…` names the subscriptions the phone holds;
// `deleted_sites` lists those of them whose data was deleted on their site
// ("Delete my data" there), which the phone forgets instead of sending again.
import { withOrg, withPerson } from '@prayertools/shared/db/scope'
import { appNotifySites, appNotifyWaiting } from '@prayertools/shared/notify-requests'
import { siteSettings } from '@prayertools/shared/site'
import { useDb } from '../../../utils/db'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { campaignStatus, pickCurrentCampaign } from '@prayertools/shared/setup'
import { pastCampaigns } from '../../../utils/past-campaigns'
import { isUuid } from '../../../lib/input'
import { campaignJson, joinEntries, commitmentJson, requireDevice, subscriptionJson } from '../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  const subs = await withPerson(useDb(), device.userId, tx => tx
    .selectFrom('pt_subscription')
    .select(['id', 'org_id'])
    .where('user_id', '=', device.userId)
    .execute())
  const out = []
  for (const s of subs) {
    const org = await useDb().selectFrom('orgs').select(['slug', 'name', 'suspended_at']).where('id', '=', s.org_id).executeTakeFirst()
    if (!org || org.suspended_at) continue
    out.push(await withOrg(useDb(), s.org_id, async (tx) => {
      let sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', s.id).executeTakeFirstOrThrow()
      if (!sub.app_synced_at) sub = await tx.updateTable('pt_subscription').set({ app_synced_at: new Date() }).where('id', '=', sub.id).returningAll().executeTakeFirstOrThrow()
      const site = await tx.selectFrom('pt_site').select(['status', 'settings']).executeTakeFirstOrThrow()
      const campaigns = await loadCampaigns(tx)
      const commitments = await tx.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', sub.id).where('left_at', 'is', null).execute()
      const defaults = siteSettings(site.settings).default_duration_min
      const used = new Set(commitments.map(c => c.campaign_id))
      // As My prayer counts them: the site's current campaign and any not
      // ended that the person has prayer times in are current; the rest
      // they have been part of are past. An ended campaign they still have
      // prayer times in is in both lists on purpose: `campaigns` tells the
      // app it ended (and to celebrate it), `past` carries its totals.
      const current = pickCurrentCampaign(campaigns)
      const currentIds = new Set(campaigns.filter(c => used.has(c.id) && campaignStatus(c) !== 'ended').map(c => c.id))
      if (current && current.state !== 'between') currentIds.add(current.campaign.id)
      const past = await pastCampaigns(tx, sub.id, campaigns, used, currentIds)
      return {
        site: { slug: org.slug, name: org.name, status: site.status },
        subscription: subscriptionJson(sub),
        reminders: sub.status === 'active' && site.status === 'published',
        campaigns: await Promise.all(campaigns.filter(c => used.has(c.id)).map(async c => ({
          ...campaignJson(c, defaults, await joinEntries(tx, c)),
          commitments: commitments.filter(x => x.campaign_id === c.id).map(commitmentJson)
        }))),
        past: past.map(p => ({ id: p.campaign.id, slug: p.campaign.slug, name: p.campaign.name, status: campaignStatus(p.campaign), prayers: p.prayers, minutes: p.minutes }))
      }
    }))
  }
  const waiting = []
  for (const orgId of await withPerson(useDb(), device.userId, tx => appNotifySites(tx, device.userId))) {
    const org = await useDb().selectFrom('orgs').select(['slug', 'suspended_at']).where('id', '=', orgId).executeTakeFirst()
    if (!org || org.suspended_at) continue
    for (const w of await withOrg(useDb(), orgId, tx => appNotifyWaiting(tx, device.userId))) waiting.push({ site: org.slug, ...w })
  }
  const listed = new Set(out.map(o => o.site.slug))
  const deletedSites: string[] = []
  for (const pair of String(getQuery(event).held ?? '').split(',').slice(0, 100)) {
    const [slug, id] = pair.split(':')
    if (!slug || !isUuid(id) || listed.has(slug)) continue
    const org = await useDb().selectFrom('orgs').select('id').where('slug', '=', slug).executeTakeFirst()
    if (!org) continue
    const gone = await withOrg(useDb(), org.id, tx => tx.selectFrom('pt_subscription').select('id').where('id', '=', id).where('anonymized_at', 'is not', null).executeTakeFirst())
    if (gone) deletedSites.push(slug)
  }
  return { subscriptions: out, waiting_to_hear: waiting, deleted_sites: deletedSites }
})
