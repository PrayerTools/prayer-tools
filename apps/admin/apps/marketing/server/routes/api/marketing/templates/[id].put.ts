// Renames one of the org's templates.
export default defineMarketingHandler('marketing.send', async (event, tx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const b = await marketingBody(event)
  const name = String(b.name ?? '').trim().slice(0, 120)
  if (!name) marketingBadRequest('Name the template.')
  const res = await tx.updateTable('marketing_template').set({ name, updated_at: new Date() }).where('id', '=', id).executeTakeFirst()
  if (!Number(res.numUpdatedRows)) marketingNotFound('Template not found.')
  return { ok: true }
})
