// Opting into the public directory: the site is listed once a Prayer.Tools
// operator approves it. `listed: false` withdraws it.
import { pgArray } from '@prayertools/shared/db/json'
import { pickCurrentCampaign } from '@prayertools/shared/setup'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { directoryCampaignFields } from '@prayertools/shared/directory'

export default definePtHandler('pt.site.manage', async (event, tx, ctx) => {
  const { listed } = await ptBody<{ listed?: boolean }>(event)
  const site = await ptSite(tx)
  if (!listed) {
    await tx.deleteFrom('pt_directory_entry').where('org_id', '=', ctx.orgId).execute()
    return { status: null }
  }
  if (site.status !== 'published') ptBadRequest('Publish the site before listing it in the directory.')
  const current = pickCurrentCampaign(await loadCampaigns(ptTx(tx)))?.campaign
  const fresh = {
    slug: ctx.orgSlug,
    name: ctx.orgName,
    ...directoryCampaignFields(current, site.default_language, ctx.orgName),
    languages: pgArray(site.languages),
    status: 'requested' as const,
    requested_at: new Date(),
    updated_at: new Date()
  }
  // A re-request also refreshes what the listing shows.
  await tx.insertInto('pt_directory_entry').values({ org_id: ctx.orgId, ...fresh } as never)
    .onConflict(oc => oc.column('org_id').doUpdateSet(fresh as never))
    .execute()
  return { status: 'requested' }
})
