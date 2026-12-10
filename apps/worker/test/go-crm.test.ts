import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'
import { GO_CRM_SOURCE, queueGoCrm } from '@prayertools/shared/go-crm'
import { replaceContactEmail, setConsent, upsertContact, withdrawNewsForRemoval } from '@prayertools/shared/crm'
import { applyGoCrmReport } from '@prayertools/shared/go-crm-report'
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

async function person(label: string) {
  const email = testEmail(env, label)
  const user = await env.admin.insertInto('users').values({ email, display_name: label, verified: true }).returning('id').executeTakeFirstOrThrow()
  env.users.push(user.id)
  return { id: user.id, email }
}

async function member(orgId: string, label: string, createdAt: Date, roles = ['admin']) {
  const p = await person(label)
  await env.admin.insertInto('memberships').values({ user_id: p.id, org_id: orgId, roles, created_at: createdAt, updated_at: createdAt } as never).execute()
  return p.email
}

async function memberId(email: string) {
  return (await env.admin.selectFrom('users').select('id').where('email', '=', email).executeTakeFirstOrThrow()).id
}

describe('go_crm job', () => {
  it('does nothing without the CRM settings', async () => {
    vi.stubEnv('PT_GO_CRM_URL', '')
    vi.stubEnv('PT_GO_CRM_TOKEN', '')
    vi.stubEnv('PT_GO_CRM_SITE', '')
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: s.campaignId, campaignOrgId: s.orgId }, { orgId: s.orgId })
    const [row] = await run()
    expect(row).toMatchObject({ status: 'completed', result: { skipped: 'not_configured' } })
    expect(calls).toHaveLength(0)
  })

  it('waits for the CRM settings in production, keeping an unsubscribe\'s address', async () => {
    vi.stubEnv('PT_GO_CRM_URL', '')
    vi.stubEnv('NODE_ENV', 'production')
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'unsubscribe', channelId: s.channelId, contactId: null, lists: ['list_22'], email: s.email }, { orgId: s.orgId })
    const [row] = await env.admin.selectFrom('pt_job').select('id').where('org_id', '=', s.orgId).execute()
    await run()
    const after = await env.admin.selectFrom('pt_job').select(['status', 'attempts', 'payload', 'scheduled_at']).where('id', '=', row!.id).executeTakeFirstOrThrow()
    expect(after).toMatchObject({ status: 'pending', attempts: 0, payload: { email: s.email } })
    expect(new Date(after.scheduled_at).getTime()).toBeGreaterThan(Date.now() + 3_000_000)
    expect(calls).toHaveLength(0)
  })

  it('subscribes a news opt-in, keeping only ids in the job', async () => {
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: s.campaignId, campaignOrgId: s.orgId }, { orgId: s.orgId })
    const [row] = await run()
    expect(row!.status).toBe('completed')
    expect(JSON.stringify(row!.payload)).not.toContain(s.email)
    expect(calls[0]!.url).toBe('https://contact.example.org/wp-json/crm-email/create')
    expect(calls[0]!.body).toMatchObject({ email: s.email, lists: ['list_23', 'list_22', 'list_29', 'list_31', 'list_54'], exact_lists: true, named_tags: { p4m_campaign_name: 'Ramadan 2027' } })
  })

  it('keeps a campaign from another template off the Ramadan lists', async () => {
    const s = await subscriber({ templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31' })
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: s.campaignId, campaignOrgId: s.orgId }, { orgId: s.orgId })
    await run()
    expect(calls[0]!.body.lists).toEqual(['list_23', 'list_22', 'list_29'])
  })

  it('skips a contact deleted before the job runs', async () => {
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: null, campaignOrgId: null }, { orgId: s.orgId })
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

  it('sends the owner and the member who created a Ramadan campaign to the Ramadan champion lists', async () => {
    const s = await subscriber()
    const owner = await member(s.orgId, 'owner', new Date('2026-01-01'))
    const helper = await member(s.orgId, 'helper', new Date('2026-06-01'), ['editor'])
    await queueGoCrm(env.admin, { kind: 'champion', orgId: s.orgId, campaignId: s.campaignId, creatorId: await memberId(helper) }, { orgId: s.orgId })
    const [row] = await run()
    expect(row).toMatchObject({ status: 'completed', result: { sent: 2 } })
    expect(calls.map(c => (c.body.user_info as { email: string }).email).sort()).toEqual([owner, helper].sort())
    for (const c of calls) expect(c.body.tags).toEqual({ values: [{ value: 'add_to_mailing_list_30' }, { value: 'add_to_mailing_list_55' }, { value: 'Ramadan 2027 Champion' }] })
  })

  it('sends the owner once when they created the campaign, and leaves out a creator who isn\'t a member', async () => {
    const s = await subscriber()
    const owner = await member(s.orgId, 'owner', new Date('2026-01-01'))
    await queueGoCrm(env.admin, { kind: 'champion', orgId: s.orgId, campaignId: s.campaignId, creatorId: await memberId(owner) }, { orgId: s.orgId })
    const operator = await person('operator')
    await queueGoCrm(env.admin, { kind: 'champion', orgId: s.orgId, campaignId: s.campaignId, creatorId: operator.id }, { orgId: s.orgId })
    await run()
    expect(calls.map(c => (c.body.user_info as { email: string }).email)).toEqual([owner, owner])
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
    const jobs = await env.admin.selectFrom('pt_job').select(['payload', 'org_id']).where('type', '=', 'go_crm').where(sql<string>`payload->>'channelId'`, '=', s.channelId).execute()
    expect(jobs).toEqual([{ org_id: s.orgId, payload: { kind: 'unsubscribe', channelId: s.channelId, contactId: null, lists: ['list_23'], email: s.email } }])
    await env.admin.deleteFrom('pt_job').where('type', '=', 'go_crm').where(sql<string>`payload->>'channelId'`, '=', s.channelId).execute()
  })

  it('unsubscribes an address about to be removed by the address itself, then forgets it', async () => {
    const s = await subscriber()
    const capture = { wording: { key: 'test' }, surface: 'test', source: 'test' }
    await withOrg(env.admin, s.orgId, async (tx) => {
      await setConsent(tx, s.channelId, 'go_news', true, capture)
      await withdrawNewsForRemoval(tx, s.channelId, { surface: 'test', source: 'account_deleted' })
      await tx.deleteFrom('records_entries').where('id', '=', s.contactId).execute()
    })
    const [job] = await env.admin.selectFrom('pt_job').select('payload').where('type', '=', 'go_crm').where('org_id', '=', s.orgId).execute()
    expect(job!.payload).toMatchObject({ kind: 'unsubscribe', lists: ['list_22'], email: s.email })
    const [row] = await run()
    expect(row!.status).toBe('completed')
    expect(calls[0]!.body).toMatchObject({ email: s.email, lists: ['list_22'] })
    expect(row!.payload).not.toHaveProperty('email')
  })

  it('moves the news lists to a new address when the email changes', async () => {
    const s = await subscriber()
    const capture = { wording: { key: 'test' }, surface: 'test', source: 'test' }
    const next = testEmail(env, 'moved')
    await withOrg(env.admin, s.orgId, async (tx) => {
      await setConsent(tx, s.channelId, 'platform_news', true, capture)
      await setConsent(tx, s.channelId, 'site_updates', true, capture)
      await replaceContactEmail(tx, s.contactId, next, true)
    })
    await run()
    expect(calls.map(c => [c.url.replace('https://contact.example.org', ''), c.body.email, c.body.lists])).toEqual(expect.arrayContaining([
      ['/wp-json/crm-email/create', next, ['list_23']],
      ['/wp-json/crm-email/unsubscribe', s.email, ['list_23']]
    ]))
    expect(calls).toHaveLength(2)
  })

  it('leaves out a champion who turned off updates for champions', async () => {
    const { orgId } = await createSite(env)
    const owner = await member(orgId, 'owner', new Date('2026-01-01'))
    await env.admin.insertInto('orgs').values({ slug: 'staff', name: 'Prayer.Tools', created_at: new Date(), updated_at: new Date() }).onConflict(oc => oc.column('slug').doNothing()).execute()
    const staff = await env.admin.selectFrom('orgs').select('id').where('slug', '=', 'staff').executeTakeFirstOrThrow()
    await withOrg(env.admin, staff.id, async (tx) => {
      const contact = await upsertContact(tx, { email: owner, name: 'owner', source: 'test' })
      await setConsent(tx, contact.channelId, 'champion_updates', true, { wording: { key: 'test' }, surface: 'test', source: 'test' })
      await setConsent(tx, contact.channelId, 'champion_updates', false, { wording: { key: 'test' }, surface: 'test', source: 'test' })
    })
    await queueGoCrm(env.admin, { kind: 'champion', orgId, campaignId: null }, { orgId })
    const [row] = await run()
    expect(row).toMatchObject({ status: 'completed', result: { skipped: 'opted_out' } })
    expect(calls).toHaveLength(0)
  })

  it('clears an unsubscribe\'s address when the CRM refuses it, and keeps it for a retry', async () => {
    const s = await subscriber()
    status = 500
    await queueGoCrm(env.admin, { kind: 'unsubscribe', channelId: s.channelId, contactId: null, lists: ['list_22'], email: s.email }, { orgId: s.orgId })
    let [row] = await run()
    expect(row).toMatchObject({ status: 'pending', payload: { email: s.email } })
    status = 403
    await env.admin.updateTable('pt_job').set({ scheduled_at: new Date(Date.now() - 1000) }).where('org_id', '=', s.orgId).execute()
    ;[row] = await run()
    expect(row!.status).toBe('failed')
    expect(row!.payload).not.toHaveProperty('email')
  })

  it('fails at once when the CRM refuses the request', async () => {
    status = 403
    const s = await subscriber()
    await queueGoCrm(env.admin, { kind: 'news', contactId: s.contactId, channelId: s.channelId, campaignId: null, campaignOrgId: null }, { orgId: s.orgId })
    const [row] = await run()
    expect(row!.status).toBe('failed')
    expect(row!.error_message).toContain('403')
  })
})

