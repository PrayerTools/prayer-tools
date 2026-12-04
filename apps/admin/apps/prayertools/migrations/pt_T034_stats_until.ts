// The boundary between summed and live prayer stats is an instant:
// `stats_until`, the start of the first day not yet summed. A date would move
// with the campaign's timezone when that is edited.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    ALTER TABLE pt_campaign ALTER COLUMN stats_through TYPE timestamptz
      USING ((stats_through + 1)::timestamp AT TIME ZONE timezone)
  `.execute(db)
  await sql`ALTER TABLE pt_campaign RENAME COLUMN stats_through TO stats_until`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_campaign RENAME COLUMN stats_until TO stats_through`.execute(db)
  await sql`
    ALTER TABLE pt_campaign ALTER COLUMN stats_through TYPE date
      USING ((stats_through AT TIME ZONE timezone)::date - 1)
  `.execute(db)
}
