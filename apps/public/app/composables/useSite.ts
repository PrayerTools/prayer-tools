import type { InjectionKey, Ref } from 'vue'
import { sitePath } from '@prayertools/shared/paths'
import type { SiteView } from '~~/shared/view'

export const SITE_KEY: InjectionKey<Ref<SiteView>> = Symbol('site')

// Site context for components: links in the site's URL shape, per-site
// string overrides over the i18n defaults, and Intl formatting in the
// page language.
export function useSite() {
  const site = inject(SITE_KEY)!
  const { t, te } = useI18n()

  function link(page = '', rest: (string | number)[] = [], opts: { lang?: string, current?: boolean } = {}): string {
    return sitePath({
      lang: opts.lang ?? site.value.lang,
      defaultLang: site.value.defaultLanguage,
      campaignSlug: opts.current ? null : site.value.campaignSegment,
      page,
      rest
    })
  }

  function campaignLink(slug: string, page = ''): string {
    return sitePath({ lang: site.value.lang, defaultLang: site.value.defaultLanguage, campaignSlug: slug, page })
  }

  function st(key: string): string {
    return site.value.strings[key] || t(key)
  }

  function num(n: number): string {
    return new Intl.NumberFormat(site.value.lang).format(n)
  }

  function minutes(n: number): string {
    try {
      return new Intl.NumberFormat(site.value.lang, { style: 'unit', unit: 'minute', unitDisplay: 'long' }).format(n)
    } catch {
      return `${n} min`
    }
  }

  // A per-day amount of prayer: minutes while under an hour, otherwise hours to one decimal.
  function hours(n: number): string {
    if (n > 0 && n < 60) return minutes(n)
    try {
      return new Intl.NumberFormat(site.value.lang, { style: 'unit', unit: 'hour', unitDisplay: 'long', maximumFractionDigits: 1 }).format(n / 60)
    } catch {
      return `${Math.round(n / 6) / 10} h`
    }
  }

  function date(iso: string | null): string {
    if (!iso) return ''
    return new Intl.DateTimeFormat(site.value.lang, { dateStyle: 'long', timeZone: 'UTC' }).format(new Date(`${iso}T00:00:00Z`))
  }

  // With the weekday: "Friday, January 1, 2027".
  function fullDate(iso: string): string {
    return new Intl.DateTimeFormat(site.value.lang, { dateStyle: 'full', timeZone: 'UTC' }).format(new Date(`${iso}T00:00:00Z`))
  }

  // "February 8 – March 9, 2027": the start drops the year it shares with the end.
  function dateRange(start: string, end: string): string {
    const from = start.slice(0, 4) === end.slice(0, 4)
      ? new Intl.DateTimeFormat(site.value.lang, { month: 'long', day: 'numeric', timeZone: 'UTC' }).format(new Date(`${start}T00:00:00Z`))
      : date(start)
    return t('landing.side.dates', { start: from, end: date(end) })
  }

  // A template can word the about heading and the link to the About page its
  // own way (`landing.about.title_<template>`, `landing.more_about_<template>`),
  // e.g. "About Ramadan"; the site's own heading wins.
  function aboutTitle(template: string | null): string {
    const own = template ? `landing.about.title_${template}` : null
    return site.value.strings['landing.about.title'] || (own && te(own) ? t(own) : t('landing.about.title'))
  }

  function moreAboutLabel(template: string | null): string {
    const own = template ? `landing.more_about_${template}` : null
    return own && te(own) ? t(own) : t('landing.more_about')
  }

  function shareUrl(referral?: string | null): string {
    const base = `${site.value.url}${link('', [], { current: !site.value.campaign?.side })}`.replace(/\/$/, '') || site.value.url
    return referral ? `${base}${base.includes('?') ? '&' : '?'}r=${encodeURIComponent(referral)}` : base
  }

  function shareText(): string {
    return site.value.shareMessage || st('share.default_message')
  }

  return { site, link, campaignLink, st, num, minutes, hours, date, fullDate, dateRange, aboutTitle, moreAboutLabel, shareUrl, shareText }
}
