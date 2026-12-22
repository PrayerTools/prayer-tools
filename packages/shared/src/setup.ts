// Campaign setup: the four answers (start, end, goal, cadence), the templates
// that pre-fill them, and everything that follows from them (length, status,
// which commitment fields are asked). Options and defaults live here; a
// campaign stores its answers.
import type { Cadence, CampaignKind, EndMode, Frequency, Goal, StartMode } from './db/schema'
import { addDays, addMonths, daysBetween, isIsoDate, localDateOf, todayIn } from './dates'
import { campaignSlugError } from './paths'
import { entryNumber } from './schedule'

export const START_MODES: readonly StartMode[] = ['date', 'join']
export const END_MODES: readonly EndMode[] = ['date', 'none', 'days']
export const GOALS: readonly Goal[] = ['prayer_time', 'people', 'coverage']
export const CADENCES: readonly Cadence[] = ['daily', 'weekly', 'monthly']

export const FIXED_MAX_DAYS = 50
export const DEFAULT_DURATION_MIN = 15
export const DURATION_OPTIONS = [5, 10, 15, 20, 30, 45, 60, 90, 120]
export const SLOT_OPTIONS = [5, 10, 15, 30, 60]
export const DEFAULT_SLOT_MIN = 15
// The target when a campaign sets none: people signed up, or minutes of prayer a day.
export const DEFAULT_GOAL_TARGET = { people: 100, prayer_time: 1500 } as const

// Null for 24/7 coverage, whose target is every slot.
export function goalTarget(c: { goal: Goal, goal_target: number | null }): number | null {
  return c.goal === 'coverage' ? null : c.goal_target ?? DEFAULT_GOAL_TARGET[c.goal]
}

export interface SetupAnswers {
  start_mode: StartMode
  start_date: string | null
  end_mode: EndMode
  end_date: string | null
  length_days: number | null
  goal: Goal
  cadence: Cadence
  track_time: boolean
}

export const SETUP_DEFAULTS: SetupAnswers = {
  start_mode: 'date',
  start_date: null,
  end_mode: 'date',
  end_date: null,
  length_days: null,
  goal: 'people',
  cadence: 'daily',
  track_time: true
}

export interface CampaignTemplate {
  key: string
  // Pre-filled answers. `length_days` with a date start becomes an end date
  // `length_days - 1` days after the chosen start.
  setup: Partial<SetupAnswers>
  // Answers the champion still picks (shown unlocked in the setup form).
  open: (keyof SetupAnswers)[]
  // Library topics suggested first in the catalog.
  topics: string[]
  // Tied to a time of year: its libraries fit only campaigns from this template.
  seasonal?: boolean
  // Landing sections shown by default (the rest start hidden).
  hiddenSections: string[]
  // Default end-of-campaign call to action kind.
  cta: 'none' | 'next_campaign'
}

export const TEMPLATES: readonly CampaignTemplate[] = [
  {
    key: 'generic',
    setup: {},
    open: ['start_mode', 'start_date', 'end_mode', 'end_date', 'length_days', 'goal', 'cadence', 'track_time'],
    topics: [],
    hiddenSections: [],
    cta: 'none'
  },
  {
    key: 'ramadan',
    setup: { start_mode: 'date', end_mode: 'date', length_days: 30, cadence: 'daily' },
    open: ['start_date', 'goal', 'track_time'],
    topics: ['ramadan'],
    seasonal: true,
    hiddenSections: [],
    cta: 'none'
  },
  // Fixed dates by default; the champion can make it start anytime, so each
  // person begins at day 1 however many days after the start they find it.
  {
    key: 'disaster_4',
    setup: { start_mode: 'date', end_mode: 'date', length_days: 4, cadence: 'daily' },
    open: ['start_mode', 'start_date', 'goal', 'track_time'],
    topics: ['crisis'],
    hiddenSections: ['stories'],
    cta: 'next_campaign'
  },
  {
    key: 'anytime',
    setup: { start_mode: 'join', end_mode: 'days', length_days: null, cadence: 'daily' },
    open: ['start_date', 'cadence', 'goal', 'track_time'],
    topics: [],
    hiddenSections: [],
    cta: 'none'
  }
]

