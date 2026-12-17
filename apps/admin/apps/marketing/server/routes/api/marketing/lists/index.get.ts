// The org's saved lists, by name.
export default defineMarketingHandler('marketing.access', async (_event, tx) => {
  const lists = await tx.selectFrom('marketing_list').select(['id', 'name', 'purpose', 'rules', 'updated_at']).orderBy('name').execute()
  return { lists }
})
