// Readiness: boot migrations have finished and both database roles answer.
// 503 while migrations run, after they failed, or when a connection fails.
import { sql } from 'kysely'
import { db } from '#core/server/utils/database'
import { migrationsReady } from '#core/server/utils/migration-status'
import { adminDb } from '#tenant/admin-db'

const WAIT_MS = 2000
const TIMED_OUT = Symbol('timed out')

// Rejects with TIMED_OUT when `promise` hasn't settled within `ms`, so the check never hangs.
function within<T>(promise: Promise<T>, ms: number): Promise<T> {
  let timer: ReturnType<typeof setTimeout>
  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => reject(TIMED_OUT), ms)
  })
  return Promise.race([promise, timeout]).finally(() => clearTimeout(timer))
}

export default defineEventHandler(async (event) => {
  setHeader(event, 'cache-control', 'no-store')
  const unavailable = (reason: string) => {
    setResponseStatus(event, 503)
    return { status: 'unavailable', reason }
  }
  try {
    await within(migrationsReady(), WAIT_MS)
  } catch (err) {
    return unavailable(err === TIMED_OUT ? 'migrations_pending' : 'migrations_failed')
  }
  try {
    await within(Promise.all([sql`select 1`.execute(db), sql`select 1`.execute(adminDb)]), WAIT_MS)
  } catch {
    return unavailable('database')
  }
  return { status: 'ok', release: process.env.PT_RELEASE || null }
})
