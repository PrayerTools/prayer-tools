import { jsonb } from '../../../../../lib/db'

export default defineMarketingHandler('marketing.send', async (event, tx, ctx) => {
  const b = await marketingBody<{ name?: unknown, purpose?: unknown, rules?: unknown }>(event)
  const name = String(b.name ?? '').trim().slice(0, 120)
  if (!name) marketingBadRequest('Give the list a name.')
  const [def] = (await marketingParseLists(tx, ctx.orgId, [{ purpose: b.purpose, rules: b.rules }]))!
  const row = await tx.insertInto('marketing_list')
    .values({ name, purpose: def!.purpose, rules: jsonb(def!.rules), created_by: ctx.userId })
    .returning('id').executeTakeFirstOrThrow()
  return { id: row.id }
})
