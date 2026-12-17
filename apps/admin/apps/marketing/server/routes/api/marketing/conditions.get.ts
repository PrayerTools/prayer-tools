import { listConditions, listPurposes } from '../../../../lib/lists'

// What lists can be built from on this org: the conditions (without how they
// resolve) and the consent purposes a list can be emailed under.
export default defineMarketingHandler('marketing.access', async (_event, tx, ctx) => {
  const host = marketingHost()
  const mtx = marketingTx(tx)
  const conditions = await listConditions(host, mtx, ctx.orgId)
  return {
    conditions: conditions.map(({ key, label, group, params, returns }) => ({ key, label, group: group ?? null, params, returns })),
    purposes: await listPurposes(host, mtx, ctx.orgId)
  }
})
