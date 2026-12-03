// Daily prayer stats are summed from prayer sessions when read, not written
// by each ping. `stats_through` is the last day, in the campaign's timezone,
// whose sessions are already summed into pt_stat_daily; later days are
// summed live. Existing campaigns start from yesterday, and today's
// ping-written prayer stats are cleared so today isn't counted twice.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_campaign ADD COLUMN stats_through date`.execute(db)
  await sql`CREATE INDEX pt_prayer_session_campaign_started_idx ON pt_prayer_session (campaign_id, started_at)`.execute(db)
  await sql`
    DELETE FROM pt_stat_daily d USING pt_campaign c
     WHERE d.campaign_id = c.id AND d.metric IN ('prayers', 'prayer_seconds')
       AND d.day = (now() AT TIME ZONE c.timezone)::date
  `.execute(db)
  await sql`UPDATE pt_campaign SET stats_through = (now() AT TIME ZONE timezone)::date - 1`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP INDEX pt_prayer_session_campaign_started_idx`.execute(db)
  await sql`ALTER TABLE pt_campaign DROP COLUMN stats_through`.execute(db)
}
