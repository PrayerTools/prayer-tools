import { describe, expect, test } from 'bun:test'
import { browserLanguagePath, browserLanguageScript, CHOSEN_LANGUAGE_KEY } from '../app/utils/browser-language'

const languages = ['en', 'fr', 'zh-hans', 'pt']
const at = (pathname: string, search = '', hash = '') => ({ pathname, search, hash })
const path = (loc: ReturnType<typeof at>, preferred: string[], chosen: string | null = null) => browserLanguagePath(loc, preferred, languages, 'en', chosen)

describe('browserLanguagePath', () => {
  test('opens an unprefixed page in the first browser language the site offers', () => {
    expect(path(at('/'), ['de-DE', 'fr-FR', 'en'])).toBe('/fr')
    expect(path(at('/ramadan/pray/3', '?x=1', '#top'), ['fr'])).toBe('/fr/ramadan/pray/3?x=1#top')
    expect(path(at('/'), ['zh-CN'])).toBe('/zh-hans')
    expect(path(at('/'), ['pt_BR'])).toBe('/pt')
  })

  test('stays when the browser prefers the default or nothing the site offers', () => {
    expect(path(at('/'), ['en-US', 'fr'])).toBeNull()
    expect(path(at('/'), ['de', 'ja'])).toBeNull()
    expect(path(at('/'), [])).toBeNull()
  })

  test('stays on a prefixed page and after the visitor chose a language', () => {
    expect(path(at('/fr/stats'), ['pt'])).toBeNull()
    expect(path(at('/'), ['fr'], 'en')).toBeNull()
  })
})

describe('browserLanguageScript', () => {
  function run(script: string, opts: { pathname: string, languages: string[], stored?: string }) {
    let replaced: string | null = null
    const location = { pathname: opts.pathname, search: '', hash: '', replace: (to: string) => { replaced = to } }
    const navigator = { languages: opts.languages, language: opts.languages[0] }
    const localStorage = { getItem: (k: string) => k === CHOSEN_LANGUAGE_KEY ? opts.stored ?? null : null }
    new Function('location', 'navigator', 'localStorage', script)(location, navigator, localStorage)
    return replaced
  }

  test('runs on its own in the page', () => {
    const script = browserLanguageScript(languages, 'en')
    expect(run(script, { pathname: '/signup', languages: ['fr-CA'] })).toBe('/fr/signup')
    expect(run(script, { pathname: '/signup', languages: ['fr-CA'], stored: 'en' })).toBeNull()
  })

  test('keeps site data from closing the script tag', () => {
    expect(browserLanguageScript(['en', '</script>'], 'en')).not.toContain('</script>')
  })
})
