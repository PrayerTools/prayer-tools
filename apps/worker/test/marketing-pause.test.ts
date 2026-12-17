import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { ptMarketingHost } from '@prayertools/shared/marketing-host'
import { drainJobs } from '../src/jobs/processor'
import { cleanup, closeEnv, createSite, testCtx, testEmail, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => {
  env = testEnv()
})
afterEach(async () => {
  await cleanup(env)
})
afterAll(async () => {
  await closeEnv(env)
})

async function operator(): Promise<string> {
  const email = testEmail(env, 'op')
  const row = await env.admin.insertInto('users').values({ email, display_name: 'Op', is_admin: true, created: new Date(), updated: new Date() }).returning('id').executeTakeFirstOrThrow()
  env.users.push(row.id)
  return email
}

describe('site email guardrails', () => {
  it('emails the operators when a site\'s email pauses itself', async () => {
    const { orgId, slug } = await createSite(env)
    const op = await operator()
    await withOrg(env.app, orgId, tx => ptMarketingHost.onAutoPause(tx, orgId, { reason: 'unsubscribe_rate', rate: 0.041, emails: 2 }))
    const ctx = testCtx(env)
    await drainJobs(ctx, ctx.log)
    const mail = ctx.mails.find(m => m.to === op && m.subject.startsWith('Email paused on'))
    expect(mail?.text).toContain(`(${slug}) paused itself because an unusually large share of recipients unsubscribed this week (4.1%). 2 emails are on hold.`)
  })

  it('blocks a site only while an operator has paused it', async () => {
    const { orgId } = await createSite(env)
    const blocked = () => withOrg(env.app, orgId, tx => ptMarketingHost.sendingBlocked(tx, orgId))
    expect(await blocked()).toBeNull()
    await env.admin.updateTable('pt_site').set({ email_paused_at: new Date() }).where('org_id', '=', orgId).execute()
    expect(await blocked()).toMatch(/paused email from this site/)
  })
})
