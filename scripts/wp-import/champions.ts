// Tags every site admin as a champion in the staff org's CRM, as creating a
// site does, so the imported WordPress champions are in the Champions audience.
// Without --apply it only counts.
//
// Usage: DATABASE_URL=… APP_DATABASE_URL=… bun run scripts/wp-import/champions.ts [--apply]
// Safe to run again: champions already tagged are left as they are.
import { parseArgs } from 'node:util'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { CHAMPION_TAG } from '@prayertools/shared/crm'
import { tagChampion } from '@prayertools/shared/accounts'

const { values: args } = parseArgs({ options: { apply: { type: 'boolean' } } })
for (const name of ['DATABASE_URL', 'APP_DATABASE_URL']) if (!process.env[name]) throw new Error(`${name} is required`)
const db = createDb(process.env.DATABASE_URL!)
// Staff-org rows are written on the RLS role, inside the staff org.
const app = createDb(process.env.APP_DATABASE_URL!)

const staff = await db.selectFrom('orgs').select('id').where('slug', '=', 'staff').executeTakeFirst()
if (!staff) throw new Error('No staff org')

const admins = (await sql<{ id: string, email: string, display_name: string, verified: boolean, avatar: string, language: string | null, tagged: boolean }>`
  SELECT DISTINCT u.id, u.email, u.display_name, u.verified, u.avatar, u.language, EXISTS (
    SELECT 1 FROM records_entries r
    JOIN records_field_entries t ON t.record_id = r.id AND t.field_key = 'tags' AND t.normalized_value = ${CHAMPION_TAG}
    WHERE r.org_id = ${staff.id} AND r.user_id = u.id AND r.closed_at IS NULL
  ) AS tagged
  FROM memberships m
  JOIN pt_site s ON s.org_id = m.org_id
  JOIN users u ON u.id = m.user_id
  WHERE 'admin' = ANY(m.roles) AND u.email IS NOT NULL AND u.email <> ''
`.execute(db)).rows

const todo = admins.filter(a => !a.tagged)
const unverified = todo.filter(a => !a.verified).length
console.log(`${admins.length} site admins, ${admins.length - todo.length} already champions, ${todo.length} to tag${unverified ? ` (${unverified} with an unverified address, left out of the audience until verified)` : ''}`)

let failed = 0
if (args.apply) {
  for (const a of todo) {
    try {
      await withOrg(app, staff.id, tx => tagChampion(tx, a, 'wordpress import'))
    } catch (err) {
      failed++
      console.error(`FAILED ${a.email}: ${err instanceof Error ? err.message : String(err)}`)
    }
  }
  console.log(`Tagged ${todo.length - failed}${failed ? `; ${failed} failed` : ''}`)
} else {
  console.log('Nothing was written; pass --apply to tag them.')
}
await db.destroy()
await app.destroy()
process.exit(failed ? 1 : 0)
