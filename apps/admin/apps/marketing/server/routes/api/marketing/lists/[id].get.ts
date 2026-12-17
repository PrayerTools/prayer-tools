export default defineMarketingHandler('marketing.access', async (event, tx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const list = await tx.selectFrom('marketing_list').select(['id', 'name', 'purpose', 'rules', 'created_at', 'updated_at']).where('id', '=', id).executeTakeFirst()
  if (!list) marketingNotFound('List not found.')
  // Emails waiting to go out that will use this list's rules as they are then.
  const waiting = await tx.selectFrom('marketing_email')
    .select(['id', 'status', 'scheduled_at', 'versions', 'source_language'])
    .where('status', 'in', ['draft', 'scheduled'])
    .where(eb => eb(eb.val(`list:${id}`), '=', eb.fn.any('audiences')))
    .execute()
  return { list, usedBy: waiting.map(e => ({ id: e.id, status: e.status, scheduled_at: e.scheduled_at, subject: e.versions[e.source_language]?.subject ?? '' })) }
})
