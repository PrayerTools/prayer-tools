// Who reported a site from the app, so operators can reply: the account or
// phone it came from, and the address given. Also when a phone last signed
// in, which changing the account's address needs to be recent.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_site_report
    ADD COLUMN user_id uuid REFERENCES users(id) ON DELETE SET NULL,
    ADD COLUMN reporter_email text`.execute(db)
  await sql`CREATE INDEX pt_site_report_user_idx ON pt_site_report (user_id) WHERE user_id IS NOT NULL`.execute(db)
  await sql`ALTER TABLE pt_user_device ADD COLUMN signed_in_at timestamptz`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_user_device DROP COLUMN signed_in_at`.execute(db)
  await sql`DROP INDEX IF EXISTS pt_site_report_user_idx`.execute(db)
  await sql`ALTER TABLE pt_site_report DROP COLUMN user_id, DROP COLUMN reporter_email`.execute(db)
}
