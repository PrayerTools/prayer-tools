// Emails that already started keep their copy of the list's rules.
export default defineMarketingHandler('marketing.send', async (event, tx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const inUse = await tx.selectFrom('marketing_email').select('id')
    .where('status', 'in', ['draft', 'scheduled'])
    .where(eb => eb(eb.val(`list:${id}`), '=', eb.fn.any('audiences')))
    .executeTakeFirst()
  if (inUse) throw createError({ statusCode: 409, statusMessage: 'A draft or scheduled email uses this list. Take it out of the email first.' })
  const res = await tx.deleteFrom('marketing_list').where('id', '=', id).executeTakeFirst()
  if (!Number(res.numDeletedRows)) marketingNotFound('List not found.')
  return { ok: true }
})
