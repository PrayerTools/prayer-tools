import { orgTesters } from '../../../../lib/testers'

// Who tests can go to: the org's team and contacts tagged "tester".
export default defineMarketingHandler('marketing.send', async (_event, tx, ctx) => {
  return { testers: await orgTesters(tx, ctx.orgId, ctx.userId) }
})
