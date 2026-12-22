// The app's "Notify me when this campaign runs again": the account's request,
// answered once by a push when the next run in the campaign's series is
// published (pt_notify_request holds the email requests). Also the six-digit
// codes the app confirms an email address with, and how many wrong ones were
// tried.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    CREATE TABLE pt_app_notify_request (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      campaign_id uuid NOT NULL REFERENCES pt_campaign(id) ON DELETE CASCADE,
      language text NOT NULL,
      created_at timestamptz NOT NULL DEFAULT now(),
      notified_at timestamptz,
      notified_campaign_id uuid REFERENCES pt_campaign(id) ON DELETE SET NULL
    )
  `.execute(db)
  await sql`CREATE UNIQUE INDEX pt_app_notify_request_waiting_idx ON pt_app_notify_request (user_id, campaign_id) WHERE notified_at IS NULL`.execute(db)
  await sql`CREATE INDEX pt_app_notify_request_due_idx ON pt_app_notify_request (org_id, campaign_id) WHERE notified_at IS NULL`.execute(db)
  await sql`ALTER TABLE pt_app_notify_request ENABLE ROW LEVEL SECURITY`.execute(db)
  await sql`
    CREATE POLICY tenant_isolation ON pt_app_notify_request FOR ALL
      USING       (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
      WITH CHECK  (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
  `.execute(db)
  // Signing in and deleting an account find the person's requests across sites.
  await sql`
    CREATE POLICY person_read ON pt_app_notify_request FOR SELECT
      USING (user_id = current_intercessor_id())
  `.execute(db)

  await sql`ALTER TABLE pt_auth_code ADD COLUMN attempts int NOT NULL DEFAULT 0`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_purpose_check`.execute(db)
  await sql`
    ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_purpose_check
      CHECK (purpose IN ('sign_in', 'handoff', 'email_change', 'email_undo', 'identity_link', 'feedback', 'app_email'))
  `.execute(db)
  await sql`CREATE INDEX pt_auth_code_app_email_idx ON pt_auth_code (email, created_at) WHERE purpose = 'app_email'`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DELETE FROM pt_auth_code WHERE purpose = 'app_email'`.execute(db)
  await sql`DROP INDEX IF EXISTS pt_auth_code_app_email_idx`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_purpose_check`.execute(db)
  await sql`
    ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_purpose_check
      CHECK (purpose IN ('sign_in', 'handoff', 'email_change', 'email_undo', 'identity_link', 'feedback'))
  `.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP COLUMN attempts`.execute(db)
  await sql`DROP TABLE IF EXISTS pt_app_notify_request`.execute(db)
}
