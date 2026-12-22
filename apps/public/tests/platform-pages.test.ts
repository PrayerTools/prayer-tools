import { describe, expect, test } from 'bun:test'
import { RAMADAN_YEARS, nextRamadanStart, platformPagePath, ramadanYear } from '../server/utils/platform-pages'

describe('platformPagePath', () => {
  test('/ramadan opens the newest year', () => {
    expect(platformPagePath('/ramadan')).toEqual({ kind: 'redirect', to: `/ramadan-${Math.max(...RAMADAN_YEARS)}` })
  })

  test('each year has a page, with or without a trailing slash', () => {
    for (const year of RAMADAN_YEARS) {
      expect(platformPagePath(`/ramadan-${year}`)).toEqual({ kind: 'ramadan', year })
      expect(platformPagePath(`/ramadan-${year}/`)).toEqual({ kind: 'ramadan', year })
      expect(ramadanYear(year).campaigns.length).toBeGreaterThan(0)
    }
  })

  test('WordPress addresses redirect to the new ones', () => {
    expect(platformPagePath('/ramadan_2022/')).toEqual({ kind: 'redirect', to: '/ramadan-2022' })
    expect(platformPagePath('/giving/')).toEqual({ kind: 'redirect', to: '/give' })
  })

  test('other paths are not pages', () => {
    for (const path of ['/', '/my', '/ramadan-1999', '/ramadan-2026/pray', '/give/now', '/ramadan-champions-2026']) expect(platformPagePath(path)).toBeNull()
  })
})

test('the next Ramadan is the first one still to start', () => {
  expect(nextRamadanStart('2026-12-22')).toBe('2027-02-08')
  expect(nextRamadanStart('2027-02-08')).toBe('2028-01-28')
})
