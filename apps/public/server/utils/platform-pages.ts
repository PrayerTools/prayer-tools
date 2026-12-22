// The platform host's English-only public pages: a page per Ramadan, the
// Ramadan champions page, about, prayer insight, and the give page.
import { addDays } from '@prayertools/shared/dates'
import { RAMADAN_START_DATES } from '@prayertools/shared/setup'
import { RAMADAN_DAYS } from '@prayertools/shared/ramadan'
import type { RamadanYearView } from '../../shared/view'
import { RAMADAN_NEXT_YEAR } from '../../shared/ramadan'
import ramadan2022 from '../data/ramadan/2022.json'
import ramadan2023 from '../data/ramadan/2023.json'
import ramadan2024 from '../data/ramadan/2024.json'
import ramadan2025 from '../data/ramadan/2025.json'
import ramadan2026 from '../data/ramadan/2026.json'

// Finished years, newest first.
const YEARS: RamadanYearView[] = [ramadan2026, ramadan2025, ramadan2024, ramadan2023, ramadan2022]

// `/ramadan` opens the first.
export const RAMADAN_YEARS = [RAMADAN_NEXT_YEAR, ...YEARS.map(y => y.year)]

// How long before Ramadan the home page points to it.
const HOME_DAYS = 60

export type PlatformPagePath = { kind: 'give' | 'about' | 'insight' | 'ramadan_champions' } | { kind: 'ramadan', year: number } | { kind: 'redirect', to: string }

const PAGES: Record<string, PlatformPagePath> = {
  '/give': { kind: 'give' },
  '/giving': { kind: 'redirect', to: '/give' },
  '/about': { kind: 'about' },
  '/pray-with-amazing-insight': { kind: 'insight' },
  '/ramadan-champions': { kind: 'ramadan_champions' },
  '/ramadan': { kind: 'redirect', to: `/ramadan-${RAMADAN_NEXT_YEAR}` }
}

export function platformPagePath(pathname: string): PlatformPagePath | null {
  const path = pathname.replace(/\/+$/, '').toLowerCase()
  if (Object.hasOwn(PAGES, path)) return PAGES[path]!
  if (/^\/ramadan-champions-\d{4}$/.test(path)) return { kind: 'redirect', to: '/ramadan-champions' }
  const m = path.match(/^\/ramadan([-_])(\d{4})$/)
  if (!m || !RAMADAN_YEARS.includes(Number(m[2]))) return null
  return m[1] === '_' ? { kind: 'redirect', to: `/ramadan-${m[2]}` } : { kind: 'ramadan', year: Number(m[2]) }
}

// A finished year's results; null for the year still to come.
export function ramadanYear(year: number): RamadanYearView | null {
  return YEARS.find(y => y.year === year) ?? null
}

export function nextRamadanDates(): { start: string, end: string } {
  const start = RAMADAN_START_DATES.find(d => d.startsWith(`${RAMADAN_NEXT_YEAR}-`))!
  return { start, end: addDays(start, RAMADAN_DAYS - 1) }
}

export function ramadanOnHome(today: string): boolean {
  const { start, end } = nextRamadanDates()
  return today >= addDays(start, -HOME_DAYS) && today <= end
}
