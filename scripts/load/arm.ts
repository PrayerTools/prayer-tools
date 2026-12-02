// Makes reminders on the load-test sites fall due in one burst: due between
// --in and --in + --spread minutes from now. --count arms that many, picked at
// random; the default is all of them. Clears their earlier sends, which would
// otherwise mark the day as already sent.
// Usage: DATABASE_URL=… bun run scripts/load/arm.ts [--prefix load] [--in 2] [--spread 5] [--count 30000]
import { parseArgs } from 'node:util'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'

const { values: args } = parseArgs({
  options: {
    prefix: { type: 'string', default: 'load' },
    in: { type: 'string', default: '2' },
    spread: { type: 'string', default: '5' },
    count: { type: 'string' }
  }
})
const url = process.env.DATABASE_URL
if (!url) throw new Error('DATABASE_URL is required')
const db = createDb(url)
const pattern = `${args.prefix}-%`
const count = args.count ? Number(args.count) : null

const cleared = await sql`
  DELETE FROM pt_reminder_sent r USING pt_commitment c, orgs o
  WHERE r.commitment_id = c.id AND c.org_id = o.id AND o.slug LIKE ${pattern}
`.execute(db)
const armed = await sql`
  UPDATE pt_commitment c
  SET next_reminder_utc = date_trunc('second', now() + make_interval(mins => ${Number(args.in)}) + random() * make_interval(mins => ${Number(args.spread)})),
      claimed_at = NULL
  WHERE c.id IN (
    SELECT c2.id FROM pt_commitment c2 JOIN orgs o ON o.id = c2.org_id
    WHERE o.slug LIKE ${pattern} AND c2.left_at IS NULL AND NOT c2.paused
    ${count === null ? sql`` : sql`ORDER BY random() LIMIT ${count}`}
  )
`.execute(db)
console.log(`armed ${armed.numAffectedRows} reminders, due in ${args.in}–${Number(args.in) + Number(args.spread)} min (cleared ${cleared.numAffectedRows} earlier sends)`)
// db.destroy() can hang after the work is done under Bun 1.4.5.
process.exit(0)
