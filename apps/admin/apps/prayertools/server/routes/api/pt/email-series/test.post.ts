// "Send me a test" for one series email, to the signed-in team member.
import { db } from '#core/server/utils/database'
import { enqueueMail } from '#core/server/utils/mail'
import { PT_STREAMS } from '@prayertools/shared/email/mail'
import { loadOrgMailContext, loadSiteMailContext } from '@prayertools/shared/email/templates'

export default defineMarketingHandler('marketing.send', async (event, tx, ctx) => {
  const b = await ptBody<{ emailId?: string, language?: string, campaignId?: string, goal?: string }>(event)
  const user = await db.selectFrom('users').select(['email']).where('id', '=', ctx.userId).executeTakeFirstOrThrow()
  if (!user.email) ptBadRequest('Your account has no email address.')
  const rendered = await ptSeriesPreview(tx, ctx, b.emailId, b.language, b.campaignId, b.goal, { test: true })
  const mail = rendered.stream === 'site' ? await loadSiteMailContext(ptTx(tx), ctx.orgId) : await loadOrgMailContext(ptTx(tx), ctx.orgId)
  await enqueueMail(tx, {
    stream: rendered.stream === 'site' ? PT_STREAMS.site.id : PT_STREAMS.platform.id,
    orgId: ctx.orgId,
    to: user.email,
    fromName: mail.fromName,
    fromLocal: mail.fromLocal,
    replyTo: mail.replyTo ?? undefined,
    subject: `[Test] ${rendered.subject}`,
    html: rendered.html,
    text: rendered.text
  })
  return { sentTo: user.email }
})
