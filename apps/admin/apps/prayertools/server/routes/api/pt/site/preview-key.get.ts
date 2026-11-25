// The site's preview key, for links that open a draft site or campaign.
export default definePtHandler('pt.site.read', async (_event, tx, ctx) => ({ key: await ptPreviewKey(tx, ctx) }))
