// What the composer needs for the active site: languages, placeholders, the
// pages' wording, whether the user may send and whether the org can be part of
// a send to several orgs.
export default defineMarketingHandler('marketing.access', async (_event, tx, ctx) => {
  const host = marketingHost()
  const mtx = marketingTx(tx)
  const { languages, defaultLanguage } = await host.languages(mtx, ctx.orgId)
  const copy = host.copy ? await host.copy(mtx, ctx.orgId) : {}
  return {
    site: { id: ctx.orgId, slug: ctx.orgSlug, name: ctx.orgName },
    languages,
    defaultLanguage,
    variables: host.variableListFor ? await host.variableListFor(mtx, ctx.orgId) : host.variableList,
    copy: {
      title: copy.title ?? 'Email',
      intro: copy.intro ?? `Emails to people who opted in to hear from ${ctx.orgName}.`,
      audienceNote: copy.audienceNote ?? 'Only people who opted in are counted and emailed. Addresses that bounced or complained anywhere are left out.'
    },
    canSend: ctx.perms.has('marketing.send' as never),
    multiOrg: host.multiOrgSends ? await host.multiOrgSends(mtx, ctx.orgId) : true
  }
})
