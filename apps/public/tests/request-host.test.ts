import { beforeAll, describe, expect, test } from 'bun:test'
import type { H3Event } from 'h3'
import { getRequestHeader } from 'h3'

// Nitro provides h3's helpers as globals; the test supplies the one these functions use.
Object.assign(globalThis, { getRequestHeader })

function request(headers: Record<string, string>): H3Event {
  return { node: { req: { headers } } } as unknown as H3Event
}

let requestHost: typeof import('../server/utils/request').requestHost
let requestScheme: typeof import('../server/utils/request').requestScheme

beforeAll(async () => {
  process.env.PT_SECRET ??= 'test-secret'
  process.env.PT_SITE_BASE_HOST = 'prayer.tools'
  process.env.PT_TRUST_PROXY = 'true'
  ;({ requestHost, requestScheme } = await import('../server/utils/request'))
})

describe('requestHost', () => {
  test('is the request\'s own Host, lowercased', () => {
    expect(requestHost(request({ host: 'Pray-France.Prayer.Tools' }))).toBe('pray-france.prayer.tools')
    expect(requestHost(request({ host: 'demo.localhost:3480' }))).toBe('demo.localhost:3480')
  })

  test('ignores X-Forwarded-Host even behind a trusted proxy', () => {
    expect(requestHost(request({ 'host': 'pray-france.prayer.tools', 'x-forwarded-host': 'other-site.prayer.tools' }))).toBe('pray-france.prayer.tools')
  })

  test('is empty without a Host', () => {
    expect(requestHost(request({ 'x-forwarded-host': 'other-site.prayer.tools' }))).toBe('')
  })
})

describe('requestScheme', () => {
  test('still follows the proxy\'s X-Forwarded-Proto', () => {
    expect(requestScheme(request({ 'host': 'pray-france.prayer.tools', 'x-forwarded-proto': 'http' }))).toBe('http')
    expect(requestScheme(request({ host: 'pray-france.prayer.tools' }))).toBe('https')
  })
})
