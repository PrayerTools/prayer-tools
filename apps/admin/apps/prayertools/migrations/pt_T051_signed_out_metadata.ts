// The app's sign-out lines in the activity log stored their details as a
// jsonb string, not an object (a bare `::jsonb` cast of a stringified
// value). Turns those into the object they hold; safe to run again.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    UPDATE activity_logs SET metadata = (metadata #>> '{}')::jsonb
    WHERE event_type = 'app.signed_out' AND jsonb_typeof(metadata) = 'string'
  `.execute(db)
}

export async function down(): Promise<void> {}
