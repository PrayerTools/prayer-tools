// "Send confirmation again", for after the team corrects an address: fresh
// confirmation links bound to the contact's current primary address, for its
// subscription while that is not confirmed and for its "notify me" requests
// that address has yet to confirm. A link mailed to an earlier address no
// longer works.
import { enqueueMail } from '#core/server/utils/mail'
import { consumeRateLimit } from '#core/server/utils/rate-limit'
import { logEmails } from '@prayertools/shared/email/log'
import { PT_STREAMS } from '@prayertools/shared/email/mail'
import { loadSiteMailContext, notifyConfirmEmail, verificationEmail, type Rendered } from '@prayertools/shared/email/templates'
import { reissueNotifyTokens } from '@prayertools/shared/notify-requests'
import { reissueVerifyToken } from '@prayertools/shared/subscriptions'

// Kept in core's activity log, so they hold across processes.
const LIMIT_EVENT = 'PT_CONFIRMATION_RESENT'
const PER_CONTACT_PER_DAY = 3
const PER_MEMBER_PER_HOUR = 20

export default definePtHandler('pt.intercessors.write', async (event, tx, ctx) => {
  const contactId = getRouterParam(event, 'id')!
  const site = await ptSite(tx)
  const contact = await tx.selectFrom('records_entries').select('id').where('id', '=', contactId).where('record_type', '=', 'contacts').executeTakeFirst()
  if (!contact) ptNotFound('Contact not found.')
  const sub = await tx.selectFrom('pt_subscription').select('id').where('contact_id', '=', contactId).executeTakeFirst()
  const verify = sub ? await reissueVerifyToken(ptTx(tx), sub.id) : null
  const notify = await reissueNotifyTokens(ptTx(tx), contactId)
  const to = verify?.email ?? notify[0]?.email
  if (!to) ptBadRequest('Nothing is waiting for this person to confirm.')

  // A refusal below rolls the new links back.
  if (!(await consumeRateLimit(LIMIT_EVENT, 'contactId', contactId, 86_400_000, PER_CONTACT_PER_DAY)).allowed) {
    throw createError({ statusCode: 429, statusMessage: `A confirmation was already sent to this person ${PER_CONTACT_PER_DAY} times today. Try again tomorrow.` })
  }
  if (!(await consumeRateLimit(LIMIT_EVENT, 'userId', ctx.userId, 3_600_000, PER_MEMBER_PER_HOUR)).allowed) {
    throw createError({ statusCode: 429, statusMessage: 'You have sent many confirmations in the last hour. Try again later.' })
  }

  const mail = await loadSiteMailContext(ptTx(tx), ctx.orgId)
  const language = (code: string) => site.languages.includes(code) ? code : site.default_language
  const send = async (rendered: Rendered) => {
    await enqueueMail(tx, {
      stream: PT_STREAMS.confirmations.id,
      orgId: ctx.orgId,
      to,
      fromName: mail.fromName,
      fromLocal: mail.fromLocal,
      replyTo: mail.replyTo ?? undefined,
      subject: rendered.subject,
      html: rendered.html,
      text: rendered.text
    })
  }
  if (verify) {
    const rendered = verificationEmail(mail, language(verify.subscription.language), `${mail.siteUrl}/verify/${verify.token}`)
    await send(rendered)
    await logEmails(ptTx(tx), [{ subscriptionId: verify.subscription.id, kind: 'verify', subject: rendered.subject }])
  }
  if (notify.length) {
    const campaigns = await tx.selectFrom('pt_campaign').select(['id', 'name']).where('id', 'in', notify.map(n => n.campaignId)).execute()
    for (const n of notify) {
      const campaignName = campaigns.find(c => c.id === n.campaignId)?.name ?? ctx.orgName
      await send(notifyConfirmEmail(mail, language(n.language), { campaignName, confirmUrl: `${mail.siteUrl}/notify/${n.token}` }))
    }
  }
  return { ok: true, to, sent: (verify ? 1 : 0) + notify.length }
})
