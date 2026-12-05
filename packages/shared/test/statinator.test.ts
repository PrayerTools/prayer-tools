import { afterEach, describe, expect, it, vi } from 'vitest'

// The platform config is read once per process, so each case loads the module afresh.
async function geo(trustProxy: boolean, headers: Record<string, string>) {
  vi.resetModules()
  vi.stubEnv('PT_TRUST_PROXY', trustProxy ? 'true' : '')
  const { geoFromHeaders } = await import('../src/statinator')
  return geoFromHeaders(name => headers[name])
}

afterEach(() => { vi.unstubAllEnvs() })

describe('geoFromHeaders', () => {
  it('takes the address the proxy added, never one the visitor wrote', async () => {
    expect(await geo(true, { 'x-forwarded-for': '203.0.113.9, 198.51.100.7' })).toEqual({ ip: '198.51.100.7' })
    expect(await geo(true, { 'cf-connecting-ip': '198.51.100.7', 'x-forwarded-for': '203.0.113.9, 192.0.2.1' })).toEqual({ ip: '198.51.100.7' })
  })

  it('reads no address from headers without a trusted proxy', async () => {
    expect(await geo(false, { 'cf-connecting-ip': '203.0.113.9', 'x-forwarded-for': '203.0.113.9' })).toBeNull()
    expect(await geo(false, { 'cf-connecting-ip': '203.0.113.9', 'cf-ipcountry': 'FR' })).toEqual({ country: 'FR' })
  })
})
