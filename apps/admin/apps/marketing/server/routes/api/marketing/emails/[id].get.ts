export default defineMarketingHandler('marketing.access', async (event, tx) => {
  const id = getRouterParam(event, 'id')
  if (!marketingIsUuid(id)) marketingNotFound()
  const email = await tx.selectFrom('marketing_email').selectAll().where('id', '=', id).executeTakeFirst()
  if (!email) marketingNotFound('Email not found.')
  const reasons = await tx
    .selectFrom('marketing_delivery')
    .select(['status', 'skip_reason', eb => eb.fn.countAll<string>().as('n')])
    .where('email_id', '=', id)
    .where('status', 'in', ['skipped', 'failed', 'pending'])
    .groupBy(['status', 'skip_reason'])
    .execute()
  const pending = reasons.filter(r => r.status === 'pending').reduce((s, r) => s + Number(r.n), 0)
  // Each link's clicks: people who clicked it and clicks in all.
  const links = await tx
    .selectFrom('marketing_click')
    .select(['link_index', 'url', eb => eb.fn.count<string>('delivery_id').distinct().as('people'), eb => eb.fn.countAll<string>().as('clicks')])
    .where('email_id', '=', id)
    .groupBy(['link_index', 'url'])
    .orderBy('link_index')
    .execute()
  return {
    email,
    pending,
    links: links.map(l => ({ url: l.url, people: Number(l.people), clicks: Number(l.clicks) })),
    skipReasons: Object.fromEntries(reasons.filter(r => r.status === 'skipped').map(r => [r.skip_reason ?? 'other', Number(r.n)]))
  }
})
