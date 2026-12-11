import { describe, expect, it } from 'vitest'
import { layout, type SiteMailContext } from '../src/email/templates'

const ctx: SiteMailContext = {
  orgId: 'o1', slug: 'beirut', siteName: 'Pray for Beirut', siteUrl: 'https://beirut.prayer.tools', color: '#2f6f5e', textOnColor: '#ffffff',
  logoUrl: 'https://img.test/logo.png', fromName: 'Pray for Beirut', fromLocal: 'beirut', replyTo: null, signature: {}, defaultLanguage: 'en',
  banner: 'logo_beside_name'
}

describe('site email header and footer', () => {
  it('shows the logo with the name beside it', () => {
    const html = layout(ctx, 'en', '<p>Hi</p>')
    expect(html).toContain('logo.png')
    expect(html).toMatch(/logo\.png[\s\S]*Pray for Beirut<\/div>/)
  })

  it('shows the header name in place of the site name, and only the logo when asked', () => {
    expect(layout({ ...ctx, bannerName: 'Beirut Prays' }, 'en', '')).toContain('Beirut Prays</div>')
    const logoOnly = layout({ ...ctx, banner: 'logo_only' }, 'en', '')
    expect(logoOnly).toContain('logo.png')
    expect(logoOnly).not.toContain('Pray for Beirut</div>')
  })

  it('shows the name alone without a logo', () => {
    const html = layout({ ...ctx, logoUrl: null }, 'en', '')
    expect(html).not.toContain('<img')
    expect(html).toContain('Pray for Beirut</div>')
  })

  it('adds the footer in the email language, else the default language', () => {
    const footer = { en: 'PO Box 1, Beirut', fr: 'BP 1, Beyrouth' }
    expect(layout({ ...ctx, footer }, 'fr', '')).toContain('BP 1, Beyrouth')
    expect(layout({ ...ctx, footer }, 'ar', '')).toContain('PO Box 1, Beirut')
    expect(layout(ctx, 'en', '')).not.toContain('PO Box')
  })
})
