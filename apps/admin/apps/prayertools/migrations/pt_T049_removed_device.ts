// Phones removed because their account's owner deleted it: each one's
// credential, hashed, so the phone is told its account was deleted (and
// clears itself) instead of registering again and sending everything back.
// Kept a year (the worker's retention sweep).
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`
    CREATE TABLE pt_removed_device (
      credential_hash text PRIMARY KEY,
      removed_at timestamptz NOT NULL DEFAULT now()
    )
  `.execute(db)
  await sql`CREATE INDEX pt_removed_device_removed_idx ON pt_removed_device (removed_at)`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP TABLE pt_removed_device`.execute(db)
}
