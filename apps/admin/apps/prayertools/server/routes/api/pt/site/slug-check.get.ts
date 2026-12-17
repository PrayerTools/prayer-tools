// Whether the site can move to ?slug=…; its own sending address counts as free.
export default definePtHandler('pt.site.manage', async (event, _tx, ctx) => {
  const q = getQuery(event)
  return await ptSlugCheck(typeof q.slug === 'string' ? q.slug.trim().toLowerCase() : '', ctx.orgId)
})
