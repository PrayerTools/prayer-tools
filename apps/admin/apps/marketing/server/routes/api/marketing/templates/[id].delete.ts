export default defineMarketingHandler('marketing.send', async (event, tx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const res = await tx.deleteFrom('marketing_template').where('id', '=', id).executeTakeFirst()
  if (!Number(res.numDeletedRows)) marketingNotFound('Template not found.')
  return { ok: true }
})
