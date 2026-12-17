import { renderEmail } from '../../../../lib/render'
import { orgTesters, pickTesters } from '../../../../lib/testers'
import { signToken, unsubscribeUrls } from '../../../../lib/tokens'

// A test to chosen testers (the team and contacts tagged "tester"), or to the
// signed-in member when none are named: with the test banner and an
// unsubscribe link that changes nothing.
export default defineMarketingHandler('marketing.send', async (event, tx, ctx) => {
  const host = marketingHost()
  const mtx = marketingTx(tx)
  const b = await marketingBody(event)
  const { languages } = await host.languages(mtx, ctx.orgId)
  const input = marketingDraftInput(b, languages.map(l => l.code))
  const lang = typeof b.lang === 'string' && languages.some(l => l.code === b.lang) ? b.lang : input.sourceLanguage
  const recipients = pickTesters(await orgTesters(tx, ctx.orgId, ctx.userId), b.to)
  if (!recipients.length) throw createError({ statusCode: 422, statusMessage: 'Your account has no verified address to send a test to.' })
  const urls = unsubscribeUrls(host.unsubscribeBaseUrl(), signToken({ o: ctx.orgId, t: true }, host.secret()))
  const purpose = await marketingAudiencePurpose(host, mtx, ctx.orgId, input.audiences)
  const sender = await host.sender(mtx, ctx.orgId)
  const sent: string[] = []
  const suppressed: string[] = []
  let shownLang = lang
  for (const r of recipients) {
    const firstName = r.name.trim().split(/\s+/)[0] || ''
    const rendered = await renderEmail(host, mtx, ctx.orgId, { versions: input.versions, source_language: input.sourceLanguage }, lang,
      { contactId: null, channelId: null, address: r.address, language: lang, firstName },
      { unsubscribeUrl: urls.page, test: true, purpose })
    shownLang = rendered.lang
    const res = await host.send({
      to: r.address,
      fromName: sender.fromName,
      fromLocal: sender.fromLocal,
      replyTo: sender.replyTo,
      subject: `[Test] ${rendered.subject}`,
      html: rendered.html,
      text: rendered.text,
      unsubscribeUrl: null,
      orgId: ctx.orgId
    })
    if (res.status === 'suppressed') suppressed.push(r.address)
    else sent.push(r.address)
  }
  if (!sent.length) throw createError({ statusCode: 422, statusMessage: 'Every chosen address is on the suppression list after a bounce or spam report, so the test wasn\'t sent. A host admin can clear it under Admin → Email → Suppressions.' })
  return { to: sent.join(', '), sent, suppressed, lang: shownLang }
})
