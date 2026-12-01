import { describe, expect, test } from 'bun:test'
import { isHealthPath, within } from '../server/lib/health'

describe('isHealthPath', () => {
  test('matches the two health routes', () => {
    expect(isHealthPath('/_health/live')).toBe(true)
    expect(isHealthPath('/_health/ready')).toBe(true)
  })

  test('matches nothing around them', () => {
    for (const path of ['/_health', '/_health/', '/_health/live/', '/_health/ready/x', '/en/_health/live', '/_health/other', '/']) {
      expect(isHealthPath(path)).toBe(false)
    }
  })
})

describe('within', () => {
  test('passes a result through when it arrives in time', async () => {
    expect(await within(Promise.resolve('ok'), 50)).toBe('ok')
  })

  test('rejects when the wait runs out', async () => {
    await expect(within(new Promise(() => {}), 20)).rejects.toThrow('timed out')
  })

  test('passes a failure through', async () => {
    await expect(within(Promise.reject(new Error('down')), 50)).rejects.toThrow('down')
  })
})
