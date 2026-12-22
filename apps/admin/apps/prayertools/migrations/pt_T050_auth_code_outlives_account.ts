// An account's codes outlive its deletion, unlinked, until the worker's
// retention sweep removes them: the app's email codes are counted per
// address, and deleting the account that asked must not reset that count.
// A code without an account never works.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_auth_code ALTER COLUMN user_id DROP NOT NULL`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_user_id_fkey`.execute(db)
  await sql`ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL`.execute(db)
}

export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DELETE FROM pt_auth_code WHERE user_id IS NULL`.execute(db)
  await sql`ALTER TABLE pt_auth_code DROP CONSTRAINT pt_auth_code_user_id_fkey`.execute(db)
  await sql`ALTER TABLE pt_auth_code ADD CONSTRAINT pt_auth_code_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE`.execute(db)
  await sql`ALTER TABLE pt_auth_code ALTER COLUMN user_id SET NOT NULL`.execute(db)
}
