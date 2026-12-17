// Templates for a send to several sites: the built-in ones of the first
// chosen site's host, then each chosen site's own, named with the site.
export default defineMarketingUserHandler(async (event, _tx, userId) => {
  const ids = String(getQuery(event).org_ids ?? '').split(',').filter(Boolean)
  const sites = await marketingRequireSites(userId, ids)
  const host = marketingHost()
  const builtin = sites[0] ? await marketingInOrg(sites[0].id, tx => host.builtinTemplates ? host.builtinTemplates(tx, sites[0]!.id) : Promise.resolve([])) : []
  const templates = []
  for (const site of sites) {
    const rows = await marketingInOrg(site.id, tx => tx.selectFrom('marketing_template').select(['id', 'name', 'versions', 'source_language', 'editor', 'updated_at']).orderBy('name').execute())
    templates.push(...rows.map(r => ({ ...r, name: `${r.name} · ${site.name}` })))
  }
  return { builtin, templates }
})
