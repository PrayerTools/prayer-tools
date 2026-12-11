// Scheduled jobs (croner, UTC), idempotent and runnable with `--run <name>`. Jobs that depend on
// a local date in some timezone run hourly so they land within an hour of local midnight.
import { randomUUID } from 'node:crypto'
import { sql } from 'kysely'
import type { WorkerContext } from '../context'
import { runId, type Logger } from '../log'
import { captureException, dailyHeartbeatUrl, pushHeartbeat } from '../monitor'
import { errorMessage } from '../util'
import { reapJobs } from '../jobs/processor'
import { closeEndedCampaigns, completePersonalStart } from './campaigns'
import { appInactivity, deleteUnverified } from './subscriptions'
import { runCheckins } from './checkins'
import { refreshStats } from './stats'
import { checkDomains } from './domains'
import { runRetention } from './retention'
import { syncLinkedContacts } from './accounts'
import { announceRunsAgain } from './runs-again'
import { runEmailSeries } from '../series'

export interface ScheduledJob {
  name: string
  cron: string
  run: (ctx: WorkerContext, log: Logger) => Promise<Record<string, number>>
}

export const SCHEDULED_JOBS: readonly ScheduledJob[] = [
  { name: 'close_campaigns', cron: '5 * * * *', run: closeEndedCampaigns },
  { name: 'personal_completion', cron: '10 * * * *', run: completePersonalStart },
  { name: 'checkins', cron: '20 * * * *', run: runCheckins },
  { name: 'runs_again', cron: '25 * * * *', run: announceRunsAgain },
  { name: 'email_series', cron: '*/10 * * * *', run: runEmailSeries },
  { name: 'unverified_cleanup', cron: '30 2 * * *', run: deleteUnverified },
  { name: 'app_inactivity', cron: '40 2 * * *', run: appInactivity },
  { name: 'stats_refresh', cron: '0 3 * * *', run: refreshStats },
  { name: 'domains', cron: '30 3 * * *', run: checkDomains },
  { name: 'account_sync', cron: '45 3 * * *', run: syncLinkedContacts },
  { name: 'retention', cron: '0 4 * * *', run: runRetention },
  { name: 'reap_jobs', cron: '15 4 * * *', run: async (ctx, log) => ({ reaped: await reapJobs(ctx, log) }) }
]

export function scheduledJob(name: string): ScheduledJob | undefined {
  return SCHEDULED_JOBS.find(j => j.name === name)
}

// The lease outlasts many missed renewals: they share the admin pool with the
// job's own queries and can wait behind them.
const LEASE_SECONDS = 600
const RENEW_MS = 30_000

// One run of a scheduled job at a time across worker instances: a lease row
// claimed at the start, renewed while the job runs and released at the end.
// It holds no connection, so the job's own queries can use the whole pool.
// A worker that dies mid-run leaves a lease that expires.
export async function withJobLock<T>(c: WorkerContext, name: string, fn: () => Promise<T>, renewMs = RENEW_MS): Promise<{ ran: true, value: T } | { ran: false }> {
  const holder = randomUUID()
  const claimed = await sql<{ holder: string }>`
    INSERT INTO pt_worker_lease (name, holder, until) VALUES (${name}, ${holder}, now() + make_interval(secs => ${LEASE_SECONDS}))
    ON CONFLICT (name) DO UPDATE SET holder = EXCLUDED.holder, until = EXCLUDED.until
     WHERE pt_worker_lease.until < now()
    RETURNING holder
  `.execute(c.admin)
  if (!claimed.rows.length) return { ran: false }
  let renewing = false
  const renew = setInterval(async () => {
    if (renewing) return
    renewing = true
    try {
      const res = await sql`UPDATE pt_worker_lease SET until = now() + make_interval(secs => ${LEASE_SECONDS}) WHERE name = ${name} AND holder = ${holder}`.execute(c.admin)
      if (!Number(res.numAffectedRows ?? 0)) {
        // The job can't be stopped from here; another worker may now run it too.
        clearInterval(renew)
        c.log.error('scheduled.lease_lost', { job: name })
      }
    } catch (err) {
      c.log.warn('scheduled.lease_renew_failed', { job: name, err })
    } finally {
      renewing = false
    }
  }, renewMs)
  try {
    return { ran: true, value: await fn() }
  } finally {
    clearInterval(renew)
    // A failed release leaves the lease to expire; the job's own result stands.
    await sql`DELETE FROM pt_worker_lease WHERE name = ${name} AND holder = ${holder}`.execute(c.admin)
      .catch(err => c.log.warn('scheduled.lease_release_failed', { job: name, err }))
  }
}

export async function runScheduled(c: WorkerContext, job: ScheduledJob, base: Logger): Promise<void> {
  const jlog = base.child({ run: runId(), job: job.name })
  const started = Date.now()
  const heartbeat = dailyHeartbeatUrl(job.name)
  try {
    const res = await withJobLock(c, job.name, () => job.run(c, jlog))
    if (!res.ran) {
      jlog.info('scheduled.skipped', { reason: 'running elsewhere' })
      return
    }
    jlog.info('scheduled.completed', { ms: Date.now() - started, ...res.value })
    await pushHeartbeat(heartbeat, 'up', 'OK', Date.now() - started)
  } catch (err) {
    jlog.error('scheduled.failed', { ms: Date.now() - started, err })
    await captureException(err, { job: job.name })
    await pushHeartbeat(heartbeat, 'down', errorMessage(err))
  }
}

