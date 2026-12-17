import { jsonb } from '../../../../../lib/db'

export default defineMarketingHandler('marketing.send', async (event, tx, ctx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const b = await marketingBody<{ name?: unknown, purpose?: unknown, rules?: unknown }>(event)
  const name = String(b.name ?? '').trim().slice(0, 120)
  if (!name) marketingBadRequest('Give the list a name.')
  const [def] = (await marketingParseLists(tx, ctx.orgId, [{ purpose: b.purpose, rules: b.rules }]))!
  const res = await tx.updateTable('marketing_list')
    .set({ name, purpose: def!.purpose, rules: jsonb(def!.rules), updated_at: new Date() })
    .where('id', '=', id).executeTakeFirst()
  if (!Number(res.numUpdatedRows)) marketingNotFound('List not found.')
  return { ok: true }
})
