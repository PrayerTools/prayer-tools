import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'
import { GO_CRM_SOURCE, queueGoCrm } from '@prayertools/shared/go-crm'
import { setConsent } from '@prayertools/shared/crm'
import { withOrg } from '@prayertools/shared/db/scope'
import { sql } from 'kysely'
import { drainJobs } from '../src/jobs/processor'
import { registerJobHandler } from '../src/jobs/registry'
import { goCrmJob } from '../src/jobs/go-crm'
import { cleanup, closeEnv, createCampaign, createSite, createSubscriber, testCtx, testEmail, testEnv, type TestEnv } from './helpers'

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

beforeEach(() => {
  calls.length = 0
  status = 200
  vi.stubEnv('PT_GO_CRM_URL', 'https://contact.example.org')
  vi.stubEnv('PT_GO_CRM_TOKEN', 'secret')
  vi.stubEnv('PT_GO_CRM_SITE', 'prayer.tools')
})

async function run() {
  const ctx = testCtx(env)
  await drainJobs(ctx, ctx.log)
  return await env.admin.selectFrom('pt_job').select(['status', 'result', 'error_message', 'payload']).where('type', '=', 'go_crm').where('org_id', 'in', env.orgs).execute()
}

// A subscriber's contact and address on a site, as the news job names them.
async function subscriber(o: { templateKey?: string, startDate?: string, endDate?: string } = {}) {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { name: 'Ramadan 2027', startMode: 'date', startDate: o.startDate ?? '2027-02-08', endMode: 'date', endDate: o.endDate ?? '2027-03-09', templateKey: o.templateKey ?? 'ramadan' })
  const { contactId, email } = await createSubscriber(env, orgId, campaignId)
  const channel = await env.admin.selectFrom('crm_contact_channels').select('channel_id').where('record_id', '=', contactId).executeTakeFirstOrThrow()
  return { orgId, campaignId, contactId, channelId: channel.channel_id, email }
}

async function member(orgId: string, label: string, createdAt: Date) {
  const email = testEmail(env, label)
  const user = await env.admin.insertInto('users').values({ email, display_name: label, verified: true }).returning('id').executeTakeFirstOrThrow()
  env.users.push(user.id)
  await env.admin.insertInto('memberships').values({ user_id: user.id, org_id: orgId, roles: ['admin'], created_at: createdAt, updated_at: createdAt } as never).execute()
  return email
}

