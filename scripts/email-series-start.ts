// Starts everyone already signed up for one Ramadan's campaigns on the Ramadan
// email series, for the switch away from the Brevo drips: intercessors with
// a confirmed email and a prayer time in the campaign, and each campaign's
// site owner (through the worker's email_series_champion job). The series
// counts from today, so people catch up one email a day. Without --apply it
// only counts.
//
// Usage: DATABASE_URL=… APP_DATABASE_URL=… bun run scripts/email-series-start.ts [--year 2027] [--apply]
// Safe to run again: someone already on the year's series is left as they are.
import { parseArgs } from 'node:util'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { enqueue } from '@prayertools/shared/jobs'
import { seriesOfCampaign, startIntercessorSeries } from '@prayertools/shared/email/series-enroll'

const { values: args } = parseArgs({ options: { apply: { type: 'boolean' }, year: { type: 'string', default: '2027' } } })
for (const name of ['DATABASE_URL', 'APP_DATABASE_URL']) if (!process.env[name]) throw new Error(`${name} is required`)
const db = createDb(process.env.DATABASE_URL!)
// Enrollments are written on the RLS role, inside each site.
const app = createDb(process.env.APP_DATABASE_URL!)

const campaigns = (await db.selectFrom('pt_campaign')
  .select(['id', 'org_id', 'name', 'template_key', 'start_date', 'end_date', 'timezone'])
  .where('template_key', '=', 'ramadan')
  .execute())
  .filter(c => seriesOfCampaign('intercessor', c).period === args.year)

let intercessors = 0
let started = 0
let failed = 0
for (const c of campaigns) {
  const subs = (await sql<{ id: string, user_id: string | null, timezone: string }>`
    SELECT DISTINCT s.id, s.user_id, s.timezone FROM pt_subscription s
    JOIN pt_commitment k ON k.subscription_id = s.id AND k.campaign_id = ${c.id} AND k.left_at IS NULL
    WHERE s.org_id = ${c.org_id} AND s.status = 'active' AND s.delivery = 'email'
      AND s.verified_at IS NOT NULL AND s.anonymized_at IS NULL AND s.user_id IS NOT NULL
  `.execute(db)).rows
  intercessors += subs.length
  console.log(`${c.name} (${c.org_id}): ${subs.length} intercessors`)
  if (!args.apply) continue
  try {
    await withOrg(app, c.org_id, async (tx) => {
      for (const sub of subs) if (await startIntercessorSeries(tx, c.org_id, sub, c)) started++
      await enqueue(tx, 'email_series_champion', { orgId: c.org_id, campaignId: c.id, creatorId: null }, { orgId: c.org_id })
    })
  } catch (err) {
    failed++
    console.error(`FAILED ${c.name} (${c.org_id}): ${err instanceof Error ? err.message : String(err)}`)
  }
}

console.log(`Ramadan ${args.year}: ${campaigns.length} campaigns, ${intercessors} intercessors`)
if (args.apply) console.log(`Started ${started} intercessors and queued ${campaigns.length - failed} champion jobs${failed ? `; ${failed} campaigns failed` : ''}`)
else console.log('Dry run: add --apply to start them.')
await db.destroy()
await app.destroy()