export function getTemplate(key: string | null | undefined): CampaignTemplate {
  return TEMPLATES.find(t => t.key === key) ?? TEMPLATES[0]!
}

// Expected first days of Ramadan (the start can shift a day with the moon).
export const RAMADAN_START_DATES = [
  '2026-02-18', '2027-02-08', '2028-01-28', '2029-01-16', '2030-01-05',
  '2030-12-26', '2031-12-15', '2032-12-04', '2033-11-23', '2034-11-12'
] as const

// Start date a template suggests, on or after `today`; null when it has none.
// A crisis campaign starts tomorrow, leaving a day to prepare its content.
export function suggestedStartDate(key: string, today: string): string | null {
  if (key === 'disaster_4') return addDays(today, 1)
  if (key !== 'ramadan') return null
  return RAMADAN_START_DATES.find(d => d >= today) ?? null
}

// The 1st a monthly campaign starts on for a chosen date: the 1st of its month,
// or of the next month when the date is in the current month, whose 1st has passed.
export function monthlyStartDate(date: string, today: string): string {
  const first = `${date.slice(0, 8)}01`
  return first < today && date.slice(0, 7) === today.slice(0, 7) ? addMonths(first, 1) : first
}

// How many days ahead of Ramadan a new campaign is offered the Ramadan template.
export const RAMADAN_OFFER_DAYS = 180

// Templates a new campaign can start from on `today`; "generic" (build your own)
// is always first, and the crisis template is always offered.
export function offeredTemplates(today: string): string[] {
  const ramadan = suggestedStartDate('ramadan', today)
  return ['generic', ...(ramadan && daysBetween(today, ramadan) <= RAMADAN_OFFER_DAYS ? ['ramadan'] : []), 'disaster_4']
}

// Whether dates from `start` to `end` overlap the 30 days from a Ramadan start.
export function overlapsRamadan(start: string, end: string): boolean {
  return RAMADAN_START_DATES.some(d => start <= addDays(d, 29) && end >= d)
}

// The template whose prayer content suits a campaign: its own, or for a
// campaign from a template without topics, Ramadan when its dates fall in Ramadan.
export function contentTemplateKey(c: { template_key: string | null, start_mode: StartMode, start_date: string | null, end_mode: EndMode, end_date: string | null }): string {
  const key = c.template_key ?? 'generic'
  if (getTemplate(key).topics.length || c.start_mode !== 'date' || c.end_mode !== 'date' || !c.start_date || !c.end_date) return key
  return overlapsRamadan(c.start_date, c.end_date) ? 'ramadan' : key
}

// A built-in template with the answers of a champion's own template laid
// over it (`length_days` of a dated campaign is its length, as in TEMPLATES).
export function withPersonalSetup(key: string | null, setup: Partial<SetupAnswers>): CampaignTemplate {
  const base = getTemplate(key)
  const answers = Object.fromEntries(Object.entries(setup).filter(([k, v]) => k in SETUP_DEFAULTS && v !== undefined))
  return { ...base, setup: { ...base.setup, ...answers } }
}

// Fills the answers the champion left out from the template. Locking a
// template's answers is up to the setup form.
export function applyTemplate(key: string | CampaignTemplate, chosen: Partial<SetupAnswers>): SetupAnswers {
  const t = typeof key === 'string' ? getTemplate(key) : key
  const merged: SetupAnswers = { ...SETUP_DEFAULTS, ...t.setup }
  for (const k of Object.keys(SETUP_DEFAULTS) as (keyof SetupAnswers)[]) {
    if (chosen[k] !== undefined) (merged as unknown as Record<string, unknown>)[k] = chosen[k]
  }
  if (merged.start_mode === 'date' && merged.end_mode === 'date' && !chosen.end_date && t.setup.length_days && merged.start_date) {
    merged.end_date = addDays(merged.start_date, t.setup.length_days - 1)
  }
  if (merged.start_mode === 'date' && merged.end_mode === 'days') merged.end_mode = 'date'
  if (merged.start_mode === 'join' && merged.end_mode === 'date') merged.end_mode = 'days'
  if (merged.end_mode !== 'days') merged.length_days = null
  if (merged.end_mode !== 'date') merged.end_date = null
  return merged
}