describe('go_crm job', () => {
  it('does nothing without the CRM settings', async () => {
    vi.stubEnv('PT_GO_CRM_URL', '')
    vi.stubEnv('PT_GO_CRM_TOKEN', '')
    vi.stubEnv('PT_GO_CRM_SITE', '')
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: s.campaignId }, { orgId: s.orgId })
    const [row] = await run()
    expect(row).toMatchObject({ status: 'completed', result: { skipped: 'not_configured' } })
    expect(calls).toHaveLength(0)
  })

  it('subscribes a news opt-in, keeping only ids in the job', async () => {
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: s.campaignId }, { orgId: s.orgId })
    const [row] = await run()
    expect(row!.status).toBe('completed')
    expect(JSON.stringify(row!.payload)).not.toContain(s.email)
    expect(calls[0]!.url).toBe('https://contact.example.org/wp-json/crm-email/create')
    expect(calls[0]!.body).toMatchObject({ email: s.email, lists: ['list_23', 'list_22', 'list_29', 'list_31', 'list_54'], exact_lists: true, named_tags: { p4m_campaign_name: 'Ramadan 2027' } })
  })

  it('keeps a campaign from another template off the Ramadan lists', async () => {
    const s = await subscriber({ templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31' })
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: s.campaignId }, { orgId: s.orgId })
    await run()
    expect(calls[0]!.body.lists).toEqual(['list_23', 'list_22', 'list_29'])
  })

  it('skips a contact deleted before the job runs', async () => {
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: null }, { orgId: s.orgId })
    await env.admin.deleteFrom('records_entries').where('id', '=', s.contactId).execute()
    const [row] = await run()
    expect(row).toMatchObject({ status: 'completed', result: { skipped: 'no_contact' } })
    expect(calls).toHaveLength(0)
  })

  it('sends the site\'s first admin as the champion, with the site link', async () => {
    const { orgId, slug } = await createSite(env)
    const owner = await member(orgId, 'owner', new Date('2026-01-01'))
    await member(orgId, 'helper', new Date('2026-06-01'))
    await queueGoCrm(env.admin, { kind: 'champion', orgId, campaignId: null }, { orgId })
    const [row] = await run()
    expect(row!.status).toBe('completed')
    expect(calls[0]!.url).toBe(`https://contact.example.org/wp-json/dt-campaign/v1/contact/import?email=${encodeURIComponent(owner)}`)
    expect(String(calls[0]!.body.instance_links)).toContain(slug)
  })

  it('sends the owner of a Ramadan campaign\'s site to the Ramadan champion lists', async () => {
    const s = await subscriber()
    const owner = await member(s.orgId, 'owner', new Date('2026-01-01'))
    await queueGoCrm(env.admin, { kind: 'champion', orgId: s.orgId, campaignId: s.campaignId }, { orgId: s.orgId })
    await run()
    expect(calls[0]!.body).toMatchObject({ user_info: { email: owner } })
    expect(calls[0]!.body.tags).toEqual({ values: [{ value: 'add_to_mailing_list_30' }, { value: 'add_to_mailing_list_55' }, { value: 'Ramadan 2027 Champion' }] })
  })

  it('skips a site that no longer exists', async () => {
    const run = goCrmJob(fakeFetch)
    const result = await run({ ...testCtx(env), job: {} } as never, { kind: 'champion', orgId: '00000000-0000-4000-8000-00000000dead', campaignId: null })
    expect(result).toEqual({ skipped: 'no_site' })
    expect(calls).toHaveLength(0)
  })

  it('subscribes and unsubscribes single lists', async () => {
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'subscribe', channelId: s.channelId, contactId: s.contactId, lists: ['list_22'] }, { orgId: s.orgId })
    await queueGoCrm(env.admin, { kind: 'unsubscribe', channelId: s.channelId, contactId: null, lists: ['list_23'] }, { orgId: s.orgId })
    await run()
    expect(calls.map(c => [c.url.replace('https://contact.example.org', ''), c.body.lists])).toEqual(expect.arrayContaining([
      ['/wp-json/crm-email/create', ['list_22']],
      ['/wp-json/crm-email/unsubscribe', ['list_23']]
    ]))
  })

  it('forwards a news withdrawal from setConsent, but not one the CRM reported', async () => {
    const s = await subscriber()
    const capture = { wording: { key: 'test' }, surface: 'test', source: 'test' }
    await withOrg(env.admin, s.orgId, async (tx) => {
      for (const purpose of ['platform_news', 'go_news', 'site_updates']) await setConsent(tx, s.channelId, purpose, true, capture)
      await setConsent(tx, s.channelId, 'platform_news', false, capture)
      await setConsent(tx, s.channelId, 'site_updates', false, capture)
      await setConsent(tx, s.channelId, 'go_news', false, { ...capture, source: GO_CRM_SOURCE })
    })
    const jobs = await env.admin.selectFrom('pt_job').select('payload').where('type', '=', 'go_crm').where(sql<string>`payload->>'channelId'`, '=', s.channelId).execute()
    expect(jobs.map(j => j.payload)).toEqual([{ kind: 'unsubscribe', channelId: s.channelId, contactId: null, lists: ['list_23'] }])
    await env.admin.deleteFrom('pt_job').where('type', '=', 'go_crm').where(sql<string>`payload->>'channelId'`, '=', s.channelId).execute()
  })

  it('fails at once when the CRM refuses the request', async () => {
    status = 403
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: null }, { orgId: s.orgId })
    const [row] = await run()
    expect(row!.status).toBe('failed')
    expect(row!.error_message).toContain('403')
  })
})
