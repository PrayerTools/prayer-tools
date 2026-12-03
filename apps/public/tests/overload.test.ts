import { describe, expect, test } from 'bun:test'
import { busyLanguage, busyPage, createInFlight } from '../server/lib/overload'

describe('createInFlight', () => {
  test('hands out slots up to the limit, then none', () => {
    const f = createInFlight(2)
    expect(f.acquire()).not.toBeNull()
    expect(f.acquire()).not.toBeNull()
    expect(f.acquire()).toBeNull()
    expect(f.current).toBe(2)
  })

  test('a released slot can be taken again, and releasing twice frees it once', () => {
    const f = createInFlight(1)
    const release = f.acquire()!
    release()
    release()
    expect(f.current).toBe(0)
    expect(f.acquire()).not.toBeNull()
    expect(f.acquire()).toBeNull()
  })
})

describe('busy page', () => {
  test('picks the first language it has from Accept-Language, else English', () => {
    expect(busyLanguage('de-DE,fr;q=0.8,en;q=0.5')).toBe('fr')
    expect(busyLanguage('pt-BR')).toBe('pt')
    expect(busyLanguage('de, nl')).toBe('en')
    expect(busyLanguage(undefined)).toBe('en')
  })

  test('is a complete page that reloads itself, right to left in Arabic', () => {
    const en = busyPage('en')
    expect(en).toContain('<html lang="en" dir="ltr">')
    expect(en).toContain('http-equiv="refresh" content="10"')
    expect(en).toContain('Many people are praying right now')
    expect(busyPage('ar')).toContain('dir="rtl"')
  })
})