export function validateSetup(a: SetupAnswers, kind: CampaignKind | null = null): string[] {
  const errors: string[] = []
  // Side campaigns run on fixed dates beside the main campaign.
  if (kind === 'side' && (a.start_mode !== 'date' || a.end_mode !== 'date')) errors.push('end_mode')
  if (!START_MODES.includes(a.start_mode)) errors.push('start_mode')
  if (!END_MODES.includes(a.end_mode)) errors.push('end_mode')
  if (!GOALS.includes(a.goal)) errors.push('goal')
  if (!CADENCES.includes(a.cadence)) errors.push('cadence')
  if (a.start_mode === 'date' && !isIsoDate(a.start_date)) errors.push('start_date')
  // A personal-start campaign may have a start date: nobody begins before it.
  if (a.start_mode === 'join' && a.start_date !== null && !isIsoDate(a.start_date)) errors.push('start_date')
  if (a.start_mode === 'date' && a.end_mode === 'days') errors.push('end_mode')
  if (a.start_mode === 'join' && a.end_mode === 'date') errors.push('end_mode')
  if (a.end_mode === 'date') {
    if (!isIsoDate(a.end_date)) errors.push('end_date')
    else if (a.start_date && a.end_date < a.start_date) errors.push('end_date')
  }
  // Coverage is a grid over fixed dates; open-ended campaigns aim for prayer time.
  if (a.goal === 'coverage' && (a.start_mode !== 'date' || a.end_mode !== 'date')) errors.push('goal')
  // Monthly entries are calendar months, and a grid filled once a month stays empty.
  if (a.cadence === 'monthly' && a.start_mode === 'date' && isIsoDate(a.start_date) && !a.start_date.endsWith('-01')) errors.push('start_date')
  if (a.cadence === 'monthly' && a.goal === 'coverage') errors.push('goal')
  if (a.end_mode === 'days' && a.length_days !== null && !(Number.isInteger(a.length_days) && a.length_days >= 1 && a.length_days <= 3650)) {
    errors.push('length_days')
  }
  return errors
}

// ── Derived from the answers ───────────────────────────────────────────────

export interface CampaignDates {
  start_mode: StartMode
  start_date: string | null
  end_mode: EndMode
  end_date: string | null
  length_days: number | null
  cadence: Cadence
  timezone: string
  ended_at?: Date | string | null
}

// A shared-calendar campaign ending within 50 days of its start is fixed;
// anything longer, open-ended or personal-start is ongoing.
export function displayLength(c: CampaignDates): 'fixed' | 'ongoing' {
  if (c.start_mode === 'date' && c.end_mode === 'date' && c.start_date && c.end_date) {
    return daysBetween(c.start_date, c.end_date) <= FIXED_MAX_DAYS ? 'fixed' : 'ongoing'
  }
  return 'ongoing'
}

export type CampaignType = 'fixed' | 'ongoing' | 'anytime'

// The kind of campaign the setup form offers: 'anytime' starts when each
// person signs up, 'fixed' runs on shared dates for up to 50 days, 'ongoing' is any other.
export function campaignType(c: Pick<CampaignDates, 'start_mode' | 'start_date' | 'end_mode' | 'end_date'>): CampaignType {
  if (c.start_mode === 'join') return 'anytime'
  if (c.end_mode === 'none') return 'ongoing'
  if (c.start_date && c.end_date && daysBetween(c.start_date, c.end_date) > FIXED_MAX_DAYS) return 'ongoing'
  return 'fixed'
}

// The date of a campaign that runs on one day only, null for any other.
// Monthly campaigns count in whole months.
export function onlyDay(c: Pick<CampaignDates, 'start_mode' | 'start_date' | 'end_mode' | 'end_date' | 'cadence'>): string | null {
  return c.start_mode === 'date' && c.end_mode === 'date' && c.cadence !== 'monthly' && c.start_date && c.start_date === c.end_date ? c.start_date : null
}

