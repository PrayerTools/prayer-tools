// Tags every site admin as a champion in the staff org's CRM and opts them
// into updates for champions, as creating a site does, so the imported
// WordPress champions are in the Champions audience. Champions tagged before
// the opt-in was recorded get it too. Without --apply it only counts.
//
// Usage: DATABASE_URL=… APP_DATABASE_URL=… bun run scripts/wp-import/champions.ts [--apply]
// Safe to run again: addresses that already hold a choice keep it.
import { parseArgs } from 'node:util'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { CHAMPION_TAG, PURPOSE_CHAMPION_UPDATES } from '@prayertools/shared/crm'
import { optInChampion, tagChampion } from '@prayertools/shared/accounts'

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

// Email channels of tagged champions with no choice about updates for champions.
const unchosen = async () => (await sql<{ channel_id: string }>`
  SELECT DISTINCT cc.channel_id FROM records_field_entries t
  JOIN records_entries r ON r.id = t.record_id
  JOIN crm_contact_channels cc ON cc.record_id = r.id
  JOIN crm_channels ch ON ch.id = cc.channel_id AND ch.channel_type = 'email'
  WHERE r.org_id = ${staff.id} AND r.closed_at IS NULL AND t.field_key = 'tags' AND t.normalized_value = ${CHAMPION_TAG}
    AND NOT EXISTS (SELECT 1 FROM crm_channel_consents k WHERE k.channel_id = ch.id AND k.purpose = ${PURPOSE_CHAMPION_UPDATES})
`.execute(db)).rows.map(r => r.channel_id)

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
  const channels = await unchosen()
  let optedIn = 0
  for (const id of channels) {
    try {
      if (await withOrg(app, staff.id, tx => optInChampion(tx, id, 'champion opt-in backfill'))) optedIn++
    } catch (err) {
      failed++
      console.error(`FAILED channel ${id}: ${err instanceof Error ? err.message : String(err)}`)
    }
  }
  console.log(`Opted in ${optedIn} champion address${optedIn === 1 ? '' : 'es'}`)
} else {
  console.log(`${(await unchosen()).length} tagged champion addresses with no choice about updates for champions, to opt in`)
  console.log('Nothing was written; pass --apply to tag and opt them in.')
}
await db.destroy()
await app.destroy()
process.exit(failed ? 1 : 0)
