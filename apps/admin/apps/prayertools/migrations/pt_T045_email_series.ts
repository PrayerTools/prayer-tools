// Email series (packages/shared/src/email/series.ts). An enrollment is one
// person on one series, held by the org that sends it: the site for
// intercessors, the staff org for champions. A sent row records each series
// email a person got, which is how an email already received is skipped.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    CREATE TABLE pt_series_enrollment (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      series text NOT NULL,
      user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      subscription_id uuid REFERENCES pt_subscription(id) ON DELETE CASCADE,
      contact_id uuid REFERENCES records_entries(id) ON DELETE CASCADE,
      campaign_org_id uuid NOT NULL REFERENCES orgs(id) ON DELETE CASCADE,
      campaign_id uuid NOT NULL,
      period text NOT NULL DEFAULT '',
      joined_on date NOT NULL,
      timezone text NOT NULL,
      position smallint NOT NULL DEFAULT 0,
      next_at timestamptz,
      last_sent_on date,
      claimed_at timestamptz,
      stopped_at timestamptz,
      stop_reason text,
      finished_at timestamptz,
      created_at timestamptz NOT NULL DEFAULT now(),
      UNIQUE (org_id, user_id, series, period)
    )
  `.execute(db)
  await sql`CREATE INDEX pt_series_enrollment_due_idx ON pt_series_enrollment (next_at) WHERE next_at IS NOT NULL`.execute(db)
  await sql`CREATE INDEX pt_series_enrollment_user_idx ON pt_series_enrollment (user_id)`.execute(db)
  await sql`CREATE INDEX pt_series_enrollment_campaign_idx ON pt_series_enrollment (campaign_org_id, campaign_id)`.execute(db)
  await sql`
    CREATE TABLE pt_series_sent (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      enrollment_id uuid NOT NULL REFERENCES pt_series_enrollment(id) ON DELETE CASCADE,
      user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      email_id text NOT NULL,
      period text NOT NULL DEFAULT '',
      sent_at timestamptz NOT NULL DEFAULT now(),
      UNIQUE (org_id, user_id, email_id, period)
    )
  `.execute(db)
  await sql`CREATE INDEX pt_series_sent_user_idx ON pt_series_sent (user_id, sent_at DESC)`.execute(db)
  await sql`CREATE INDEX pt_series_sent_enrollment_idx ON pt_series_sent (enrollment_id)`.execute(db)
  for (const table of ['pt_series_enrollment', 'pt_series_sent']) {
    await sql`ALTER TABLE ${sql.table(table)} ENABLE ROW LEVEL SECURITY`.execute(db)
    await sql`
      CREATE POLICY tenant_isolation ON ${sql.table(table)} FOR ALL
        USING       (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
        WITH CHECK  (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
    `.execute(db)
  }
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP TABLE IF EXISTS pt_series_sent`.execute(db)
  await sql`DROP TABLE IF EXISTS pt_series_enrollment`.execute(db)
}
