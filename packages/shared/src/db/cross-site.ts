// Reads across every site, for the staff org's list conditions: a read-only
// transaction on the BYPASSRLS connection each process registers at start
// (the admin app and the worker). Callers return account ids, never site data.
import { sql, type Kysely, type Transaction } from 'kysely'
import type { DB } from './schema'

let crossSiteDb: Kysely<DB> | null = null

export function registerCrossSiteDb(db: Kysely<DB>): void {
  crossSiteDb = db
}

export async function readAcrossSites<T>(fn: (trx: Transaction<DB>) => Promise<T>): Promise<T> {
  if (!crossSiteDb) throw new Error('No cross-site connection is registered.')
  return await crossSiteDb.transaction().execute(async (trx) => {
    await sql`SET TRANSACTION READ ONLY`.execute(trx)
    return await fn(trx)
  })
}
