// Seeds synthetic load-test sites: each has a published 30-day campaign that
// started five days ago, and verified email subscribers signed up through
// createWebSignup, so the rows are the ones a real signup writes. Writes the
// sites' hosts and campaign ids to the targets file the k6 script reads.
// Re-running tops each site up to the requested number of people.
// Usage: DATABASE_URL=… APP_DATABASE_URL=… PT_SITE_BASE_HOST=… bun run scripts/load/seed.ts
//          [--sites 50] [--people 100000] [--prefix load] [--concurrency 4] [--out scripts/load/targets.json]
import { parseArgs } from 'node:util'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { ensureSystemUser } from '@prayertools/shared/crm'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { entryNumber } from '@prayertools/shared/schedule'
import { createWebSignup, type CampaignRow } from '@prayertools/shared/subscriptions'
import { textDoc } from '@prayertools/shared/tiptap'
import { makeText } from '@prayertools/shared/translatable'
import { jsonb } from '@prayertools/shared/db/json'
import { enableSiteApps } from '@prayertools/shared/site'

const { values: args } = parseArgs({
  options: {
    sites: { type: 'string', default: '50' },
    people: { type: 'string', default: '100000' },
    prefix: { type: 'string', default: 'load' },
    concurrency: { type: 'string', default: '4' },
    out: { type: 'string', default: 'scripts/load/targets.json' }
  }
})
const url = process.env.DATABASE_URL
const appUrl = process.env.APP_DATABASE_URL
const baseHost = process.env.PT_SITE_BASE_HOST
if (!url || !appUrl || !baseHost) throw new Error('DATABASE_URL, APP_DATABASE_URL and PT_SITE_BASE_HOST are required')
const siteCount = Number(args.sites)
const people = Number(args.people)
const concurrency = Number(args.concurrency)
const prefix = args.prefix!

const db = createDb(url)
// Signups run on the RLS role, as they do in the public server.
const app = createDb(appUrl)
await ensureSystemUser(db)

const TIMEZONES = ['Asia/Riyadh', 'Africa/Cairo', 'Europe/Paris', 'America/New_York', 'Asia/Jakarta', 'Asia/Karachi']
const TIMES = ['04:30', '05:00', '05:15', '05:30', '06:00', '12:30', '19:00', '21:00']
const BATCH = 25

async function library(): Promise<string> {
  const title = `Load test 30 days (${prefix})`
  const existing = await db.selectFrom('pt_library').select('id').where('title', '=', title).executeTakeFirst()
  if (existing) return existing.id
  const lib = await db.insertInto('pt_library').values({
    owner_user_id: null, title, description: 'Synthetic content for load tests.', cadence: 'daily', entry_count: 30,
    languages: sql`'{en}'::text[]`, source_language: 'en', topics: sql`'{}'::text[]`, template_keys: sql`'{ramadan}'::text[]`,
    license: 'own', credit: 'Load test', visibility: 'published', published_version: 1, published_at: new Date()
  }).returning('id').executeTakeFirstOrThrow()
  await db.insertInto('pt_library_entry').values(Array.from({ length: 30 }, (_, i) => {
    const doc = textDoc(`Day ${i + 1}: pray for {place}\n\nToday we pray that the people of {place} would know God's love.`)
    return { library_id: lib.id, day: i + 1, language: 'en', draft: jsonb(doc), published: jsonb(doc), published_version: 1 }
  })).execute()
  return lib.id
}

interface Target { host: string, slug: string, orgId: string, campaignId: string, day: number }

