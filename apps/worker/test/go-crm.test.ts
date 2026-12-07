import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from 'vitest'
import { queueGoCrm } from '@prayertools/shared/go-crm'
import { drainJobs } from '../src/jobs/processor'
import { registerJobHandler } from '../src/jobs/registry'
import { goCrmJob } from '../src/jobs/go-crm'
import { cleanup, closeEnv, createSite, testCtx, testEmail, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => {
  vi.unstubAllEnvs()
  await cleanup(env)
})
afterAll(async () => { await closeEnv(env) })

const calls: { url: string, body: Record<string, unknown> }[] = []
let status = 200
const fakeFetch = (async (url: URL, init: RequestInit) => {
  calls.push({ url: String(url), body: JSON.parse(String(init.body)) })
  return new Response('{}', { status })
}) as unknown as typeof fetch
registerJobHandler('go_crm', goCrmJob(fakeFetch))

function configure() {
  vi.stubEnv('PT_GO_CRM_URL', 'https://contact.example.org')
  vi.stubEnv('PT_GO_CRM_TOKEN', 'secret')
  vi.stubEnv('PT_GO_CRM_SITE', 'prayer.tools')
}

async function run() {
  const ctx = testCtx(env)
  await drainJobs(ctx, ctx.log)
  return await env.admin.selectFrom('pt_job').select(['status', 'result', 'error_message']).where('type', '=', 'go_crm').where('org_id', 'in', env.orgs).execute()
}

describe('go_crm job', () => {
  it('does nothing without the CRM settings', async () => {
    calls.length = 0
    const { orgId } = await createSite(env)
    await queueGoCrm(env.admin, { kind: 'news', email: 'a@b.org', name: null, source: 'p4m_campaign_signup', campaignName: null, ramadan: false, ramadanYear: null }, { orgId })
    const [row] = await run()
    expect(row).toMatchObject({ status: 'completed', result: { skipped: 'not_configured' } })
    expect(calls).toHaveLength(0)
  })

  it('subscribes a news opt-in', async () => {
    configure()
    calls.length = 0
    status = 200
    const { orgId } = await createSite(env)
    await queueGoCrm(env.admin, { kind: 'news', email: 'a@b.org', name: 'Ann', source: 'p4m_campaign_signup', campaignName: 'X', ramadan: false, ramadanYear: null }, { orgId })
    const [row] = await run()
    expect(row!.status).toBe('completed')
    expect(calls[0]!.url).toBe('https://contact.example.org/wp-json/crm-email/create')
    expect(calls[0]!.body).toMatchObject({ email: 'a@b.org', lists: ['list_23', 'list_29'] })
  })

  it('sends a champion with the site link', async () => {
    configure()
    calls.length = 0
    status = 200
    const { orgId, slug } = await createSite(env)
    const email = testEmail(env, 'champ')
    const user = await env.admin.insertInto('users').values({ email, display_name: 'Cam', verified: true }).returning('id').executeTakeFirstOrThrow()
    env.users.push(user.id)
    await queueGoCrm(env.admin, { kind: 'champion', userId: user.id, orgId, ramadan: false, ramadanYear: null }, { orgId })
    const [row] = await run()
    expect(row!.status).toBe('completed')
    expect(calls[0]!.url).toBe(`https://contact.example.org/wp-json/dt-campaign/v1/contact/import?email=${encodeURIComponent(email)}`)
    expect(String(calls[0]!.body.instance_links)).toContain(slug)
  })

  it('fails at once when the CRM refuses the request', async () => {
    configure()
    status = 403
    const { orgId } = await createSite(env)
    await queueGoCrm(env.admin, { kind: 'news', email: 'a@b.org', name: null, source: 'p4m_campaign_signup', campaignName: null, ramadan: false, ramadanYear: null }, { orgId })
    const [row] = await run()
    expect(row!.status).toBe('failed')
    expect(row!.error_message).toContain('403')
  })
})
