// A day of a site's own prayer content can be a draft: the team sees and
// edits it in the admin, intercessors never see it.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_site_entry ADD COLUMN draft boolean NOT NULL DEFAULT false`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DELETE FROM pt_site_entry WHERE draft`.execute(db)
  await sql`ALTER TABLE pt_site_entry DROP COLUMN draft`.execute(db)
}
