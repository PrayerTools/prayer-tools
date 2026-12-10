// The admin landing-page editor shows the site in a frame. Its `pt_edit`
// token lets the admin origin frame the site (draft or published) and render
// the editor's unsaved landing page, hero image, color and logo, and the setup
// wizard's unsaved campaign name, setup answers and site languages.
import type { H3Event } from 'h3'
import type { Cadence, CampaignBranding, CampaignLanding, EndMode, Goal, LandingCustomSection, SiteBranding, StartMode, TiptapDoc, TranslatableText } from '@prayertools/shared/db/schema'
import { isIsoDate } from '@prayertools/shared/dates'
import { isLanguage } from '@prayertools/shared/languages'
import { editorTokenOrg } from '@prayertools/shared/links'
import { parseText } from '@prayertools/shared/translatable'
import { parseHex } from '@prayertools/shared/colors'
import { videoEmbed } from '@prayertools/shared/video'
import { EDITABLE_SITE_STRINGS } from '@prayertools/shared/site-strings'
import { parseAboutHidden, parseStoryIds } from '@prayertools/shared/landing'
import ar from '../../i18n/locales/ar.json'
import en from '../../i18n/locales/en.json'
import es from '../../i18n/locales/es.json'
import fr from '../../i18n/locales/fr.json'
import pt from '../../i18n/locales/pt.json'
import de from '../../i18n/locales/de.json'
import it from '../../i18n/locales/it.json'
import nl from '../../i18n/locales/nl.json'
import ro from '../../i18n/locales/ro.json'
import ru from '../../i18n/locales/ru.json'
import uk from '../../i18n/locales/uk.json'
import tr from '../../i18n/locales/tr.json'
import ur from '../../i18n/locales/ur.json'
import hi from '../../i18n/locales/hi.json'
import ne from '../../i18n/locales/ne.json'
import ta from '../../i18n/locales/ta.json'
import te from '../../i18n/locales/te.json'
import kn from '../../i18n/locales/kn.json'
import id from '../../i18n/locales/id.json'
import wo from '../../i18n/locales/wo.json'
import zhHans from '../../i18n/locales/zh-hans.json'
import zhHant from '../../i18n/locales/zh-hant.json'
import ko from '../../i18n/locales/ko.json'
import vi from '../../i18n/locales/vi.json'
import th from '../../i18n/locales/th.json'
import az from '../../i18n/locales/az.json'

const LOCALES: Record<string, unknown> = {
  ar, en, es, fr, pt,
  de, it, nl, ro, ru, uk, tr, ur, hi, ne, ta, te, kn, id, wo, 'zh-hans': zhHans, 'zh-hant': zhHant, ko, vi, th, az
}

export interface LandingDraft {
  landing: CampaignLanding
  description: TranslatableText | null
  // The campaign's hero image; absent when the editor sends none.
  branding?: CampaignBranding
  // The site's color and logo.
  brand?: SiteBranding
  // The editor's wording for the page language; an empty value means the standard wording.
  strings: Record<string, string>
  // The campaign's name and setup answers; absent when the editor sends none.
  campaign?: CampaignDraft
  // The site's languages and default language.
  languages?: { languages: string[], default_language: string }
}

export interface CampaignDraft {
  name?: string
  start_mode?: StartMode
  start_date?: string | null
  end_mode?: EndMode
  end_date?: string | null
  length_days?: number | null
  goal?: Goal
  goal_target?: number | null
  cadence?: Cadence
  track_time?: boolean
}

export function editorAccess(event: H3Event, orgId: string): boolean {
  const token = getQuery(event).pt_edit
  return typeof token === 'string' && editorTokenOrg(token) === orgId
}

// The standard wording of each editable string in a UI language, shown as the
// editor's placeholder text. A template's own about heading
// (`landing.about.title_<template>`) stands in for the general one.
export function editorDefaults(uiLang: string, templateKey: string | null): Record<string, string> {
  const messages = LOCALES[uiLang] ?? LOCALES.en
  const lookup = (key: string) => key.split('.').reduce<unknown>((o, k) => (o as Record<string, unknown> | undefined)?.[k], messages)
  const out: Record<string, string> = {}
  for (const key of EDITABLE_SITE_STRINGS) {
    const value = (key === 'landing.about.title' && templateKey && lookup(`${key}_${templateKey}`)) || lookup(key)
    if (typeof value === 'string') out[key] = value
  }
  return out
}

// The site's saved wording with the editor's unsaved wording on top.
export function withDraftStrings(saved: Record<string, string>, draft: Record<string, string>): Record<string, string> {
  const merged = { ...saved, ...draft }
  return Object.fromEntries(Object.entries(merged).filter(([, v]) => v.trim()))
}

function doc(input: unknown): TiptapDoc | null {
  const d = input as TiptapDoc | null
  return d && typeof d === 'object' && d.type === 'doc' && (d.content === undefined || Array.isArray(d.content)) ? d : null
}

function docs(input: unknown): Record<string, TiptapDoc> {
  const out: Record<string, TiptapDoc> = {}
  for (const [lang, d] of Object.entries((input && typeof input === 'object' ? input : {}) as Record<string, unknown>)) {
    const parsed = doc(d)
    if (parsed) out[lang] = parsed
  }
  return out
}

