// The platform host's English-only public pages: a page per Ramadan and the give page.
import { RAMADAN_START_DATES } from '@prayertools/shared/setup'
import type { RamadanYearView } from '../../shared/view'
import ramadan2022 from '../data/ramadan/2022.json'
import ramadan2023 from '../data/ramadan/2023.json'
import ramadan2024 from '../data/ramadan/2024.json'
import ramadan2025 from '../data/ramadan/2025.json'
import ramadan2026 from '../data/ramadan/2026.json'

const YEARS: RamadanYearView[] = [ramadan2026, ramadan2025, ramadan2024, ramadan2023, ramadan2022]

// Newest first; `/ramadan` opens the first.
export const RAMADAN_YEARS = YEARS.map(y => y.year)

export type PlatformPagePath = { kind: 'give' } | { kind: 'ramadan', year: number } | { kind: 'redirect', to: string }

export function platformPagePath(pathname: string): PlatformPagePath | null {
  const path = pathname.replace(/\/+$/, '').toLowerCase()
  if (path === '/give') return { kind: 'give' }
  if (path === '/giving') return { kind: 'redirect', to: '/give' }
  if (path === '/ramadan') return { kind: 'redirect', to: `/ramadan-${RAMADAN_YEARS[0]}` }
  const m = path.match(/^\/ramadan([-_])(\d{4})$/)
  if (!m || !RAMADAN_YEARS.includes(Number(m[2]))) return null
  return m[1] === '_' ? { kind: 'redirect', to: `/ramadan-${m[2]}` } : { kind: 'ramadan', year: Number(m[2]) }
}

export function ramadanYear(year: number): RamadanYearView {
  return YEARS.find(y => y.year === year)!
}

// The first day of the next Ramadan after `today`.
export function nextRamadanStart(today: string): string | null {
  return RAMADAN_START_DATES.find(d => d > today) ?? null
}
