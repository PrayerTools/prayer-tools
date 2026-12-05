// A "notify me" request counts for one address: the one its confirmation link
// was mailed to, then the one that confirmed. Requests made before these
// columns take the contact's address at the time of the migration.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_notify_request ADD COLUMN mailed_email text, ADD COLUMN confirmed_email text`.execute(db)
  await sql`
    WITH primary_email AS (
      SELECT DISTINCT ON (cc.record_id) cc.record_id, ch.normalized_value
      FROM crm_contact_channels cc JOIN crm_channels ch ON ch.id = cc.channel_id
      WHERE ch.channel_type = 'email'
      ORDER BY cc.record_id, cc.is_primary DESC, cc.sort_order ASC, cc.id ASC
    )
    UPDATE pt_notify_request n SET
      mailed_email = CASE WHEN n.token_hash IS NOT NULL THEN p.normalized_value END,
      confirmed_email = CASE WHEN n.confirmed_at IS NOT NULL THEN p.normalized_value END
    FROM primary_email p
    WHERE p.record_id = n.contact_id
  `.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_notify_request DROP COLUMN confirmed_email, DROP COLUMN mailed_email`.execute(db)
}
