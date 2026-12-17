// An operator's choice to give a campaign site the full email builder: set
// while on, cleared when off.
import type { Kysely } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await db.schema.alterTable('pt_site').addColumn('email_builder_at', 'timestamptz').execute()
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await db.schema.alterTable('pt_site').dropColumn('email_builder_at').execute()
}
