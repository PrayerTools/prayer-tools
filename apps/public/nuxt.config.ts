// Public server: site domains, the `api.` and `go.` hosts, and My prayer on
// the platform host. Host routing happens in server middleware; every site
// page is served by one catch-all page that renders a server-built view.
export default defineNuxtConfig({
  compatibilityDate: '2026-01-01',

  modules: ['@nuxt/ui', '@nuxtjs/i18n'],

  devtools: { enabled: false },

  css: ['~/assets/css/main.css'],

  devServer: { port: 3380, host: 'localhost' },

  ui: {
    colorMode: true,
    fonts: false,
    theme: { colors: ['primary', 'neutral', 'success', 'warning', 'error', 'info'] }
  },

  colorMode: { preference: 'system', fallback: 'light', classSuffix: '' },

  i18n: {
    strategy: 'no_prefix',
    defaultLocale: 'en',
    detectBrowserLanguage: false,
    locales: [
      { code: 'en', language: 'en', file: 'en.json', dir: 'ltr' },
      { code: 'es', language: 'es', file: 'es.json', dir: 'ltr' },
      { code: 'fr', language: 'fr', file: 'fr.json', dir: 'ltr' },
      { code: 'pt', language: 'pt', file: 'pt.json', dir: 'ltr' },
      { code: 'ar', language: 'ar', file: 'ar.json', dir: 'rtl' },
      { code: 'de', language: 'de', file: 'de.json', dir: 'ltr' },
      { code: 'it', language: 'it', file: 'it.json', dir: 'ltr' },
      { code: 'nl', language: 'nl', file: 'nl.json', dir: 'ltr' },
      { code: 'ro', language: 'ro', file: 'ro.json', dir: 'ltr' },
      { code: 'ru', language: 'ru', file: 'ru.json', dir: 'ltr' },
      { code: 'uk', language: 'uk', file: 'uk.json', dir: 'ltr' },
      { code: 'tr', language: 'tr', file: 'tr.json', dir: 'ltr' },
      { code: 'ur', language: 'ur', file: 'ur.json', dir: 'rtl' },
      { code: 'hi', language: 'hi', file: 'hi.json', dir: 'ltr' },
      { code: 'ne', language: 'ne', file: 'ne.json', dir: 'ltr' },
      { code: 'ta', language: 'ta', file: 'ta.json', dir: 'ltr' },
      { code: 'te', language: 'te', file: 'te.json', dir: 'ltr' },
      { code: 'kn', language: 'kn', file: 'kn.json', dir: 'ltr' },
      { code: 'id', language: 'id', file: 'id.json', dir: 'ltr' },
      { code: 'wo', language: 'wo', file: 'wo.json', dir: 'ltr' },
      { code: 'zh-hans', language: 'zh-Hans', file: 'zh-hans.json', dir: 'ltr' },
      { code: 'zh-hant', language: 'zh-Hant', file: 'zh-hant.json', dir: 'ltr' },
      { code: 'ko', language: 'ko', file: 'ko.json', dir: 'ltr' },
      { code: 'vi', language: 'vi', file: 'vi.json', dir: 'ltr' },
      { code: 'th', language: 'th', file: 'th.json', dir: 'ltr' },
      { code: 'az', language: 'az', file: 'az.json', dir: 'ltr' }
    ]
  },

  app: {
    head: {
      meta: [{ name: 'viewport', content: 'width=device-width, initial-scale=1' }],
      link: [
        { rel: 'icon', href: '/favicon.ico', sizes: '48x48' },
        { rel: 'apple-touch-icon', href: '/apple-touch-icon.png' }
      ]
    }
  },

  vue: {
    compilerOptions: { isCustomElement: (tag: string) => tag === 'feedback-web-component' }
  },

  build: { transpile: ['@prayertools/shared'] },

  vite: {
    server: { allowedHosts: true }
  },

  nitro: {
    externals: { inline: ['@prayertools/shared'] }
  },

  typescript: { strict: true }
})
