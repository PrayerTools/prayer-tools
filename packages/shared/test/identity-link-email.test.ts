import { describe, expect, it } from 'vitest'
import { identityLinkEmail } from '../src/email/templates'
import { EMAIL_STRINGS } from '../src/i18n/email'
import { UI_LANGUAGES } from '../src/languages'

const url = 'https://prayer.tools/my/confirm/abc123'

describe('identityLinkEmail', () => {
  it('names the provider, the link and how long it lasts', () => {
    const mail = identityLinkEmail('en', url, 'Google', 30)
    expect(mail.subject).toBe('Confirm your sign-in with Google')
    expect(mail.text).toContain('with Google')
    expect(mail.text).toContain('expires in 30 minutes')
    expect(mail.text).toContain(url)
    expect(mail.html).toContain(`href="${url}"`)
    expect(mail.html).not.toContain('{provider}')
  })

  it('is worded in every language of the public site, with the provider and the expiry', () => {
    for (const lang of UI_LANGUAGES) {
      const strings = EMAIL_STRINGS[lang]!
      expect(strings['identity_link.subject'], lang).toContain('{provider}')
      expect(strings['identity_link.body'], lang).toContain('{provider}')
      expect(strings['identity_link.body'], lang).toContain('{minutes}')
      expect(strings['identity_link.heading'], lang).toBeTruthy()
      expect(strings['identity_link.button'], lang).toBeTruthy()
      const mail = identityLinkEmail(lang, url, 'Apple', 30)
      expect(mail.text, lang).not.toMatch(/\{\w+\}/)
      expect(mail.subject, lang).toContain('Apple')
    }
  })
})
