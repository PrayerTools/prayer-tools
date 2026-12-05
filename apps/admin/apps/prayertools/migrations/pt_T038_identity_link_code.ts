// A Google / Apple sign-in to an account with admin access waits for a link
// emailed to the account. Its code carries the identity to link.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_purpose_check`.execute(db)
  await sql`
    ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_purpose_check
      CHECK (purpose IN ('sign_in', 'handoff', 'email_change', 'email_undo', 'identity_link'))
  `.execute(db)
  await sql`ALTER TABLE pt_auth_code ADD COLUMN provider text, ADD COLUMN subject text`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DELETE FROM pt_auth_code WHERE purpose = 'identity_link'`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP COLUMN subject, DROP COLUMN provider`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_purpose_check`.execute(db)
  await sql`
    ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_purpose_check
      CHECK (purpose IN ('sign_in', 'handoff', 'email_change', 'email_undo'))
  `.execute(db)
}
