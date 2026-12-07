import { readFileSync } from 'node:fs'
import { describe, expect, it } from 'vitest'
import { restartEmail, type SiteMailContext } from '../src/email/templates'
import { EMAIL_STRINGS } from '../src/i18n/email'
import { UI_LANGUAGES } from '../src/languages'
import { campaignSlugError } from '../src/paths'

const ctx: SiteMailContext = {
  orgId: 'org', slug: 'pray-france', siteName: 'Pray for France', siteUrl: 'https://pray-france.prayer.tools', color: '#2f6f5e', textOnColor: '#ffffff',
  logoUrl: null, fromName: 'Pray for France', fromLocal: 'pray-france', replyTo: null, signature: {}, defaultLanguage: 'en'
}
const url = 'https://pray-france.prayer.tools/restart/abc123'

describe('restartEmail', () => {
  it('says the team is restarting the reminders at the person\'s request and links to the restart page', () => {
    const mail = restartEmail(ctx, 'en', { restartUrl: url })
    expect(mail.subject).toBe('Start your prayer reminders from Pray for France again')
    expect(mail.text).toContain('The Pray for France team is restarting your prayer reminders at your request.')
    expect(mail.text).toContain(`Start my reminders again: ${url}`)
    expect(mail.text).toContain('The link works for 7 days.')
    expect(mail.html).toContain(`href="${url}"`)
  })

  it('is worded in every language of the public site', () => {
    for (const lang of UI_LANGUAGES) {
      const strings = EMAIL_STRINGS[lang]!
      for (const key of ['restart.subject', 'restart.heading', 'restart.body', 'restart.button', 'restart.ignore']) expect(strings[key], `${lang} ${key}`).toBeTruthy()
      expect(strings['restart.subject'], lang).toContain('{site}')
      expect(strings['restart.body'], lang).toContain('{site}')
      const mail = restartEmail(ctx, lang, { restartUrl: url })
      expect(mail.text, lang).not.toMatch(/\{\w+\}/)
      expect(mail.subject, lang).toContain('Pray for France')
    }
  })
})

describe('the restart page', () => {
  it('keeps its address from being taken by a campaign', () => {
    expect(campaignSlugError('restart')).toBe('reserved')
  })

  it('has its wording in every language of the public site', () => {
    for (const lang of UI_LANGUAGES) {
      const locale = JSON.parse(readFileSync(new URL(`../../../apps/public/i18n/locales/${lang}.json`, import.meta.url), 'utf8'))
      expect(locale.restart.title, lang).toBeTruthy()
      expect(locale.restart.body, lang).toContain('{site}')
      expect(locale.restart.confirm, lang).toBeTruthy()
      expect(locale.notice.restarted, lang).toBeTruthy()
    }
  })
})
