// Changes the site's address ({slug}.prayer.tools). Only before anyone signs up:
// emails link to the address, and old links aren't redirected.
export default definePtHandler('pt.site.manage', async (event, tx, ctx) => {
  const { slug } = await ptBody<{ slug?: string }>(event)
  const s = String(slug ?? '').trim().toLowerCase()
  if (s === ctx.orgSlug) return { slug: s }
  const err = ptSlugError(s)
  if (err) ptBadRequest(err)
  const signup = await tx.selectFrom('pt_subscription').select('id').limit(1).executeTakeFirst()
  if (signup) throw createError({ statusCode: 409, statusMessage: 'The address can\'t change once people have signed up.' })
  const taken = await tx.selectFrom('orgs').select('id').where('slug', '=', s).executeTakeFirst()
  if (taken || await ptSendingAddressTaken(s, ctx.orgId)) throw createError({ statusCode: 409, statusMessage: 'That address is already taken.' })
  await tx.updateTable('orgs').set({ slug: s, updated_at: new Date().toISOString() }).where('id', '=', ctx.orgId).execute()
  await tx.updateTable('pt_directory_entry').set({ slug: s }).where('org_id', '=', ctx.orgId).execute()
  return { slug: s }
})
