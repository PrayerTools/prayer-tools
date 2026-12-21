// Series enrollments are found by subscription (stop links, unsubscribes) and
// by contact. The emails a person got outlive their enrollment, since they are
// how an email already received is never sent again; deleting a contact
// leaves the enrollment, which belongs to the account.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`CREATE INDEX pt_series_enrollment_subscription_idx ON pt_series_enrollment (subscription_id) WHERE subscription_id IS NOT NULL`.execute(db)
  await sql`CREATE INDEX pt_series_enrollment_contact_idx ON pt_series_enrollment (contact_id) WHERE contact_id IS NOT NULL`.execute(db)
  await sql`
    ALTER TABLE pt_series_enrollment
      DROP CONSTRAINT pt_series_enrollment_contact_id_fkey,
      ADD CONSTRAINT pt_series_enrollment_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES records_entries(id) ON DELETE SET NULL
  `.execute(db)
  await sql`
    ALTER TABLE pt_series_sent
      ALTER COLUMN enrollment_id DROP NOT NULL,
      DROP CONSTRAINT pt_series_sent_enrollment_id_fkey,
      ADD CONSTRAINT pt_series_sent_enrollment_id_fkey FOREIGN KEY (enrollment_id) REFERENCES pt_series_enrollment(id) ON DELETE SET NULL
  `.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DELETE FROM pt_series_sent WHERE enrollment_id IS NULL`.execute(db)
  await sql`
    ALTER TABLE pt_series_sent
      ALTER COLUMN enrollment_id SET NOT NULL,
      DROP CONSTRAINT pt_series_sent_enrollment_id_fkey,
      ADD CONSTRAINT pt_series_sent_enrollment_id_fkey FOREIGN KEY (enrollment_id) REFERENCES pt_series_enrollment(id) ON DELETE CASCADE
  `.execute(db)
  await sql`
    ALTER TABLE pt_series_enrollment
      DROP CONSTRAINT pt_series_enrollment_contact_id_fkey,
      ADD CONSTRAINT pt_series_enrollment_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES records_entries(id) ON DELETE CASCADE
  `.execute(db)
  await sql`DROP INDEX IF EXISTS pt_series_enrollment_contact_idx`.execute(db)
  await sql`DROP INDEX IF EXISTS pt_series_enrollment_subscription_idx`.execute(db)
}
