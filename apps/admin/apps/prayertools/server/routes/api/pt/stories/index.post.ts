// A story the champion adds themselves, for a campaign's landing page. It is
// theirs to publish, so it may be published and is published at once.
export default definePtHandler('pt.messages.write', async (event, tx) => {
  const b = await ptBody<{ body?: unknown, name?: unknown, use_name?: unknown, campaign_id?: unknown }>(event)
  const body = typeof b.body === 'string' ? b.body.trim().slice(0, 20_000) : ''
  if (!body) ptBadRequest('Write the story first.')
  const name = typeof b.name === 'string' ? b.name.trim().slice(0, 200) || null : null
  const campaignId = typeof b.campaign_id === 'string' ? b.campaign_id : null
  const campaign = campaignId ? await tx.selectFrom('pt_campaign').select('id').where('id', '=', campaignId).executeTakeFirst() : null
  if (campaignId && !campaign) ptNotFound('Campaign not found.')
  const site = await ptSite(tx)
  const story = await tx.insertInto('pt_story').values({
    campaign_id: campaign?.id ?? null,
    conversation_id: null,
    name,
    body,
    language: site.default_language,
    may_publish: true,
    may_platform: false,
    use_name: b.use_name === true && !!name,
    wording_version: 'champion',
    published: true,
    published_at: new Date()
  }).returning('id').executeTakeFirstOrThrow()
  return { id: story.id }
})
