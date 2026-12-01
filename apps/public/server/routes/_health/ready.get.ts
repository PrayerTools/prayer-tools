// Readiness: the database answers on the app role. 503 otherwise.
import { sql } from 'kysely'
import { within } from '../../lib/health'
import { useDb } from '../../utils/db'

const WAIT_MS = 2000

export default defineEventHandler(async (event) => {
  setHeader(event, 'cache-control', 'no-store')
  try {
    await within(sql`select 1`.execute(useDb()), WAIT_MS)
  } catch {
    setResponseStatus(event, 503)
    return { status: 'unavailable', reason: 'database' }
  }
  return { status: 'ok', release: process.env.PT_RELEASE || null }
})
