// Removing a domain deletes it from Cloudflare immediately, so nobody else
// can take it over while it still points at us. A legacy site host address
// becomes an alias instead, so its old links redirect to the site.
import { deleteHostname } from '@prayertools/shared/cloudflare'
import { isLegacySiteHost } from '@prayertools/shared/site'

export default definePtHandler('pt.site.manage', async (event, tx, ctx) => {
  const id = getRouterParam(event, 'id')!
  const d = await tx.selectFrom('pt_site_domain').selectAll().where('id', '=', id).where('org_id', '=', ctx.orgId).executeTakeFirst()
  if (!d) ptNotFound('Domain not found.')
  await deleteHostname(d.cf_hostname_id)
  await tx.deleteFrom('pt_site_domain').where('id', '=', id).execute()
  if (isLegacySiteHost(d.hostname)) {
    await tx.insertInto('pt_site_alias').values({ hostname: d.hostname.toLowerCase(), org_id: ctx.orgId }).onConflict(oc => oc.column('hostname').doNothing()).execute()
  }
  return { ok: true }
})
