// The address a signup's confirmation link was mailed to. Opening the link
// proves that address only, so verification checks the contact still has it.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_subscription ADD COLUMN verify_email text`.execute(db)
  await sql`
    UPDATE pt_subscription s SET verify_email = (
      SELECT ch.normalized_value
      FROM crm_contact_channels cc JOIN crm_channels ch ON ch.id = cc.channel_id
      WHERE cc.record_id = s.contact_id AND ch.channel_type = 'email'
      ORDER BY cc.is_primary DESC, cc.sort_order ASC LIMIT 1
    )
    WHERE s.verify_token_hash IS NOT NULL
  `.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_subscription DROP COLUMN verify_email`.execute(db)
}
