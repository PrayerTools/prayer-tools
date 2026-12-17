// An operator's pause on a site's marketing email: set while paused, cleared
// when lifted.
import type { Kysely } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await db.schema.alterTable('pt_site')
    .addColumn('email_paused_at', 'timestamptz')
    .addColumn('email_paused_by', 'uuid', col => col.references('users.id').onDelete('set null'))
    .execute()
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await db.schema.alterTable('pt_site').dropColumn('email_paused_by').dropColumn('email_paused_at').execute()
}