export type CampaignStatus = 'upcoming' | 'active' | 'ended'

export function campaignStatus(c: CampaignDates, now: Date = new Date()): CampaignStatus {
  if (c.ended_at) return 'ended'
  const today = todayIn(c.timezone, now)
  if (c.start_date && today < c.start_date) return 'upcoming'
  if (c.end_mode === 'date' && c.end_date && today > c.end_date) return 'ended'
  return 'active'
}

// The last day of a campaign: its end date, or the day it was ended when that
// came sooner or it has no end date. Null while an open-ended one runs.
export function campaignEndDate(c: Pick<CampaignDates, 'end_mode' | 'end_date' | 'timezone' | 'ended_at'>): string | null {
  const planned = c.end_mode === 'date' ? c.end_date : null
  const ended = c.ended_at ? localDateOf(new Date(c.ended_at), c.timezone) : null
  if (planned && ended) return ended < planned ? ended : planned
  return planned ?? ended
}

// Number of entries in the campaign's content sequence, when bounded. A
// personal-start campaign without a length follows its content (see
// `campaignEntries` in content.ts).
export function campaignLength(c: CampaignDates): number | null {
  if (c.end_mode === 'days') return c.length_days
  if (c.end_mode === 'date' && c.start_date && c.end_date) return entryNumber(c.start_date, c.cadence, c.end_date)
  return null
}

// How often a campaign's reminders can repeat: monthly campaigns remind
// monthly, the others daily or on chosen weekdays.
export function frequencyOptions(cadence: Cadence): Frequency[] {
  return cadence === 'monthly' ? ['monthly'] : ['daily', 'weekly']
}

// What a commitment asks for, by goal.
export function durationRule(goal: Goal, trackTime: boolean): 'required' | 'optional' | 'hidden' {
  if (goal === 'people') return trackTime ? 'optional' : 'hidden'
  return 'required'
}

export interface CampaignSlots {
  goal: Goal
  slot_min?: number | null
}

// Length of one 24/7 coverage slot in minutes.
export function slotMinutes(c: CampaignSlots): number {
  return c.slot_min ?? DEFAULT_SLOT_MIN
}

// Prayer lengths a commitment may choose: on 24/7 campaigns whole slots only,
// so every commitment fills complete cells of the coverage grid.
export function durationOptions(c: CampaignSlots): number[] {
  if (c.goal !== 'coverage') return [...DURATION_OPTIONS]
  const slot = slotMinutes(c)
  return DURATION_OPTIONS.filter(d => d >= slot && d % slot === 0)
}

// The site's default prayer length; on 24/7 campaigns moved up to the nearest
// whole number of slots.
export function defaultDuration(c: CampaignSlots, siteDefault: number): number {
  if (c.goal !== 'coverage') return siteDefault
  const options = durationOptions(c)
  return options.find(d => d >= siteDefault) ?? options[options.length - 1]!
}

export interface CampaignLike extends CampaignDates {
  id: string
  kind?: CampaignKind | null
  created_at?: Date | string
  published_at?: Date | string | null
}

// A draft campaign (no `published_at`) is being set up: it stays off the
// public site until it is published.
export function isPublishedCampaign(c: { published_at?: Date | string | null }): boolean {
  return c.published_at !== null
}

// A side campaign runs beside the main campaign at its own address
// (`/ramadan-2027`) and never takes the site's root address.
export function isSideCampaign(c: { kind?: CampaignKind | null }): boolean {
  return c.kind === 'side'
}

