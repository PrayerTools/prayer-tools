// The site's campaign for the coming Ramadan (name, address, country,
// progress), which prayer.tools' Ramadan page lists for listed sites.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_directory_entry ADD COLUMN ramadan jsonb`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_directory_entry DROP COLUMN ramadan`.execute(db)
}
