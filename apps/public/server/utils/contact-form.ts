// Contact form → a thread in the champion's inbox plus a staff notification,
// with an acknowledgement email when the site has it on.
// The caller has checked who is asking: the website's bot check, or the app's
// credential.
import type { H3Event } from 'h3'
import { withOrg } from '@prayertools/shared/db/scope'
import { normalizeEmail, upsertContact } from '@prayertools/shared/crm'
import { notifyInboxThread, openInboxThread } from '@prayertools/shared/inbox'
import { siteSettings } from '@prayertools/shared/site'
import { textIn } from '@prayertools/shared/translatable'
import type { SiteContactForm } from '@prayertools/shared/db/schema'
import { acknowledgementEmail } from '@prayertools/shared/email/templates'
import { useDb, ensureSystemUserOnce } from './db'
import { background, bad, str } from './request'
import { deliver, prepareSiteMail } from './mail'
import { parseAnswers } from '../lib/input'

export async function submitContact(event: H3Event, site: { orgId: string, slug: string, host: string }, body: Record<string, unknown>): Promise<{ ok: true }> {
  const { normalized, valid } = normalizeEmail(str(body.email, 254))
  if (!valid) bad('email')
  const message = str(body.message, 10_000)
  if (!message) bad('message')
  const name = str(body.name, 200) || null
  await ensureSystemUserOnce()
  const mail = await withOrg(useDb(), site.orgId, async (tx) => {
    const row = await tx.selectFrom('pt_site').select(['settings', 'languages', 'default_language', 'contact_form']).executeTakeFirstOrThrow()
    const lang = row.languages.includes(str(body.language, 10)) ? str(body.language, 10) : row.default_language
    const form = row.contact_form as SiteContactForm
    const fields = form.fields ?? []
    const { answers, missing } = parseAnswers(fields, body.answers)
    if (missing.length) bad('required_field')
    // Answers follow the message as "Question: answer" lines in the site's default language.
    const def = row.default_language
    const answerLines = fields.filter(f => `pt_${f.key}` in answers).map((f) => {
      const v = answers[`pt_${f.key}`]
      const shown = f.kind === 'select' ? textIn(f.options.find(o => o.key === v)?.label, def) : f.kind === 'checkbox' ? 'Yes' : String(v)
      return `${textIn(f.label, def)}: ${shown}`
    })
    const contact = await upsertContact(tx, { email: normalized, name, source: 'contact form' })
    const firstLine = message.split('\n')[0]!.slice(0, 80)
    const thread = await openInboxThread(tx, { channelId: contact.channelId, fromEmail: normalized, fromName: name, subject: firstLine, body: answerLines.length ? `${message}\n\n${answerLines.join('\n')}` : message, source: 'contact_form', tags: ['contact'] })
    await notifyInboxThread(tx, site.orgId, { conversationId: thread.conversationId, fromEmail: normalized, fromName: name, subject: firstLine, body: message, userIds: form.notify_user_ids })
    if (!siteSettings(row.settings).auto_ack_contact) return null
    return await prepareSiteMail(tx, site.orgId, normalized, 'contact_ack', m => acknowledgementEmail(m, lang, 'contact'))
  })
  background(event, deliver(mail))
  return { ok: true }
}