function url(v: unknown): string | undefined {
  return typeof v === 'string' && /^(https?:\/\/|\/)/.test(v.trim()) ? v.trim().slice(0, 2000) : undefined
}

function unit(v: unknown): number | undefined {
  return typeof v === 'number' && v >= 0 && v <= 1 ? v : undefined
}

function parseHero(input: unknown): CampaignBranding | undefined {
  if (!input || typeof input !== 'object') return undefined
  const b = input as Record<string, unknown>
  return {
    image_url: url(b.image_url),
    image_alt: parseText(b.image_alt) ?? undefined,
    image_credit: typeof b.image_credit === 'string' ? b.image_credit.slice(0, 200) : undefined,
    focal_x: unit(b.focal_x),
    focal_y: unit(b.focal_y),
    tint: b.tint === false ? false : undefined,
    share_image_url: url(b.share_image_url)
  }
}

function parseBrand(input: unknown): SiteBranding | undefined {
  if (!input || typeof input !== 'object') return undefined
  const b = input as Record<string, unknown>
  return {
    color: typeof b.color === 'string' && parseHex(b.color) ? b.color : undefined,
    logo_url: url(b.logo_url)
  }
}

export function parseLandingDraft(input: unknown): LandingDraft {
  const b = (input ?? {}) as Record<string, unknown>
  const l = (b.landing ?? {}) as Record<string, unknown>
  const custom: LandingCustomSection[] = []
  for (const raw of Array.isArray(l.custom) ? (l.custom as Record<string, unknown>[]).slice(0, 12) : []) {
    const heading = parseText(raw?.heading)
    if (!heading) continue
    custom.push({
      id: typeof raw.id === 'string' ? raw.id.slice(0, 40) : crypto.randomUUID(),
      heading,
      body: docs(raw.body),
      image_url: url(raw.image_url),
      image_alt: parseText(raw.image_alt) ?? undefined,
      video_url: videoEmbed(url(raw.video_url)) ? url(raw.video_url) : undefined,
      button_label: parseText(raw.button_label) ?? undefined,
      button_url: url(raw.button_url)
    })
  }
  return {
    landing: {
      subtitle: parseText(l.subtitle) ?? undefined,
      why: docs(l.why),
      about: docs(l.about),
      together: docs(l.together),
      hidden: Array.isArray(l.hidden) ? (l.hidden as unknown[]).filter((s): s is string => typeof s === 'string') : undefined,
      order: Array.isArray(l.order) ? (l.order as unknown[]).filter((s): s is string => typeof s === 'string') : undefined,
      custom,
      stories: typeof l.stories === 'boolean' ? l.stories : undefined,
      story_ids: parseStoryIds(l.story_ids),
      about_hidden: parseAboutHidden(l.about_hidden)
    },
    description: parseText(b.description),
    branding: parseHero(b.branding),
    brand: parseBrand(b.brand),
    strings: parseStrings(b.strings),
    campaign: parseCampaign(b.campaign),
    languages: parseLanguages(b.languages)
  }
}

function oneOf<T extends string>(v: unknown, values: readonly T[]): T | undefined {
  return values.includes(v as T) ? v as T : undefined
}

function count(v: unknown): number | null | undefined {
  if (v === null) return null
  return typeof v === 'number' && Number.isInteger(v) && v > 0 && v <= 1_000_000 ? v : undefined
}

function date(v: unknown): string | null | undefined {
  if (v === null) return null
  return isIsoDate(v) ? v : undefined
}

function parseCampaign(input: unknown): CampaignDraft | undefined {
  if (!input || typeof input !== 'object') return undefined
  const c = input as Record<string, unknown>
  const name = typeof c.name === 'string' && c.name.trim().length >= 2 ? c.name.trim().slice(0, 120) : undefined
  const out: CampaignDraft = {
    name,
    start_mode: oneOf(c.start_mode, ['date', 'join'] as const),
    start_date: date(c.start_date),
    end_mode: oneOf(c.end_mode, ['date', 'none', 'days'] as const),
    end_date: date(c.end_date),
    length_days: count(c.length_days),
    goal: oneOf(c.goal, ['people', 'prayer_time', 'coverage'] as const),
    goal_target: count(c.goal_target),
    cadence: oneOf(c.cadence, ['daily', 'weekly', 'monthly'] as const),
    track_time: typeof c.track_time === 'boolean' ? c.track_time : undefined
  }
  return Object.fromEntries(Object.entries(out).filter(([, v]) => v !== undefined)) as CampaignDraft
}

function parseLanguages(input: unknown): LandingDraft['languages'] {
  if (!input || typeof input !== 'object') return undefined
  const l = input as Record<string, unknown>
  const languages = Array.isArray(l.languages) ? [...new Set((l.languages as unknown[]).filter(isLanguage))].slice(0, 40) : []
  if (!languages.length) return undefined
  const def = isLanguage(l.default_language) && languages.includes(l.default_language) ? l.default_language : languages[0]!
  return { languages, default_language: def }
}

function parseStrings(input: unknown): Record<string, string> {
  const out: Record<string, string> = {}
  for (const [key, value] of Object.entries((input && typeof input === 'object' ? input : {}) as Record<string, unknown>)) {
    if ((EDITABLE_SITE_STRINGS as readonly string[]).includes(key) && typeof value === 'string') out[key] = value.slice(0, 2000)
  }
  return out
}
