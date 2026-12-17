import { audienceCounts, savedListCounts } from '../../../../lib/audiences'

// The audience step's counts: each audience and saved list, and the combined
// count and languages of the chosen ones plus the email's own lists.
export default defineMarketingHandler('marketing.access', async (event, tx, ctx) => {
  const b = await marketingBody<{ selected?: unknown, lists?: unknown }>(event)
  const selected = Array.isArray(b.selected) ? b.selected.map(String).filter(k => /^[a-z0-9_:.-]{1,80}$/i.test(k)) : []
  const lists = await marketingParseLists(tx, ctx.orgId, b.lists ?? []) ?? []
  const host = marketingHost()
  const mtx = marketingTx(tx)
  return { ...await audienceCounts(host, mtx, ctx.orgId, selected, lists), lists: await savedListCounts(host, mtx, ctx.orgId) }
})
