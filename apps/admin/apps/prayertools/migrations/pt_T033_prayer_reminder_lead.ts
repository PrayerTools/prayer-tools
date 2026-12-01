import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_reminder_sent
    ADD COLUMN slot_key text NOT NULL DEFAULT '',
    DROP CONSTRAINT pt_reminder_sent_pkey,
    ADD PRIMARY KEY (commitment_id, local_date, slot_key)`.execute(db)
  await sql`UPDATE pt_commitment AS c
    SET next_reminder_utc = c.next_reminder_utc - interval '2 hours',
        claimed_at = NULL
    FROM pt_campaign AS k
    WHERE k.id = c.campaign_id AND k.goal = 'coverage'
      AND NOT c.reminder_only AND c.next_reminder_utc IS NOT NULL`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`UPDATE pt_commitment AS c
    SET next_reminder_utc = c.next_reminder_utc + interval '2 hours',
        claimed_at = NULL
    FROM pt_campaign AS k
    WHERE k.id = c.campaign_id AND k.goal = 'coverage'
      AND NOT c.reminder_only AND c.next_reminder_utc IS NOT NULL`.execute(db)
  await sql`DELETE FROM pt_reminder_sent AS later USING pt_reminder_sent AS earlier
    WHERE later.commitment_id = earlier.commitment_id AND later.local_date = earlier.local_date
      AND (later.sent_at, later.slot_key) > (earlier.sent_at, earlier.slot_key)`.execute(db)
  await sql`ALTER TABLE pt_reminder_sent
    DROP CONSTRAINT pt_reminder_sent_pkey,
    DROP COLUMN slot_key,
    ADD PRIMARY KEY (commitment_id, local_date)`.execute(db)
}
