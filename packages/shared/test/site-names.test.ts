import { describe, expect, it } from 'vitest'
import { RESERVED_SLUGS, slugError } from '../src/config'
import { cleanSenderName, isPlatformName, senderLocalError, siteNameError, siteSlugError } from '../src/site-names'

describe('reserved addresses', () => {
  it('keeps administrative and legal names from being sites', () => {
    for (const slug of ['administrator', 'root', 'info', 'billing', 'privacy', 'legal']) {
      expect(slugError(slug)).toBe('reserved')
    }
    expect(RESERVED_SLUGS.has('s3')).toBe(true)
  })
})

describe('isPlatformName', () => {
  it('matches the platform\'s name whatever its case, spacing, accents or punctuation', () => {
    for (const name of ['Prayer.Tools', 'prayer tools', 'PrayerTools', ' PRAYER-TOOLS ', 'Prayer . Tools!', 'Prayér.Tools', 'Ｐｒａｙｅｒ．Ｔｏｏｌｓ', 'Prayer​.Tools']) {
      expect(isPlatformName(name), name).toBe(true)
    }
  })

  it('leaves other names alone', () => {
    for (const name of ['Prayer Tools Team', 'Pray for France', 'Prayer.Tools France', 'Prayer']) {
      expect(isPlatformName(name), name).toBe(false)
    }
  })
})

describe('siteSlugError', () => {
  it('refuses malformed, reserved and abusive addresses', () => {
    expect(siteSlugError('ab')).toBe('invalid')
    expect(siteSlugError('Pray France')).toBe('invalid')
    expect(siteSlugError('noreply')).toBe('reserved')
    expect(siteSlugError('billing')).toBe('reserved')
    expect(siteSlugError('casino-night')).toBe('blocked')
    expect(siteSlugError('pray-france')).toBeNull()
  })
})

describe('siteNameError', () => {
  it('refuses a name that is too short or too long', () => {
    expect(siteNameError('A')).toBe('length')
    expect(siteNameError('x'.repeat(81))).toBe('length')
  })

  it('refuses control characters', () => {
    expect(siteNameError('Pray\r\nBcc: someone@example.com')).toBe('control')
    expect(siteNameError('Pray\u0000France')).toBe('control')
  })

  it('refuses abusive names and the platform\'s own name', () => {
    expect(siteNameError('Casino night')).toBe('blocked')
    expect(siteNameError('Prayer.Tools')).toBe('platform')
    expect(siteNameError('prayer tools')).toBe('platform')
    expect(siteNameError('PrayerTools')).toBe('platform')
  })

  it('accepts an ordinary name', () => {
    expect(siteNameError('Pray for France')).toBeNull()
    expect(siteNameError('Oración por España')).toBeNull()
  })
})

describe('cleanSenderName', () => {
  it('removes line breaks, quotes, backslashes and angle brackets', () => {
    expect(cleanSenderName('Pray "France"\r\nBcc: <someone@example.com>\\')).toBe('Pray FranceBcc: someone@example.com')
    expect(cleanSenderName('  Pray for France  ')).toBe('Pray for France')
  })

  it('leaves nothing of a name made only of those characters', () => {
    expect(cleanSenderName('"<>"\n')).toBe('')
  })
})

describe('senderLocalError', () => {
  it('refuses the platform\'s senders and role mailboxes', () => {
    for (const local of ['my', 'noreply', 'no-reply', 'support', 'postmaster', 'info', 'billing', 's3']) {
      expect(senderLocalError(local), local).toBe('reserved')
    }
  })

  it('refuses a malformed local part', () => {
    expect(senderLocalError('pray france')).toBe('invalid')
    expect(senderLocalError('.pray')).toBe('invalid')
    expect(senderLocalError('pray@france')).toBe('invalid')
  })

  it('accepts a site\'s own local part', () => {
    expect(senderLocalError('pray-france')).toBeNull()
    expect(senderLocalError('hello.team_1')).toBeNull()
  })
})
