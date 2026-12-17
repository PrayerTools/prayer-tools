// The email series the site's intercessors (or, in the staff org, champions)
// get, with how many people are on each and how many got each email.
export default defineMarketingHandler('marketing.access', async (event, tx, ctx) => {
  const q = getQuery(event)
  return await ptSeriesOverview(tx, ctx, q.campaignId)
})
