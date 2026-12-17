// Email templates belong to an org: everyone with email access there uses
// them. They replace templates owned by one person and shared by name.
import { type Kysely, sql } from 'kysely'
import { dropShareTable } from '@nuxtinator/core/share-tables'

export async function up(db: Kysely<unknown>): Promise<void> {
  await dropShareTable(db, { table: 'marketing_template_shares', resourceTable: 'marketing_template', ownerColumn: 'owner_user_id' })
  await sql`DROP TABLE marketing_template CASCADE`.execute(db)
  await sql`
    CREATE TABLE marketing_template (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid NOT NULL DEFAULT current_org_id() REFERENCES orgs(id) ON DELETE CASCADE,
      name text NOT NULL,
      versions jsonb NOT NULL DEFAULT '{}'::jsonb,
      source_language text NOT NULL,
      created_by uuid REFERENCES users(id) ON DELETE SET NULL,
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now()
    )
  `.execute(db)
  await sql`CREATE INDEX marketing_template_org_idx ON marketing_template (org_id, name)`.execute(db)
  await sql`ALTER TABLE marketing_template ENABLE ROW LEVEL SECURITY`.execute(db)
  await sql`
    CREATE POLICY tenant_isolation ON marketing_template FOR ALL
      USING       (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
      WITH CHECK  (org_id = nullif(current_setting('app.current_org', true), '')::uuid)
  `.execute(db)
}

export async function down(): Promise<void> {
  throw new Error('Templates owned by one person can\'t be restored.')
}
