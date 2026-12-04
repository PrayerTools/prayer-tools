// Queues the "please confirm your email address" email for signups the import
// brought across unconfirmed: each gets a confirmation link in its language,
// from its site. Run once, after the cutover import is accepted. Prints a line
// per site; without --send it only counts and queues nothing.
//
// Usage: DATABASE_URL=… APP_DATABASE_URL=… PT_SITE_BASE_HOST=… bun run scripts/wp-import/confirmations.ts
//   [--sites yemen,niger]   only these sites, by slug
//   [--send]                queue the emails (needs MAIL_OUTBOX_PUBLIC_KEY and PT_SECRET, as the public server has them)
// A subscription is emailed once, so --send can be run again for what is left.
// The worker and the admin app send the queue, and one of them must be
// running: a confirmation not sent within the hour expires. The window to
// confirm counts from the import.
import { parseArgs } from 'node:util'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { createPtMail, providePtMail } from '@prayertools/shared/email/mail'
import { loadSiteMailContext } from '@prayertools/shared/email/templates'
import { bySite, findPending, missingEnv, parseSites, queueConfirmation } from './pending'

const { values: args } = parseArgs({ options: { sites: { type: 'string' }, send: { type: 'boolean' } } })
const send = !!args.send
const missing = missingEnv(process.env, send)
if (missing.length) throw new Error(`${missing.join(', ')} ${missing.length > 1 ? 'are' : 'is'} required${send ? ' (--send needs MAIL_OUTBOX_PUBLIC_KEY and PT_SECRET, as the public server has them)' : ''}`)
const db = createDb(process.env.DATABASE_URL!)
// Each site's rows are written on the RLS role, inside that site's org.
const app = createDb(process.env.APP_DATABASE_URL!)
const now = new Date()

const slugs = parseSites(args.sites)
if (slugs) {
  const known = new Set((await db.selectFrom('orgs').select('slug').where('slug', 'in', slugs).execute()).map(o => o.slug))
  const unknown = slugs.filter(s => !known.has(s))
  if (unknown.length) throw new Error(`No such site: ${unknown.join(', ')}`)
}
// Confirmation emails go to the mail outbox for the worker to send, as from the public server.
if (send) {
  const mail = createPtMail({ db, outboxPublicKey: process.env.MAIL_OUTBOX_PUBLIC_KEY })
  providePtMail(async () => mail)
}

const sites = bySite(await findPending(db, now, slugs))
const line = (label: string, n: number, slug: string, rest: string) => console.log(`${label} ${String(n).padStart(5)}  ${slug.padEnd(32)} ${rest}`)
let total = 0
let failed = 0
for (const site of sites) {
  const closes = `window closes ${site.closes.toISOString().slice(0, 16)}Z`
  if (!send) {
    total += site.ids.length
    line('would queue', site.ids.length, site.slug, closes)
    continue
  }
  try {
    const queued = await withOrg(app, site.orgId, async (tx) => {
      const mail = await loadSiteMailContext(tx, site.orgId)
      let n = 0
      for (const id of site.ids) if (await queueConfirmation(tx, mail, id, now)) n++
      return n
    })
    total += queued
    line('queued', queued, site.slug, `${queued < site.ids.length ? `${site.ids.length - queued} confirmed or emailed meanwhile, ` : ''}${closes}`)
  } catch (err) {
    failed++
    line('FAILED', site.ids.length, site.slug, err instanceof Error ? err.message : String(err))
  }
}

const where = `${sites.length} site${sites.length === 1 ? '' : 's'}`
console.log(send
  ? `\n${total} confirmation email${total === 1 ? '' : 's'} queued across ${where}${failed ? `; ${failed} failed and queued nothing` : ''}`
  : `\n${total} confirmation email${total === 1 ? '' : 's'} would be queued across ${where}. Nothing was queued; pass --send to queue them.`)
await db.destroy()
await app.destroy()
process.exit(failed ? 1 : 0)
