// Templates to start an email from: the host's built-in ones, then the org's.
export default defineMarketingHandler('marketing.access', async (_event, tx, ctx) => {
  const host = marketingHost()
  const builtin = host.builtinTemplates ? await host.builtinTemplates(marketingTx(tx), ctx.orgId) : []
  const templates = await tx.selectFrom('marketing_template')
    .select(['id', 'name', 'versions', 'source_language', 'editor', 'updated_at'])
    .orderBy('name')
    .execute()
  return { builtin, templates }
})
