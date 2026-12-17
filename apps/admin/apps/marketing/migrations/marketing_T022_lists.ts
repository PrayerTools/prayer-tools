// Saved lists (rules emailed under a consent purpose), the lists an email
// builds for itself, and the copy of every list an email used once it started.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    CREATE TABLE marketing_list (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      name text NOT NULL,
      purpose text NOT NULL,
      rules jsonb NOT NULL,
      created_by uuid REFERENCES users(id) ON DELETE SET NULL,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now()
    )
  `.execute(db)
  await sql`CREATE INDEX marketing_list_org_idx ON marketing_list (org_id, name)`.execute(db)
  await sql`ALTER TABLE marketing_list ENABLE ROW LEVEL SECURITY`.execute(db)
  await sql`
    CREATE POLICY tenant_isolation ON marketing_list FOR ALL
      USING       (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
      WITH CHECK  (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
  `.execute(db)

  await sql`ALTER TABLE marketing_email ADD COLUMN lists jsonb NOT NULL DEFAULT '[]'::jsonb`.execute(db)
  await sql`ALTER TABLE marketing_email ADD COLUMN list_snapshot jsonb`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE marketing_email DROP COLUMN list_snapshot`.execute(db)
  await sql`ALTER TABLE marketing_email DROP COLUMN lists`.execute(db)
  await sql`DROP TABLE marketing_list`.execute(db)
}