// The site's current campaign, from its published main campaigns: the active
// one, else the next upcoming one (signup opens before the start), else the
// most recent ended one (the site is between campaigns).
export function pickCurrentCampaign<T extends CampaignLike>(campaigns: T[], now: Date = new Date()): { campaign: T, state: 'upcoming' | 'active' | 'between' } | null {
  const withStatus = campaigns.filter(c => !isSideCampaign(c) && isPublishedCampaign(c)).map(c => ({ c, s: campaignStatus(c, now) }))
  const active = withStatus.filter(x => x.s === 'active')
  if (active.length) {
    active.sort((a, b) => (b.c.start_date ?? '').localeCompare(a.c.start_date ?? ''))
    return { campaign: active[0]!.c, state: 'active' }
  }
  const upcoming = withStatus.filter(x => x.s === 'upcoming').sort((a, b) => (a.c.start_date ?? '').localeCompare(b.c.start_date ?? ''))
  if (upcoming.length) return { campaign: upcoming[0]!.c, state: 'upcoming' }
  const ended = withStatus.filter(x => x.s === 'ended').sort((a, b) => (campaignEndDate(b.c) ?? '').localeCompare(campaignEndDate(a.c) ?? ''))
  if (ended.length) return { campaign: ended[0]!.c, state: 'between' }
  return null
}

// The campaign an ended one invites its intercessors to when the champion set
// no button of their own. A template with the `next_campaign` call to action
// hands on to the first published campaign starting after it that hasn't
// ended (a 4-day crisis campaign to the longer one after it); failing that, a side
// campaign invites to the main campaign while it runs or is open for signup.
export function handOnCampaign<T extends CampaignLike>(campaign: { id?: string, kind?: CampaignKind | null, template_key?: string | null, start_date?: string | null }, campaigns: T[], now: Date = new Date()): T | null {
  const start = campaign.start_date
  if (getTemplate(campaign.template_key).cta === 'next_campaign' && start) {
    const next = campaigns
      .filter(c => c.id !== campaign.id && isPublishedCampaign(c) && !!c.start_date && c.start_date > start && campaignStatus(c, now) !== 'ended')
      .sort((a, b) => a.start_date!.localeCompare(b.start_date!))[0]
    if (next) return next
  }
  if (!isSideCampaign(campaign)) return null
  const current = pickCurrentCampaign(campaigns, now)
  return current && current.state !== 'between' ? current.campaign : null
}

// Main campaign date ranges on one site may not overlap, so the site's root
// address always shows one campaign. Personal-start campaigns and open-ended
// ones occupy everything from their start onwards.
export function campaignsOverlap(a: CampaignDates, b: CampaignDates): boolean {
  if (a.ended_at || b.ended_at) return false
  const range = (c: CampaignDates): [string, string] => [
    c.start_date ?? '0000-01-01',
    c.end_mode === 'date' && c.end_date ? c.end_date : '9999-12-31'
  ]
  const [as, ae] = range(a)
  const [bs, be] = range(b)
  return as <= be && bs <= ae
}

// The main campaign a new or edited campaign's dates would clash with. Side
// campaigns may overlap any campaign.
export function overlappingCampaign<T extends CampaignLike>(dates: CampaignDates, kind: CampaignKind | null, others: T[]): T | null {
  if (kind === 'side') return null
  return others.find(o => !isSideCampaign(o) && campaignsOverlap(dates, o)) ?? null
}

// URL slug for a new campaign: the start year, suffixed when already taken.
export function suggestCampaignSlug(startDate: string | null, taken: string[], now: Date = new Date()): string {
  const base = (startDate ?? now.toISOString()).slice(0, 4)
  if (!taken.includes(base)) return base
  for (let i = 2; i < 100; i++) {
    const s = `${base}-${i}`
    if (!taken.includes(s)) return s
  }
  return `${base}-${Date.now()}`
}

// URL slug for a new side campaign, from its name: `Ramadan 2027` becomes
// `ramadan-2027`; a name without a year gets the start year.
export function suggestSideSlug(name: string, startDate: string | null, taken: string[], now: Date = new Date()): string {
  const year = (startDate ?? now.toISOString()).slice(0, 4)
  let base = name.normalize('NFKD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 30).replace(/-+$/, '')
  if (!/\d{4}/.test(base)) base = base ? `${base}-${year}` : year
  if (campaignSlugError(base)) base = `${base}-${year}`
  if (!taken.includes(base)) return base
  for (let i = 2; i < 100; i++) {
    const s = `${base}-${i}`
    if (!taken.includes(s)) return s
  }
  return `${base}-${Date.now()}`
}
