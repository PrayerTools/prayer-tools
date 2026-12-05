// Who set a subscription to unsubscribed (the person or the site's team; null
// counts as the person), and the emailed link with which a person restarts
// reminders they stopped themselves.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    ALTER TABLE pt_subscription
      ADD COLUMN unsubscribed_by text CHECK (unsubscribed_by IN ('person', 'staff')),
      ADD COLUMN restart_token_hash text,
      ADD COLUMN restart_sent_at timestamptz
  `.execute(db)
  await sql`CREATE UNIQUE INDEX pt_subscription_restart_uniq ON pt_subscription (restart_token_hash) WHERE restart_token_hash IS NOT NULL`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP INDEX IF EXISTS pt_subscription_restart_uniq`.execute(db)
  await sql`
    ALTER TABLE pt_subscription
      DROP COLUMN restart_sent_at,
      DROP COLUMN restart_token_hash,
      DROP COLUMN unsubscribed_by
  `.execute(db)
}
