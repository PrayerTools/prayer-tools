// Where a library can be added: the campaigns that haven't ended on every site
// where the user writes content, each site read inside its own org, with
// whether a campaign already shows the library.
import { listUserOrgs, withOrgScope } from '#tenant/server'
import { normalizeCampaign } from '@prayertools/shared/campaigns'
import { campaignStatus } from '@prayertools/shared/setup'

export default defineEventHandler(async (event) => {
  const user = await ptUser(event)
  const id = getRouterParam(event, 'id')!
  await withOrgScope(null, tx => ptLibraryReadable(tx, id, user.userId))
  const orgs = await listUserOrgs(user.userId, { appId: 'site', permission: 'pt.content.write' as never })
  const sites = []
  for (const org of orgs) {
    const campaigns = await withOrgScope(org.id, async (scoped) => {
      const tx = ptTx(scoped)
      if (!await tx.selectFrom('pt_site').select('status').executeTakeFirst()) return null
      const rows = (await tx.selectFrom('pt_campaign').selectAll().orderBy('start_date', 'desc').orderBy('created_at', 'desc').execute())
        .map(normalizeCampaign)
        .filter(c => campaignStatus(c) !== 'ended')
      const using = new Set((await tx.selectFrom('pt_campaign_library as cl').innerJoin('pt_site_library as sl', 'sl.id', 'cl.site_library_id')
        .select('cl.campaign_id').where('sl.library_id', '=', id).execute()).map(r => r.campaign_id))
      return rows.map(c => ({
        id: c.id,
        name: c.name,
        draft: !c.published_at,
        uses: using.has(c.id),
        cadence: c.cadence,
        start_mode: c.start_mode,
        start_date: c.start_date,
        end_mode: c.end_mode,
        end_date: c.end_date,
        length_days: c.length_days
      }))
    })
    if (campaigns) sites.push({ slug: org.slug, name: org.name, campaigns })
  }
  return { sites }
})
