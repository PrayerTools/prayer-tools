import { describe, expect, it } from 'vitest'
import { platformConfig } from '../src/config'

describe('platformConfig', () => {
  it('is read once and shared', () => {
    process.env.PT_SECRET ??= 'test-secret'
    expect(platformConfig()).toBe(platformConfig())
  })
})
