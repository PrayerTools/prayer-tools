// "Send me a test email": any email the site sends, in any site language, to
// the signed-in team member. Test emails never contain live personal links.
import { db } from '#core/server/utils/database'
import { enqueueMail } from '#core/server/utils/mail'
import { PT_STREAMS } from '@prayertools/shared/email/mail'
import { acknowledgementEmail, checkinEmail, loadSiteMailContext, manageLinkEmail, prayerTimeLines, reminderEmail, thankYouEmail, verificationEmail, welcomeEmail } from '@prayertools/shared/email/templates'
import { textIn } from '@prayertools/shared/translatable'
import { durationRule, onlyDay, pickCurrentCampaign } from '@prayertools/shared/setup'
import { reminderLeadMs } from '@prayertools/shared/schedule'
import { campaignById, loadCampaigns } from '@prayertools/shared/campaigns'
import { nextStep, nextStepCampaign } from '@prayertools/shared/next-step'
import type { TranslatableText } from '@prayertools/shared/db/schema'

export default definePtHandler('pt.email.send', async (event, tx, ctx) => {
  const b = await ptBody<{ kind?: string, language?: string, campaignId?: string }>(event)
  const site = await ptSite(tx)
  const lang = site.languages.includes(String(b.language)) ? String(b.language) : site.default_language
  const user = await db.selectFrom('users').select(['email']).where('id', '=', ctx.userId).executeTakeFirstOrThrow()
  if (!user.email) ptBadRequest('Your account has no email address.')
  const to = user.email
  const mail = await loadSiteMailContext(ptTx(tx), ctx.orgId)
  const dead = `${mail.siteUrl}/#test-email`
  const campaignRow = b.campaignId
    ? await campaignById(ptTx(tx), b.campaignId, { drafts: true })
    : pickCurrentCampaign(await loadCampaigns(ptTx(tx)))?.campaign
  const campaignName = campaignRow?.name ?? ctx.orgName
  const opts = { test: true }
  let rendered
  switch (b.kind) {
    case 'verification': rendered = verificationEmail(mail, lang, dead, opts); break
    case 'welcome': {
      const minutes = campaignRow && durationRule(campaignRow.goal, campaignRow.track_time) === 'hidden' ? null : site.settings_merged.default_duration_min
      const times = prayerTimeLines([{ kind: 'recurring', frequency: 'daily', days_of_week: [], time: '07:00', timezone: campaignRow?.timezone ?? 'UTC', duration_min: minutes, dates: [] }], lang, campaignRow ? onlyDay(campaignRow) : null)
      rendered = welcomeEmail(mail, lang, { campaignName, name: null, startsOn: null, times, prayUrl: dead, calendarUrl: dead, shareUrl: dead, manageUrl: dead, unsubscribeUrl: dead, emailText: campaignRow?.email_text ?? null }, opts)
      break
    }
    case 'reminder': rendered = reminderEmail(mail, lang, { campaignName, cadence: campaignRow?.cadence ?? 'daily', day: 3, minutes: site.settings_merged.default_duration_min, prayerAt: campaignRow && reminderLeadMs(campaignRow.goal) ? { at: new Date(Date.now() + reminderLeadMs(campaignRow.goal)), timezone: campaignRow.timezone } : null, prayUrl: dead, manageUrl: dead, unsubscribeUrl: dead, emailText: campaignRow?.email_text ?? null }, opts); break
    case 'checkin': rendered = checkinEmail(mail, lang, { yes: dead, sometimes: dead, no: dead, manageUrl: dead, unsubscribeUrl: dead }, opts); break
    case 'thanks': {
      const main = campaignRow ? nextStepCampaign(campaignRow, await loadCampaigns(ptTx(tx))) : null
      rendered = thankYouEmail(mail, lang, {
        campaignName,
        personal: campaignRow?.start_mode === 'join',
        prayers: 12,
        minutes: 180,
        message: textIn(campaignRow?.end_message as TranslatableText | null, lang, site.default_language) || null,
        next: campaignRow ? nextStep(campaignRow, main, { lang, defaultLang: site.default_language, praying: false }) : null,
        pageUrl: dead,
        manageUrl: dead,
        unsubscribeUrl: dead
      }, opts)
      break
    }
    case 'manage': rendered = manageLinkEmail(mail, lang, dead); break
    case 'contact': rendered = acknowledgementEmail(mail, lang, 'contact'); break
    case 'story': rendered = acknowledgementEmail(mail, lang, 'story'); break
    default: ptBadRequest('Unknown email.')
  }
  await enqueueMail(tx, {
    stream: PT_STREAMS.site.id,
    orgId: ctx.orgId,
    to,
    fromName: mail.fromName,
    fromLocal: mail.fromLocal,
    replyTo: mail.replyTo ?? undefined,
    subject: `[Test] ${rendered.subject}`,
    html: rendered.html,
    text: rendered.text
  })
  return { sentTo: user.email }
})
