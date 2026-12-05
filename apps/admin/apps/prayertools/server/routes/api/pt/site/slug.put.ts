// Changes the site's address ({slug}.prayer.tools). Old links on the previous
// subdomain stop working, so the UI asks for confirmation.
export default definePtHandler('pt.site.manage', async (event, tx, ctx) => {
  const { slug } = await ptBody<{ slug?: string }>(event)
  const s = String(slug ?? '').trim().toLowerCase()
  if (s === ctx.orgSlug) return { slug: s }
  const err = ptSlugError(s)
  if (err) ptBadRequest(err)
  const taken = await tx.selectFrom('orgs').select('id').where('slug', '=', s).executeTakeFirst()
  if (taken || await ptSendingAddressTaken(s, ctx.orgId)) throw createError({ statusCode: 409, statusMessage: 'That address is already taken.' })
  await tx.updateTable('orgs').set({ slug: s, updated_at: new Date().toISOString() }).where('id', '=', ctx.orgId).execute()
  await tx.updateTable('pt_directory_entry').set({ slug: s }).where('org_id', '=', ctx.orgId).execute()
  return { slug: s }
})
