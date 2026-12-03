// Requests in progress in this process, so past a limit new ones are turned
// away at once instead of waiting in an unbounded queue.
export const DEFAULT_MAX_IN_FLIGHT = 100

export interface InFlight {
  // A slot's release, safe to call more than once; null when full.
  acquire(): (() => void) | null
  readonly current: number
}

export function createInFlight(max: number): InFlight {
  let current = 0
  return {
    acquire() {
      if (current >= max) return null
      current++
      let released = false
      return () => {
        if (released) return
        released = true
        current--
      }
    },
    get current() {
      return current
    }
  }
}