async function site(n: number, libraryId: string): Promise<{ target: Target, campaign: CampaignRow }> {
  const slug = `${prefix}-${String(n).padStart(3, '0')}`
  let org = await db.selectFrom('orgs').select('id').where('slug', '=', slug).executeTakeFirst()
  if (!org) {
    org = await db.insertInto('orgs').values({ slug, name: `Load test ${n}`, created_at: new Date(), updated_at: new Date() }).returning('id').executeTakeFirstOrThrow()
    await enableSiteApps(db, org.id)
    const tz = 'UTC'
    const start = addDays(todayIn(tz), -5)
    await withOrg(db, org.id, async (tx) => {
      await tx.insertInto('pt_site').values({
        org_id: org!.id, status: 'published', languages: sql`'{en}'::text[]`, default_language: 'en', timezone: tz,
        branding: jsonb({ color: '#2f6f5e' }), published_at: new Date()
      }).execute()
      const campaign = await tx.insertInto('pt_campaign').values({
        slug: 'ramadan', name: `Ramadan load ${n}`, template_key: 'ramadan',
        start_mode: 'date', start_date: start, end_mode: 'date', end_date: addDays(start, 29),
        goal: 'people', cadence: 'daily', timezone: tz, goal_target: 1000,
        place_name: `Place ${n}`, latitude: 24.7, longitude: 46.7,
        description: jsonb(makeText('en', 'Synthetic load-test campaign.')), published_at: new Date(),
        landing: jsonb({ subtitle: makeText('en', 'Synthetic load-test campaign.') })
      }).returning('id').executeTakeFirstOrThrow()
      const sl = await tx.insertInto('pt_site_library').values({ library_id: libraryId, title: 'Load test 30 days', cadence: 'daily' }).returning('id').executeTakeFirstOrThrow()
      await tx.insertInto('pt_campaign_library').values({ campaign_id: campaign.id, site_library_id: sl.id, position: 0 }).execute()
    })
  }
  // DATABASE_URL bypasses row-level security, so reads name the site explicitly.
  const campaign = await db.selectFrom('pt_campaign').selectAll().where('org_id', '=', org.id).where('slug', '=', 'ramadan').executeTakeFirstOrThrow()
  const day = entryNumber(campaign.start_date as unknown as string, 'daily', todayIn(campaign.timezone))
  return { target: { host: `${slug}.${baseHost}`, slug, orgId: org.id, campaignId: campaign.id, day }, campaign }
}

async function signups(target: Target, campaign: CampaignRow, from: number, to: number): Promise<number> {
  await withOrg(app, target.orgId, async (tx) => {
    for (let i = from; i < to; i++) {
      const timezone = TIMEZONES[i % TIMEZONES.length]!
      await createWebSignup(tx, {
        campaign,
        email: `${target.slug}-${i}@loadtest.example.com`,
        name: `Load ${i}`,
        language: 'en',
        timezone,
        commitments: [{ kind: 'recurring', frequency: 'daily', time: TIMES[(i * 7) % TIMES.length]!, duration_min: 15 }],
        consents: {},
        preVerified: true,
        capture: { surface: 'load_seed', source: target.host, ip: null, userAgent: null }
      })
    }
  })
  return to - from
}

const libraryId = await library()
const targets: Target[] = []
const siteJobs: (() => Promise<number>)[][] = []
const perSite = Math.ceil(people / siteCount)
let toAdd = 0
for (let n = 1; n <= siteCount; n++) {
  const { target, campaign } = await site(n, libraryId)
  targets.push(target)
  const have = Number((await db.selectFrom('pt_subscription').select(eb => eb.fn.countAll().as('n')).where('org_id', '=', target.orgId).executeTakeFirstOrThrow()).n)
  toAdd += Math.max(0, perSite - have)
  const own: (() => Promise<number>)[] = []
  for (let i = have; i < perSite; i += BATCH) own.push(() => signups(target, campaign, i, Math.min(i + BATCH, perSite)))
  siteJobs.push(own)
}
// Round-robin across sites: signups on one campaign wait on its stats row lock.
const jobs: (() => Promise<number>)[] = []
for (let k = 0; siteJobs.some(s => k < s.length); k++) for (const s of siteJobs) if (k < s.length) jobs.push(s[k]!)
await Bun.write(args.out!, JSON.stringify(targets, null, 2))
console.log(`${targets.length} sites, ${toAdd} people to add, targets in ${args.out}`)

const started = Date.now()
let done = 0
let added = 0
let next = 0
await Promise.all(Array.from({ length: concurrency }, async () => {
  while (next < jobs.length) {
    const job = jobs[next++]!
    const n = await job()
    added += n
    done++
    if (done % 40 === 0 || done === jobs.length) {
      const rate = added / ((Date.now() - started) / 1000)
      console.log(`${added} people, ${rate.toFixed(0)}/s`)
    }
  }
}))
// db.destroy() can hang after the work is done under Bun 1.4.5.
process.exit(0)
