import { afterEach, describe, expect, test } from 'bun:test'
import { keptAddress } from './wp'

function withEnv(hosts: string, standIns = ''): void {
  process.env.PT_LEGACY_SITE_HOSTS = hosts
  process.env.WP_LEGACY_STAND_INS = standIns
}

afterEach(() => {
  delete process.env.PT_LEGACY_SITE_HOSTS
  delete process.env.WP_LEGACY_STAND_INS
})

describe('keptAddress', () => {
  test('no legacy site host keeps nothing', () => {
    withEnv('')
    expect(keptAddress('yemen.pray4movement.org')).toBeNull()
  })

  test('the WordPress domain itself keeps the address', () => {
    withEnv('pray4movement.org')
    expect(keptAddress('Yemen.Pray4Movement.org')).toBe('yemen.pray4movement.org')
    expect(keptAddress('yemen.prayer.tools')).toBeNull()
  })

  test('a host under the WordPress domain stands in for it', () => {
    withEnv('staging.pray4movement.org')
    expect(keptAddress('yemen.pray4movement.org')).toBe('yemen.staging.pray4movement.org')
  })

  test('a named stand-in elsewhere serves the address', () => {
    withEnv('pray4movements.org', 'pray4movement.org=pray4movements.org')
    expect(keptAddress('yemen.pray4movement.org')).toBe('yemen.pray4movements.org')
    expect(keptAddress('yemen.prayer.tools')).toBeNull()
  })

  test('a stand-in that is not a legacy site host is ignored', () => {
    withEnv('', 'pray4movement.org=pray4movements.org')
    expect(keptAddress('yemen.pray4movement.org')).toBeNull()
    withEnv('pray4movements.org')
    expect(keptAddress('yemen.pray4movement.org')).toBeNull()
  })

  test('the network root and bare names keep nothing', () => {
    withEnv('pray4movement.org')
    expect(keptAddress('pray4movement.org')).toBeNull()
    expect(keptAddress('localhost')).toBeNull()
  })
})
