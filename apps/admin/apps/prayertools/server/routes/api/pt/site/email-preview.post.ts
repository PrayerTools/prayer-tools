// A sample welcome email in the site's email settings, with the given unsaved
// ones in place of the saved ones. Body: { email_identity, language }.
import { loadSiteMailContext, prayerTimeLines, welcomeEmail } from '@prayertools/shared/email/templates'
import { onlyDay, pickCurrentCampaign } from '@prayertools/shared/setup'
import { loadCampaigns } from '@prayertools/shared/campaigns'

export default definePtHandler('pt.site.manage', async (event, tx, ctx) => {
  const b = await ptBody<{ email_identity?: unknown, language?: string }>(event)
  const site = await ptSite(tx)
  const lang = site.languages.includes(String(b.language)) ? String(b.language) : site.default_language
  const mail = await loadSiteMailContext(ptTx(tx), ctx.orgId, { identity: ptIdentity(b.email_identity) })
  const campaign = pickCurrentCampaign(await loadCampaigns(ptTx(tx)))?.campaign
  const dead = `${mail.siteUrl}/#preview`
  const times = prayerTimeLines([{ kind: 'recurring', frequency: 'daily', days_of_week: [], time: '07:00', timezone: campaign?.timezone ?? site.timezone, duration_min: site.settings_merged.default_duration_min, dates: [] }], lang, campaign ? onlyDay(campaign) : null)
  const { html } = welcomeEmail(mail, lang, { campaignName: campaign?.name ?? ctx.orgName, name: null, startsOn: null, times, prayUrl: dead, calendarUrl: dead, shareUrl: dead, manageUrl: dead, unsubscribeUrl: dead, emailText: campaign?.email_text ?? null })
  return { html }
})