describe('applyGoCrmReport', () => {
  const capture = { wording: { key: 'test' }, surface: 'test', source: 'test' }
  const states = async (orgId: string, channelId: string) => Object.fromEntries((await withOrg(env.admin, orgId, tx => tx.selectFrom('crm_channel_consents').select(['purpose', 'status']).where('channel_id', '=', channelId).execute())).map(r => [r.purpose, r.status]))

  it('maps the CRM\'s lists to the two news consents', async () => {
    const s = await subscriber()
    await withOrg(env.admin, s.orgId, tx => setConsent(tx, s.channelId, 'platform_news', true, capture))
    const done = await withOrg(env.admin, s.orgId, tx => applyGoCrmReport(tx, { email: s.email, added: ['list_22'], removed: ['list_23'], unsubscribedFromAll: false }, new Date(Date.now() + 1000)))
    expect(done).toEqual(['platform_news:revoke', 'go_news:grant'])
    expect(await states(s.orgId, s.channelId)).toMatchObject({ platform_news: 'opt_out', go_news: 'opt_in' })
    expect(await env.admin.selectFrom('pt_job').select('id').where('type', '=', 'go_crm').where('org_id', '=', s.orgId).execute()).toHaveLength(0)
  })

  it('withdraws both when the CRM unsubscribed the address from everything', async () => {
    const s = await subscriber()
    await withOrg(env.admin, s.orgId, async (tx) => {
      for (const p of ['platform_news', 'go_news']) await setConsent(tx, s.channelId, p, true, capture)
    })
    await withOrg(env.admin, s.orgId, tx => applyGoCrmReport(tx, { email: s.email, added: [], removed: [], unsubscribedFromAll: true }, new Date(Date.now() + 1000)))
    expect(await states(s.orgId, s.channelId)).toMatchObject({ platform_news: 'opt_out', go_news: 'opt_out' })
  })

  it('ignores an address prayer.tools doesn\'t hold', async () => {
    const { orgId } = await createSite(env)
    expect(await withOrg(env.admin, orgId, tx => applyGoCrmReport(tx, { email: 'nobody@example.invalid', added: ['list_22'], removed: [], unsubscribedFromAll: false }, new Date()))).toBeNull()
  })

  it('never undoes a choice made in prayer.tools after the report was sent', async () => {
    const s = await subscriber()
    const sent = new Date(Date.now() - 60_000)
    await withOrg(env.admin, s.orgId, tx => setConsent(tx, s.channelId, 'go_news', true, capture))
    const done = await withOrg(env.admin, s.orgId, tx => applyGoCrmReport(tx, { email: s.email, added: [], removed: ['list_22'], unsubscribedFromAll: false }, sent))
    expect(done).toEqual([])
    expect(await states(s.orgId, s.channelId)).toMatchObject({ go_news: 'opt_in' })
  })
})
