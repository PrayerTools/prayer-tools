// How many people have signed up on the site, for the warning before changing its address.
export default definePtHandler('pt.site.manage', async (_event, tx) => {
  const row = await tx.selectFrom('pt_subscription').select(eb => eb.fn.countAll<string>().as('n')).executeTakeFirst()
  return { signups: Number(row?.n ?? 0) }
})
