// Changes the site's address ({slug}.prayer.tools). The previous subdomain is
// kept as an alias, so old links and short links redirect to the new address.
import { formerSlugOfAnotherOrg, subdomainHostname } from '@prayertools/shared/site'

export default definePtHandler('pt.site.manage', async (event, tx, ctx) => {
  const { slug } = await ptBody<{ slug?: string }>(event)
  const s = String(slug ?? '').trim().toLowerCase()
  if (s === ctx.orgSlug) return { slug: s }
  const err = ptSlugError(s)
  if (err) ptBadRequest(err)
  const taken = await tx.selectFrom('orgs').select('id').where('slug', '=', s).executeTakeFirst()
  if (taken || await ptSendingAddressTaken(s, ctx.orgId) || await formerSlugOfAnotherOrg(ptAdminDb(), s, ctx.orgId)) {
    throw createError({ statusCode: 409, statusMessage: 'That address is already taken.' })
  }
  await tx.updateTable('orgs').set({ slug: s, updated_at: new Date().toISOString() }).where('id', '=', ctx.orgId).execute()
  await tx.updateTable('pt_directory_entry').set({ slug: s }).where('org_id', '=', ctx.orgId).execute()
  await tx.deleteFrom('pt_site_alias').where('hostname', '=', subdomainHostname(s)).where('org_id', '=', ctx.orgId).execute()
  if (ctx.orgSlug) {
    await tx.insertInto('pt_site_alias').values({ hostname: subdomainHostname(ctx.orgSlug), org_id: ctx.orgId }).onConflict(oc => oc.column('hostname').doUpdateSet({ org_id: ctx.orgId })).execute()
  }
  return { slug: s }
})
