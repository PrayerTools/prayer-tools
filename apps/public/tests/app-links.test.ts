import { describe, expect, it } from 'bun:test'
import { appLinkComponents, opensApp } from '../server/utils/app-links'

const opens = (url: string) => {
  const link = new URL(url)
  return opensApp(appLinkComponents(link.hostname.startsWith('go.') ? 'go' : 'site'), link)
}

describe('links that open the app', () => {
  it('opens campaign and prayer pages, in any language', () => {
    for (const path of ['/', '/ramadan-2027', '/fr', '/fr/ramadan-2027', '/zh-hans/ramadan-2027', '/ramadan-2027?utm_source=x',
      '/pray', '/pray/3', '/fr/pray', '/ramadan-2027/pray', '/ramadan-2027/pray/3', '/fr/ramadan-2027/pray/3']) {
      expect([path, opens(`https://paris.prayer.tools${path}`)]).toEqual([path, true])
    }
    for (const path of ['/paris', '/paris/ramadan-2027', '/paris/fr/ramadan-2027', '/paris/pray', '/paris/ramadan-2027/pray/3']) {
      expect([path, opens(`https://go.prayer.tools${path}`)]).toEqual([path, true])
    }
  })

  it('leaves emailed links and the other pages in the browser', () => {
    for (const path of ['/notify/abc', '/verify/abc', '/m/abc', '/u/abc', '/l/abc', '/add/abc', '/restart/abc', '/checkin/abc/yes', '/account/claim/abc',
      '/manage', '/fr/manage', '/signup', '/ramadan-2027/signup', '/fr/ramadan-2027/signup', '/ramadan-2027/stats', '/contact', '/stories', '/about',
      '/ramadan-2027/notify', '/ics/abc.ics', '/pray#p=abc', '/ramadan-2027/pray/3#p=abc', '/ramadan-2027?preview=abc',
      '/my', '/my/login/abc', '/privacy', '/@paris/site', '/login']) {
      expect([path, opens(`https://paris.prayer.tools${path}`)]).toEqual([path, false])
    }
    for (const path of ['/paris/signup', '/paris/fr/manage', '/paris/ramadan-2027/stats', '/paris/m/abc', '/paris/pray#p=abc']) {
      expect([path, opens(`https://go.prayer.tools${path}`)]).toEqual([path, false])
    }
  })
})
