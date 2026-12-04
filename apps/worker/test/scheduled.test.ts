import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import type { Db } from '@prayertools/shared/db/scope'
import { runScheduled, withJobLock, type ScheduledJob } from '../src/daily'
import { ADMIN_URL, cleanup, closeEnv, testCtx, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
let single: Db
beforeAll(() => {
  env = testEnv()
  single = createDb(ADMIN_URL, { max: 1 })
})
afterEach(async () => {
  await env.admin.deleteFrom('pt_worker_lease').where('name', 'like', 'test-%').execute()
  await cleanup(env)
})
afterAll(async () => {
  await single.destroy()
  await closeEnv(env)
})

function job(run: ScheduledJob['run']): ScheduledJob {
  return { name: `test-${uid()}`, cron: '0 0 * * *', run }
}

describe('scheduled jobs', () => {
  it('a job runs its own queries and transactions with a one-connection admin pool', async () => {
    const ctx = testCtx(env, { admin: single })
    const j = job(async (c) => {
      await sql`select 1`.execute(c.admin)
      await c.admin.transaction().execute(tx => sql`select 1`.execute(tx))
      return { done: 1 }
    })
    const run = runScheduled(ctx, j, ctx.log)
    expect(await Promise.race([run.then(() => 'finished'), new Promise(r => setTimeout(() => r('hung'), 5000))])).toBe('finished')
    expect(ctx.logs.some(l => l.msg === 'scheduled.completed' && l.job === j.name)).toBe(true)
  })

  it('a second run while the first holds the lease is skipped', async () => {
    const ctx = testCtx(env)
    let release!: () => void
    const first = withJobLock(ctx, 'test-overlap', () => new Promise<void>(r => (release = r)))
    await new Promise(r => setTimeout(r, 50))
    expect(await withJobLock(ctx, 'test-overlap', async () => 'second')).toEqual({ ran: false })
    release()
    expect(await first).toEqual({ ran: true, value: undefined })
    expect(await withJobLock(ctx, 'test-overlap', async () => 'third')).toEqual({ ran: true, value: 'third' })
  })

  it('an expired lease left by a worker that died is taken over', async () => {
    const ctx = testCtx(env)
    await env.admin.insertInto('pt_worker_lease').values({ name: 'test-dead', holder: 'gone', until: new Date(Date.now() - 1000) }).execute()
    expect(await withJobLock(ctx, 'test-dead', async () => 'ran')).toEqual({ ran: true, value: 'ran' })
  })

  it('the lease is released when the job fails', async () => {
    const ctx = testCtx(env)
    await expect(withJobLock(ctx, 'test-fail', async () => { throw new Error('boom') })).rejects.toThrow('boom')
    const left = await env.admin.selectFrom('pt_worker_lease').select('name').where('name', '=', 'test-fail').execute()
    expect(left).toEqual([])
  })

  it('a lease taken over while the job runs is reported and left with its new holder', async () => {
    const ctx = testCtx(env)
    let release!: () => void
    const run = withJobLock(ctx, 'test-lost', () => new Promise<void>(r => (release = r)), 20)
    await new Promise(r => setTimeout(r, 50))
    await env.admin.updateTable('pt_worker_lease').set({ holder: 'other' }).where('name', '=', 'test-lost').execute()
    await new Promise(r => setTimeout(r, 150))
    release()
    expect(await run).toEqual({ ran: true, value: undefined })
    expect(ctx.logs.filter(l => l.msg === 'scheduled.lease_lost')).toHaveLength(1)
    const left = await env.admin.selectFrom('pt_worker_lease').select('holder').where('name', '=', 'test-lost').execute()
    expect(left).toEqual([{ holder: 'other' }])
  })

  it('a job keeps its result when the lease can\'t be released', async () => {
    const admin = createDb(ADMIN_URL, { max: 1 })
    const ctx = testCtx(env, { admin })
    const res = await withJobLock(ctx, 'test-release', async () => {
      await admin.destroy()
      return 'done'
    })
    expect(res).toEqual({ ran: true, value: 'done' })
    expect(ctx.logs.some(l => l.msg === 'scheduled.lease_release_failed')).toBe(true)
  })
})
