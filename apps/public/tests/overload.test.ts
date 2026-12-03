import { describe, expect, test } from 'bun:test'
import { createInFlight } from '../server/lib/overload'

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
