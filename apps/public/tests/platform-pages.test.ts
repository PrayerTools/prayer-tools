import { describe, expect, test } from 'bun:test'
import { RAMADAN_YEARS, nextRamadanDates, platformPagePath, ramadanOnHome, ramadanYear } from '../server/utils/platform-pages'
import { RAMADAN_NEXT_YEAR, ramadanDateRange, timeCommitted } from '../shared/ramadan'
import world from '../app/utils/world-map.json'

describe('platformPagePath', () => {
  test('/ramadan opens the coming year', () => {
    expect(platformPagePath('/ramadan')).toEqual({ kind: 'redirect', to: `/ramadan-${RAMADAN_NEXT_YEAR}` })
    expect(RAMADAN_NEXT_YEAR).toBe(Math.max(...RAMADAN_YEARS))
  })

  test('each year has a page, with or without a trailing slash', () => {
    for (const year of RAMADAN_YEARS) {
      expect(platformPagePath(`/ramadan-${year}`)).toEqual({ kind: 'ramadan', year })
      expect(platformPagePath(`/ramadan-${year}/`)).toEqual({ kind: 'ramadan', year })
    }
  })

  test('WordPress addresses open or redirect to the new ones', () => {
    expect(platformPagePath('/ramadan_2022/')).toEqual({ kind: 'redirect', to: '/ramadan-2022' })
    expect(platformPagePath('/ramadan-champions-2026/')).toEqual({ kind: 'redirect', to: '/ramadan-champions' })
    expect(platformPagePath('/giving/')).toEqual({ kind: 'redirect', to: '/give' })
    expect(platformPagePath('/about/')).toEqual({ kind: 'about' })
    expect(platformPagePath('/pray-with-amazing-insight/')).toEqual({ kind: 'insight' })
  })

  test('other paths are not pages', () => {
    for (const path of ['/', '/my', '/ramadan-1999', '/ramadan-2026/pray', '/give/now', '/constructor']) expect(platformPagePath(path)).toBeNull()
  })
})

describe('finished years', () => {
  const years = RAMADAN_YEARS.slice(1).map(y => ramadanYear(y)!)

  test('show the same totals', () => {
    for (const y of years) {
      const labels = y.stats.map(s => s[0])
      for (const label of ['Campaigns', 'Intercessors', '15-minute time slots filled', 'Total time committed']) expect(labels).toContain(label)
    }
  })

  test('list campaigns in countries the map can show', () => {
    for (const y of years) {
      expect(y.campaigns.length).toBeGreaterThan(0)
      for (const code of y.campaigns.flatMap(c => c.countries)) expect(Object.keys(world.countries)).toContain(code)
    }
  })
})

test('the coming Ramadan is 30 days, and shows on the home page from 60 days before until it ends', () => {
  expect(nextRamadanDates()).toEqual({ start: '2027-02-08', end: '2027-03-09' })
  expect(ramadanDateRange(nextRamadanDates())).toBe('February 8 – March 9')
  expect(['2026-12-09', '2026-12-10', '2027-03-09', '2027-03-10'].map(ramadanOnHome)).toEqual([false, true, true, false])
})

test('committed time reads like the finished years', () => {
  expect(timeCommitted(960)).toBe('16 hours')
  expect(timeCommitted(1440)).toBe('1 day')
  expect(timeCommitted(Math.round(334.2 * 1440) + 365 * 1440)).toBe('1 year 334.2 days')
})
