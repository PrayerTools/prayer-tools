// Site library images whose description was stored as a JSON string holding
// the description object get the object itself, which the image picker reads.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`UPDATE pt_site_image SET alt = (alt #>> '{}')::jsonb WHERE jsonb_typeof(alt) = 'string'`.execute(db)
}

export async function down(): Promise<void> {}
