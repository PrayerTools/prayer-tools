// Which https links open the mobile app: campaign pages and prayer pages on
// `<site>.<base>`, and the same behind a `go.` short link. Everything else (a
// site's other pages, emailed links, the admin app) stays in the browser. The
// app reads the links by the same rules (`apps/mobile/lib/services/site_links.dart`),
// and Android's are in its manifest.
import { SITE_PAGES } from '@prayertools/shared/paths'

export interface LinkComponent {
  '/'?: string
  '#'?: string
  '?'?: Record<string, string>
  'exclude'?: true
}

// Single-segment pages of the other hosts under the base (the platform host
// and the admin app), which the `*.<base>` entry in the app covers too.
const OTHER_PAGES = ['my', 'privacy', 'terms', 'login']

// A language segment: two letters, or Chinese with its script.
const LANGUAGES = ['??', 'zh-????']

// Apple matches in order, first match wins; `*` also matches slashes.
export function appLinkComponents(host: 'site' | 'go'): LinkComponent[] {
  // A go link has the site's slug in front.
  const site = host === 'go' ? '/*' : ''
  const exclude = (path: string): LinkComponent => ({ '/': path, 'exclude': true })
  return [
    // A reminder's link credits the prayer to the person it was mailed to, and
    // a preview link shows drafts; only the website does either.
    { '#': 'p=*', 'exclude': true },
    { '?': { preview: '?*' }, 'exclude': true },
    { '/': `${site}/pray` },
    { '/': `${site}/pray/*` },
    { '/': `${site}/*/pray` },
    { '/': `${site}/*/pray/*` },
    ...[...SITE_PAGES.filter(p => p !== 'pray'), ...OTHER_PAGES].flatMap(p => [
      ...(host === 'site' ? [exclude(`/${p}`), exclude(`/${p}/*`)] : []),
      exclude(`/*/${p}`),
      exclude(`/*/${p}/*`)
    ]),
    exclude('/@*'),
    exclude(`${site}/*/*/*`),
    ...LANGUAGES.map(l => ({ '/': `${site}/${l}/*` })),
    exclude(`${site}/*/*`),
    { '/': '/*' }
  ]
}

// Apple's matching of one path, for tests and for checking a link by hand.
export function opensApp(components: LinkComponent[], link: URL): boolean {
  const glob = (pattern: string, value: string) =>
    new RegExp(`^${pattern.replace(/[.+^${}()|[\]\\]/g, '\\$&').replace(/\*/g, '.*').replace(/\?/g, '.')}$`).test(value)
  for (const c of components) {
    if (c['/'] !== undefined && !glob(c['/'], link.pathname)) continue
    if (c['#'] !== undefined && !glob(c['#'], link.hash.slice(1))) continue
    if (c['?'] && !Object.entries(c['?']).every(([k, v]) => glob(v, link.searchParams.get(k) ?? ''))) continue
    return !c.exclude
  }
  return false
}
