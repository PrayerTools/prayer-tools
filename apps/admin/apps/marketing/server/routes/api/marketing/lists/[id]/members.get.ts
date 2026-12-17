import { collectRecipients } from '../../../../../../lib/audiences'
import type { ListGroup } from '../../../../../../lib/types'

// The people a saved list emails right now, a page at a time.
export default defineMarketingHandler('marketing.access', async (event, tx, ctx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const list = await tx.selectFrom('marketing_list').select(['purpose', 'rules']).where('id', '=', id).executeTakeFirst()
  if (!list) marketingNotFound('List not found.')
  const q = getQuery(event)
  const offset = Math.max(0, Number(q.offset) || 0)
  const limit = Math.min(200, Math.max(1, Number(q.limit) || 50))
  const r = await collectRecipients(marketingHost(), marketingTx(tx), ctx.orgId, [], [{ purpose: list.purpose, rules: list.rules as ListGroup }])
  const people = r.eligible.sort((a, b) => a.address.localeCompare(b.address))
  return {
    total: people.length,
    people: people.slice(offset, offset + limit).map(p => ({ contactId: p.contactId, address: p.address, firstName: p.firstName ?? null, language: p.language }))
  }
})
