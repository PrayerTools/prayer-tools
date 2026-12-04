import { describe, expect, test } from 'bun:test'
import { VERIFY_TOKEN_DAYS } from '@prayertools/shared/subscriptions'
import { bySite, missingEnv, parseSites, windowStart, type PendingRow } from './pending'

const DAY = 86_400_000
const at = (iso: string) => new Date(iso)

describe('windowStart', () => {
  test('is the confirmation window before now', () => {
    const now = at('2026-12-10T12:00:00Z')
    expect(windowStart(now).getTime()).toBe(now.getTime() - VERIFY_TOKEN_DAYS * DAY)
  })
})

describe('parseSites', () => {
  test('no filter without the option or with an empty one', () => {
    expect(parseSites(undefined)).toBeNull()
    expect(parseSites('')).toBeNull()
    expect(parseSites(' , ')).toBeNull()
  })

  test('trims, lowercases and drops repeats', () => {
    expect(parseSites('yemen, Niger,,yemen')).toEqual(['yemen', 'niger'])
  })
})

describe('missingEnv', () => {
  const dry = { DATABASE_URL: 'a', APP_DATABASE_URL: 'b', PT_SITE_BASE_HOST: 'c' }

  test('a dry run needs the databases and the site base host', () => {
    expect(missingEnv(dry, false)).toEqual([])
    expect(missingEnv({ DATABASE_URL: 'a' }, false)).toEqual(['APP_DATABASE_URL', 'PT_SITE_BASE_HOST'])
  })

  test('sending also needs the outbox key and the secret', () => {
    expect(missingEnv(dry, true)).toEqual(['MAIL_OUTBOX_PUBLIC_KEY', 'PT_SECRET'])
    expect(missingEnv({ ...dry, MAIL_OUTBOX_PUBLIC_KEY: 'k', PT_SECRET: '' }, true)).toEqual(['PT_SECRET'])
    expect(missingEnv({ ...dry, MAIL_OUTBOX_PUBLIC_KEY: 'k', PT_SECRET: 's' }, true)).toEqual([])
  })
})

describe('bySite', () => {
  const row = (id: string, orgId: string, slug: string, createdAt: string): PendingRow => ({ id, orgId, slug, createdAt: at(createdAt) })

  test('nothing waiting is no sites', () => {
    expect(bySite([])).toEqual([])
  })

  test('groups by site, ordered by slug', () => {
    const sites = bySite([
      row('s1', 'org-b', 'yemen', '2026-12-01T00:00:00Z'),
      row('s2', 'org-a', 'niger', '2026-12-01T00:00:00Z'),
      row('s3', 'org-b', 'yemen', '2026-12-01T00:00:00Z')
    ])
    expect(sites.map(s => [s.slug, s.orgId, s.ids])).toEqual([['niger', 'org-a', ['s2']], ['yemen', 'org-b', ['s1', 's3']]])
  })

  test('a site closes when its earliest signup leaves the window', () => {
    const [site] = bySite([
      row('s1', 'org-a', 'niger', '2026-12-03T00:00:00Z'),
      row('s2', 'org-a', 'niger', '2026-12-01T06:00:00Z'),
      row('s3', 'org-a', 'niger', '2026-12-02T00:00:00Z')
    ])
    expect(site!.closes.getTime()).toBe(at('2026-12-01T06:00:00Z').getTime() + VERIFY_TOKEN_DAYS * DAY)
  })
})
