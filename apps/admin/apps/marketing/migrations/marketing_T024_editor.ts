// The editor an email or template was written in: 'builder' for the
// drag-and-drop builder, null for one document per language.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE marketing_email ADD COLUMN editor text CHECK (editor IN ('builder'))`.execute(db)
  await sql`ALTER TABLE marketing_template ADD COLUMN editor text CHECK (editor IN ('builder'))`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE marketing_template DROP COLUMN editor`.execute(db)
  await sql`ALTER TABLE marketing_email DROP COLUMN editor`.execute(db)
}
