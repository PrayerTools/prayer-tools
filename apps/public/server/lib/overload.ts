// Requests in progress in this process, so past a limit new ones are turned
// away at once instead of waiting in an unbounded queue.
export const DEFAULT_MAX_IN_FLIGHT = 300

export interface InFlight {
  // A slot's release, safe to call more than once; null when full.
  acquire(): (() => void) | null
  readonly current: number
}

export function createInFlight(max: number): InFlight {
  let current = 0
  return {
    acquire() {
      if (current >= max) return null
      current++
      let released = false
      return () => {
        if (released) return
        released = true
        current--
      }
    },
    get current() {
      return current
    }
  }
}

// Seconds before the busy page reloads itself.
export const BUSY_RETRY_SECONDS = 10

const BUSY_TEXT: Record<string, { title: string, heading: string, body: string }> = {
  en: { title: 'Busy', heading: 'Many people are praying right now', body: 'This page will try again in a few seconds.' },
  es: { title: 'Ocupado', heading: 'Muchas personas están orando en este momento', body: 'Esta página volverá a intentarlo en unos segundos.' },
  fr: { title: 'Occupé', heading: 'Beaucoup de personnes prient en ce moment', body: 'Cette page réessaiera dans quelques secondes.' },
  pt: { title: 'Ocupado', heading: 'Muitas pessoas estão orando agora', body: 'Esta página tentará novamente em alguns segundos.' },
  ar: { title: 'مشغول', heading: 'كثيرون يصلّون الآن', body: 'ستحاول هذه الصفحة مرة أخرى بعد بضع ثوانٍ.' }
}

// The first language in an Accept-Language header that the busy page has.
export function busyLanguage(acceptLanguage: string | undefined): string {
  for (const part of (acceptLanguage ?? '').split(',')) {
    const code = part.split(';')[0]!.trim().slice(0, 2).toLowerCase()
    if (code in BUSY_TEXT) return code
  }
  return 'en'
}

// A self-contained page for visitors while the server is busy: no rendering
// or database, and it reloads itself.
export function busyPage(lang: string): string {
  const t = BUSY_TEXT[lang] ?? BUSY_TEXT.en!
  const dir = lang === 'ar' ? 'rtl' : 'ltr'
  return `<!doctype html><html lang="${lang}" dir="${dir}"><head><meta charset="utf-8">`
    + `<meta name="viewport" content="width=device-width,initial-scale=1">`
    + `<meta http-equiv="refresh" content="${BUSY_RETRY_SECONDS}"><title>${t.title}</title></head>`
    + `<body style="font-family:system-ui,sans-serif;max-width:32rem;margin:4rem auto;padding:0 1rem;color:#1c1917;line-height:1.5">`
    + `<h1 style="font-size:1.5rem;font-weight:600">${t.heading}</h1><p>${t.body}</p></body></html>`
}
