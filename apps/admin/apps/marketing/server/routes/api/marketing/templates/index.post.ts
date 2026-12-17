import { jsonb } from '../../../../../lib/db'

// Saves an email's versions as one of the org's templates.
export default defineMarketingHandler('marketing.send', async (event, tx, ctx) => {
  const b = await marketingBody(event)
  const name = String(b.name ?? '').trim().slice(0, 120)
  if (!name) marketingBadRequest('Name the template.')
  const { languages } = await marketingHost().languages(marketingTx(tx), ctx.orgId)
  const input = marketingDraftInput(b, languages.map(l => l.code))
  const row = await tx.insertInto('marketing_template')
    .values({ name, versions: jsonb(input.versions), source_language: input.sourceLanguage, editor: b.editor === 'builder' ? 'builder' : null, created_by: ctx.userId })
    .returning('id').executeTakeFirstOrThrow()
  return { id: row.id }
})
