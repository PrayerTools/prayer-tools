// One series email as people receive it, with sample details, for the preview panel.
export default defineMarketingHandler('marketing.access', async (event, tx, ctx) => {
  const q = getQuery(event)
  const r = await ptSeriesPreview(tx, ctx, q.emailId, q.language, q.campaignId, q.goal)
  return { subject: r.subject, html: r.html }
})
