// Clicks on links in sent email, one row per click, kept for a limited time
// (the host's retention sweep deletes old rows).
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    CREATE TABLE marketing_click (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      email_id uuid NOT NULL REFERENCES marketing_email(id) ON DELETE CASCADE,
      delivery_id uuid NOT NULL REFERENCES marketing_delivery(id) ON DELETE CASCADE,
      link_index integer NOT NULL,
      url text NOT NULL,
      clicked_at timestamptz NOT NULL DEFAULT now()
    )
  `.execute(db)
  await sql`CREATE INDEX marketing_click_email_idx ON marketing_click (email_id, link_index)`.execute(db)
  await sql`CREATE INDEX marketing_click_time_idx ON marketing_click (clicked_at)`.execute(db)
  await sql`ALTER TABLE marketing_click ENABLE ROW LEVEL SECURITY`.execute(db)
  await sql`
    CREATE POLICY tenant_isolation ON marketing_click FOR ALL
      USING       (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
      WITH CHECK  (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
  `.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP TABLE marketing_click`.execute(db)
}
