// A site page reached without a language prefix opens in the visitor's
// browser language when the site offers it. Shared pages are cached at the
// edge as one copy per URL, so this runs in the browser, before the page paints.

// Where the visitor's choice of language from the switcher is kept.
export const CHOSEN_LANGUAGE_KEY = 'pt-lang'

// The same page under the first browser language the site offers, or null to
// stay. Self-contained: it runs as an inline script through `toString()`.
export function browserLanguagePath(
  loc: { pathname: string, search: string, hash: string },
  preferred: readonly string[],
  languages: string[],
  defaultLanguage: string,
  chosen: string | null
): string | null {
  if (chosen) return null
  const first = loc.pathname.split('/').filter(Boolean)[0]
  if (first && languages.includes(first)) return null
  for (const raw of preferred) {
    const wanted = raw.toLowerCase().replace(/_/g, '-')
    const base = wanted.split('-')[0]
    const match = languages.find(l => l === wanted) ?? languages.find(l => l === base || l.split('-')[0] === base)
    if (!match) continue
    if (match === defaultLanguage) return null
    return `/${match}${loc.pathname === '/' ? '' : loc.pathname}${loc.search}${loc.hash}`
  }
  return null
}

export function browserLanguageScript(languages: string[], defaultLanguage: string): string {
  const args = JSON.stringify([languages, defaultLanguage]).replace(/</g, '\\u003c').slice(1, -1)
  return `(function(){try{var c=null;try{c=localStorage.getItem(${JSON.stringify(CHOSEN_LANGUAGE_KEY)})}catch(e){}`
    + `var p=(${browserLanguagePath.toString()})(location,navigator.languages&&navigator.languages.length?navigator.languages:[navigator.language||''],${args},c);`
    + `if(p)location.replace(p)}catch(e){}})()`
}
