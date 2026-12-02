// Prints the database side of a load test every few seconds: reminders due
// and how late the oldest is, reminders sent and people praying in the last minute, the
// mail outbox, and connections per role.
// Usage: DATABASE_URL=… bun run scripts/load/watch.ts [--every 10]
import { parseArgs } from 'node:util'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'

const { values: args } = parseArgs({ options: { every: { type: 'string', default: '10' } } })
const url = process.env.DATABASE_URL
if (!url) throw new Error('DATABASE_URL is required')
const db = createDb(url)

interface Row {
  due: number
  oldest_s: number | null
  reminders_1m: number
  pings_1m: number
  signups_1m: number
  outbox_queued: number
  outbox_sent_1m: number
  outbox_failed: number
  conns: string | null
}

let stop = false
process.on('SIGINT', () => (stop = true))
console.log('time      due  oldest_s  rem/min    praying  signups/min  outbox_q  sent/min  failed  connections')
while (!stop) {
  const { rows: [r] } = await sql<Row>`
    SELECT
      (SELECT count(*)::int FROM pt_commitment c JOIN pt_subscription s ON s.id = c.subscription_id
        WHERE c.next_reminder_utc <= now() AND NOT c.paused AND s.status = 'active' AND s.delivery = 'email' AND s.verified_at IS NOT NULL) AS due,
      (SELECT extract(epoch FROM now() - min(c.next_reminder_utc))::int FROM pt_commitment c JOIN pt_subscription s ON s.id = c.subscription_id
        WHERE c.next_reminder_utc <= now() AND c.next_reminder_utc > now() - interval '6 hours' AND NOT c.paused
          AND s.status = 'active' AND s.delivery = 'email' AND s.verified_at IS NOT NULL) AS oldest_s,
      (SELECT count(*)::int FROM pt_reminder_sent WHERE sent_at > now() - interval '1 minute') AS reminders_1m,
      (SELECT count(*)::int FROM pt_prayer_session WHERE last_ping_at > now() - interval '1 minute') AS pings_1m,
      (SELECT count(*)::int FROM pt_subscription WHERE created_at > now() - interval '1 minute') AS signups_1m,
      (SELECT count(*)::int FROM mail_outbox WHERE status = 'queued') AS outbox_queued,
      (SELECT count(*)::int FROM mail_outbox WHERE sent_at > now() - interval '1 minute') AS outbox_sent_1m,
      (SELECT count(*)::int FROM mail_outbox WHERE status = 'failed') AS outbox_failed,
      (SELECT string_agg(usename || '=' || n, ' ') FROM (SELECT usename, count(*) AS n FROM pg_stat_activity WHERE usename IS NOT NULL GROUP BY usename ORDER BY usename) a) AS conns
  `.execute(db)
  const t = new Date().toISOString().slice(11, 19)
  console.log([t, String(r!.due).padStart(5), String(r!.oldest_s ?? '-').padStart(9), String(r!.reminders_1m).padStart(8), String(r!.pings_1m).padStart(10),
    String(r!.signups_1m).padStart(12), String(r!.outbox_queued).padStart(9), String(r!.outbox_sent_1m).padStart(9), String(r!.outbox_failed).padStart(7), ` ${r!.conns}`].join(' '))
  await new Promise(res => setTimeout(res, Number(args.every) * 1000))
}
// db.destroy() can hang after the work is done under Bun 1.4.5.
process.exit(0)
