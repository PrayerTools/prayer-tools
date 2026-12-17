// The languages a site can run in. The list lives in code; a site stores only
// its chosen subset and default.
import { MORE_LANGUAGES } from './languages-more'

export interface Language {
  code: string
  name: string
  native: string
  dir: 'ltr' | 'rtl'
  // circle-flags icon shown beside the language in pickers; without one, a generic languages icon.
  flag?: string
  // bolls.life translation used for Scripture lookups in this language.
  bible?: string
  // The Bible quoted in this language (series emails' verses), by the name its publisher uses.
  // `bible` is this Bible where bolls.life has it, else the nearest one there.
  bibleName?: string
}

// Chosen by hand, with their flags and Bible translations. MORE_LANGUAGES adds
// every other ISO 639-1 language, for content only.
const MAIN_LANGUAGES: readonly Language[] = [
  { code: 'en', name: 'English', native: 'English', flag: 'lang-en', dir: 'ltr', bible: 'BSB', bibleName: 'Berean Standard Bible' },
  { code: 'es', name: 'Spanish', native: 'Español', flag: 'lang-es', dir: 'ltr', bible: 'RV1960', bibleName: 'Reina-Valera 1960' },
  { code: 'fr', name: 'French', native: 'Français', flag: 'lang-fr', dir: 'ltr', bible: 'FRLSG', bibleName: 'Louis Segond 1910' },
  { code: 'pt', name: 'Portuguese', native: 'Português', flag: 'lang-pt', dir: 'ltr', bible: 'NAA', bibleName: 'Nova Almeida Atualizada 2017' },
  { code: 'de', name: 'German', native: 'Deutsch', flag: 'lang-de', dir: 'ltr', bible: 'S00', bibleName: 'Schlachter 2000' },
  { code: 'it', name: 'Italian', native: 'Italiano', flag: 'lang-it', dir: 'ltr', bible: 'NR06', bibleName: 'Nuova Riveduta 2006' },
  { code: 'nl', name: 'Dutch', native: 'Nederlands', flag: 'lang-nl', dir: 'ltr', bible: 'HSV17', bibleName: 'Herziene Statenvertaling 2017' },
  { code: 'ro', name: 'Romanian', native: 'Română', flag: 'lang-ro', dir: 'ltr', bible: 'NTR', bibleName: 'Noua Traducere Românească 2016' },
  { code: 'sl', name: 'Slovenian', native: 'Slovenščina', flag: 'lang-sl', dir: 'ltr', bibleName: 'Slovenski standardni prevod' },
  { code: 'ru', name: 'Russian', native: 'Русский', flag: 'lang-ru', dir: 'ltr', bible: 'SYNOD', bibleName: 'Синодальный перевод' },
  { code: 'uk', name: 'Ukrainian', native: 'Українська', flag: 'lang-uk', dir: 'ltr', bible: 'UBIO', bibleName: 'Біблія, переклад Івана Огієнка (1962)' },
  { code: 'tr', name: 'Turkish', native: 'Türkçe', flag: 'lang-tr', dir: 'ltr', bibleName: 'Kutsal Kitap Yeni Çeviri' },
  { code: 'ar', name: 'Arabic', native: 'العربية', flag: 'lang-ar', dir: 'rtl', bible: 'SVD', bibleName: 'Smith & Van Dyke' },
  { code: 'fa', name: 'Persian', native: 'فارسی', flag: 'lang-fa', dir: 'rtl', bible: 'POV', bibleName: 'Persian Old Version' },
  { code: 'ur', name: 'Urdu', native: 'اردو', flag: 'lang-ur', dir: 'rtl', bibleName: 'Revised Urdu Bible' },
  { code: 'hi', name: 'Hindi', native: 'हिन्दी', flag: 'lang-hi', dir: 'ltr', bible: 'HIOV', bibleName: 'Hindi O.V. (BSI)' },
  { code: 'bn', name: 'Bengali', native: 'বাংলা', flag: 'lang-bn', dir: 'ltr', bibleName: 'Bengali O.V. (BSI)' },
  { code: 'ne', name: 'Nepali', native: 'नेपाली', flag: 'lang-ne', dir: 'ltr', bible: 'NNRV', bibleName: 'Nepali New Revised Version 2012' },
  { code: 'ta', name: 'Tamil', native: 'தமிழ்', flag: 'lang-ta', dir: 'ltr', bible: 'TAMOVR', bibleName: 'பரிசுத்த வேதாகமம் O.V. (BSI)' },
  { code: 'te', name: 'Telugu', native: 'తెలుగు', flag: 'lang-te', dir: 'ltr', bibleName: 'పరిశుద్ధ గ్రంథము O.V. (BSI)' },
  { code: 'kn', name: 'Kannada', native: 'ಕನ್ನಡ', flag: 'lang-kn', dir: 'ltr', bible: 'KNCL', bibleName: 'ಕನ್ನಡ ಸತ್ಯವೇದವು C.L. (BSI)' },
  { code: 'id', name: 'Indonesian', native: 'Bahasa Indonesia', flag: 'lang-id', dir: 'ltr', bible: 'TB', bibleName: 'Terjemahan Baru' },
  { code: 'tl', name: 'Tagalog', native: 'Tagalog', flag: 'lang-tl', dir: 'ltr', bibleName: 'Magandang Balita Biblia' },
  { code: 'sw', name: 'Swahili', native: 'Kiswahili', flag: 'lang-sw', dir: 'ltr', bible: 'SUV', bibleName: 'Swahili Union Version' },
  { code: 'am', name: 'Amharic', native: 'አማርኛ', flag: 'lang-am', dir: 'ltr', bibleName: 'Amharic Bible 1962' },
  { code: 'wo', name: 'Wolof', native: 'Wolof', flag: 'sn', dir: 'ltr', bibleName: 'Kàddug Yàlla' },
  { code: 'zh-hans', name: 'Chinese (Simplified)', native: '简体中文', flag: 'cn', dir: 'ltr', bible: 'CUNPS', bibleName: '新标点和合本' },
  { code: 'zh-hant', name: 'Chinese (Traditional)', native: '繁體中文', flag: 'tw', dir: 'ltr', bible: 'CUNP', bibleName: '新標點和合本' },
  { code: 'ko', name: 'Korean', native: '한국어', flag: 'lang-ko', dir: 'ltr', bible: 'KRV', bibleName: '새번역' },
  { code: 'ja', name: 'Japanese', native: '日本語', flag: 'lang-ja', dir: 'ltr', bible: 'NJB', bibleName: '新改訳聖書 第三版' },
  { code: 'vi', name: 'Vietnamese', native: 'Tiếng Việt', flag: 'lang-vi', dir: 'ltr', bible: 'VI1934', bibleName: 'Kinh Thánh (1934)' }
]

