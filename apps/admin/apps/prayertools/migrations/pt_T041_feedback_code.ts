// The feedback widget on a site signs in as the person signed in there with
// a one-time code the admin app exchanges for the widget's token.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_purpose_check`.execute(db)
  await sql`
    ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_purpose_check
      CHECK (purpose IN ('sign_in', 'handoff', 'email_change', 'email_undo', 'identity_link', 'feedback'))
  `.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DELETE FROM pt_auth_code WHERE purpose = 'feedback'`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_purpose_check`.execute(db)
  await sql`
    ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_purpose_check
      CHECK (purpose IN ('sign_in', 'handoff', 'email_change', 'email_undo', 'identity_link'))
  `.execute(db)
}
