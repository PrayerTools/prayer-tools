import { collectRecipients } from '../../../../../lib/audiences'

// How many people a list's rules reach right now: emailed (opted in under the
// purpose, not suppressed), left out for lack of consent, and per language.
export default defineMarketingHandler('marketing.access', async (event, tx, ctx) => {
  const b = await marketingBody<{ purpose?: unknown, rules?: unknown }>(event)
  const [def] = (await marketingParseLists(tx, ctx.orgId, [{ purpose: b.purpose, rules: b.rules }]))!
  const r = await collectRecipients(marketingHost(), marketingTx(tx), ctx.orgId, [], [def!])
  const languages: Record<string, number> = {}
  for (const m of r.eligible) languages[m.language] = (languages[m.language] ?? 0) + 1
  return { count: r.eligible.length, notConsented: r.noConsent.length, suppressed: r.suppressed.length, languages }
})