export const LANGUAGES: readonly Language[] = [...MAIN_LANGUAGES, ...MORE_LANGUAGES]

// Languages the public site's interface and emails are translated into. A site
// can run in any of LANGUAGES; the others fall back to English for interface text.
export const UI_LANGUAGES: readonly string[] = [
  'en', 'es', 'fr', 'pt', 'de', 'it', 'nl', 'ro', 'ru', 'uk',
  'tr', 'ar', 'ur', 'hi', 'ne', 'ta', 'te', 'kn', 'id', 'wo',
  'zh-hans', 'zh-hant', 'ko', 'vi', 'az', 'th'
]

// Only these can be a site's default language, so nobody lands on a site whose
// buttons, forms and emails are in a language other than its content's.
export function isUiLanguage(code: string): boolean {
  return UI_LANGUAGES.includes(code)
}

const BY_CODE = new Map(LANGUAGES.map(l => [l.code, l]))

export function getLanguage(code: string | null | undefined): Language | undefined {
  return code ? BY_CODE.get(code) : undefined
}

// Iconify name of the language's flag, for item icons in Nuxt UI menus.
export function languageFlag(code: string | null | undefined): string {
  const flag = code ? BY_CODE.get(code)?.flag : undefined
  return flag ? `i-circle-flags-${flag}` : 'i-lucide-languages'
}

export function isLanguage(code: unknown): code is string {
  return typeof code === 'string' && BY_CODE.has(code)
}

export function languageDir(code: string): 'ltr' | 'rtl' {
  return BY_CODE.get(code)?.dir ?? 'ltr'
}

// Picks the language to serve: the wanted one when the site offers it,
// otherwise the site's default.
export function pickLanguage(wanted: string | null | undefined, siteLanguages: readonly string[], siteDefault: string): string {
  if (wanted && siteLanguages.includes(wanted)) return wanted
  if (wanted) {
    const base = wanted.toLowerCase().split(/[-_]/)[0]
    const match = siteLanguages.find(l => l === base || l.split('-')[0] === base)
    if (match) return match
  }
  return siteDefault
}

// Best match from an Accept-Language header among the site's languages.
export function negotiateLanguage(acceptLanguage: string | null | undefined, siteLanguages: readonly string[], siteDefault: string): string {
  if (!acceptLanguage) return siteDefault
  const wanted = acceptLanguage
    .split(',')
    .map((part) => {
      const [tag, q] = part.trim().split(';q=')
      return { tag: (tag ?? '').toLowerCase(), q: q ? Number(q) : 1 }
    })
    .filter(x => x.tag && !Number.isNaN(x.q))
    .sort((a, b) => b.q - a.q)
  for (const { tag } of wanted) {
    if (tag === 'zh-tw' || tag === 'zh-hk' || tag.startsWith('zh-hant')) {
      if (siteLanguages.includes('zh-hant')) return 'zh-hant'
    }
    if (tag.startsWith('zh')) {
      if (siteLanguages.includes('zh-hans')) return 'zh-hans'
    }
    const picked = pickLanguage(tag, siteLanguages, '')
    if (picked) return picked
  }
  return siteDefault
}
