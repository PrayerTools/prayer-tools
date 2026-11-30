// The country of a campaign's place, as an ISO 3166-1 alpha-2 code, so the
// admin can show which "Birmingham" was picked.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_campaign ADD COLUMN place_country text`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_campaign DROP COLUMN place_country`.execute(db)
}
