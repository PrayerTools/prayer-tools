// Emails someone who unsubscribed themselves a link to a page on the site
// whose one button restarts their reminders. The team cannot switch them back
// on; one link per subscription per RESTART_LINK_DAYS days.
import { primaryEmailOf } from '@prayertools/shared/crm'
import { logEmails } from '@prayertools/shared/email/log'
import { PT_STREAMS } from '@prayertools/shared/email/mail'
import { isSuppressed } from '@prayertools/shared/email/suppression'
import { loadSiteMailContext, restartEmail } from '@prayertools/shared/email/templates'
import { sitePath } from '@prayertools/shared/paths'
import { issueRestartToken, RESTART_LINK_DAYS, unsubscribedByPerson } from '@prayertools/shared/subscriptions'
import { enqueueMail } from '#core/server/utils/mail'

export default definePtHandler('pt.intercessors.write', async (event, tx, ctx) => {
  const id = getRouterParam(event, 'id')!
  const site = await ptSite(tx)
  const sub = await tx.selectFrom('pt_subscription').select(['id', 'contact_id', 'status', 'unsubscribed_by', 'delivery', 'verified_at', 'anonymized_at', 'language']).where('id', '=', id).executeTakeFirst()
  if (!sub) ptNotFound('Intercessor not found.')
  if (!unsubscribedByPerson(sub)) ptBadRequest('Restart links are for people who unsubscribed themselves.')
  if (site.status === 'archived') ptBadRequest('This site is archived, so reminders can\'t restart.')
  const email = sub.delivery === 'email' && sub.verified_at && !sub.anonymized_at && sub.contact_id ? await primaryEmailOf(ptTx(tx), sub.contact_id) : null
  if (!email) ptBadRequest('This person has no confirmed email address to send a restart link to.')
  // The site stream skips a blocked address, so say so before a link is used up.
  if (await isSuppressed(ptTx(tx), email.email, ctx.orgId)) {
    throw createError({ statusCode: 422, statusMessage: 'Mail to this address is blocked because it bounced or was marked as spam, so no restart link was sent.' })
  }
  const token = await issueRestartToken(ptTx(tx), id)
  if (!token) throw createError({ statusCode: 429, statusMessage: `A restart link was already sent to this person in the last ${RESTART_LINK_DAYS} days.` })
  const mail = await loadSiteMailContext(ptTx(tx), ctx.orgId)
  const lang = site.languages.includes(sub.language) ? sub.language : site.default_language
  const path = sitePath({ lang, defaultLang: site.default_language, page: 'restart', rest: [token] })
  const rendered = restartEmail(mail, lang, { restartUrl: `${mail.siteUrl}${path}` })
  await enqueueMail(tx, {
    stream: PT_STREAMS.site.id,
    orgId: ctx.orgId,
    to: email.email,
    fromName: mail.fromName,
    fromLocal: mail.fromLocal,
    replyTo: mail.replyTo ?? undefined,
    subject: rendered.subject,
    html: rendered.html,
    text: rendered.text
  })
  await logEmails(ptTx(tx), [{ subscriptionId: id, kind: 'restart_link', subject: rendered.subject }])
  return { ok: true }
})
