import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { randomUUID } from 'node:crypto'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { createAnonymousAccount } from '@prayertools/shared/accounts'
import { jsonb } from '@prayertools/shared/db/json'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { coveragePercent } from '@prayertools/shared/coverage'
import { directoryReview, hideDirectoryEntry, refreshDirectoryEntry } from '@prayertools/shared/directory'
import { goalProgress } from '@prayertools/shared/stats'
import { ANONYMIZED_NAME } from '@prayertools/shared/subscriptions'
import type { HostnameStatus } from '@prayertools/shared/cloudflare'
import { maintainSessionPartitions, runRetention, partitionCutoff } from '../src/daily/retention'
import { checkDomains } from '../src/daily/domains'
import { refreshStats } from '../src/daily/stats'
import { drainJobs } from '../src/jobs/processor'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, mailsTo, testCtx, testEnv, uid, type TestEnv } from './helpers'
import { DAY } from '../src/util'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const TZ = 'America/New_York'

describe('data retention', () => {
  it('anonymizes subscriptions unsubscribed for 12 months and deletes their unused account', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const old = await createSubscriber(env, orgId, campaignId)
    const recent = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, old.subscriptionId, campaignId, { startsOn: '2025-01-01' })
    await withOrg(env.admin, orgId, async (tx) => {
      await tx.updateTable('pt_subscription').set({ status: 'unsubscribed', unsubscribed_at: new Date(Date.now() - 400 * DAY) }).where('id', '=', old.subscriptionId).execute()
      await tx.updateTable('pt_subscription').set({ status: 'unsubscribed', unsubscribed_at: new Date(Date.now() - 100 * DAY) }).where('id', '=', recent.subscriptionId).execute()
    })
    const oldSub = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('user_id').where('id', '=', old.subscriptionId).executeTakeFirstOrThrow())
    expect(oldSub.user_id).not.toBeNull()
    await env.admin.updateTable('users').set({ created: new Date(Date.now() - 500 * DAY) }).where('id', '=', oldSub.user_id!).execute()

    const ctx = testCtx(env)
    const res = await runRetention(ctx, ctx.log)
    expect(res.anonymized_unsubscribed).toBeGreaterThanOrEqual(1)

    const after = await withOrg(env.admin, orgId, async tx => ({
      sub: await tx.selectFrom('pt_subscription').selectAll().where('id', '=', old.subscriptionId).executeTakeFirstOrThrow(),
      contact: await tx.selectFrom('records_entries').selectAll().where('id', '=', old.contactId).executeTakeFirstOrThrow(),
      channels: await tx.selectFrom('crm_contact_channels').select('id').where('record_id', '=', old.contactId).execute(),
      address: await tx.selectFrom('crm_channels').select('id').where('normalized_value', '=', old.email).execute(),
      commitments: await tx.selectFrom('pt_commitment').select('id').where('subscription_id', '=', old.subscriptionId).execute(),
      consentValues: await tx.selectFrom('crm_consent_events').select('channel_value').where('channel_value', '=', old.email).execute(),
      recent: await tx.selectFrom('pt_subscription').selectAll().where('id', '=', recent.subscriptionId).executeTakeFirstOrThrow()
    }))
    expect(after.sub.anonymized_at).not.toBeNull()
    expect(after.sub.user_id).toBeNull()
    expect(after.contact.user_id).toBeNull()
    expect(after.sub.status).toBe('unsubscribed')
    expect(after.contact.name).toBe(ANONYMIZED_NAME)
    expect(after.contact.data).toEqual({})
    expect(after.channels).toHaveLength(0)
    expect(after.address).toHaveLength(0)
    expect(after.commitments).toHaveLength(0)
    expect(after.consentValues).toHaveLength(0)
    expect(after.recent.anonymized_at).toBeNull()
    const account = await env.admin.selectFrom('users').select('id').where('id', '=', oldSub.user_id!).executeTakeFirst()
    expect(account).toBeUndefined()
    // It still counts in the signup stats.
    const signups = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_stat_daily').select('value').where('metric', '=', 'signups').execute())
    expect(signups.reduce((n, r) => n + Number(r.value), 0)).toBe(2)
  })

  it('anonymizes every intercessor of a site archived for 12 months', async () => {
    const { orgId } = await createSite(env, { status: 'archived', archivedAt: new Date(Date.now() - 400 * DAY) })
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const a = await createSubscriber(env, orgId, campaignId)
    const ctx = testCtx(env)
    await runRetention(ctx, ctx.log)
    const row = await withOrg(env.admin, orgId, async tx => ({
      sub: await tx.selectFrom('pt_subscription').select('anonymized_at').where('id', '=', a.subscriptionId).executeTakeFirstOrThrow(),
      site: await tx.selectFrom('pt_site').select('anonymized_at').executeTakeFirstOrThrow()
    }))
    expect(row.sub.anonymized_at).not.toBeNull()
    expect(row.site.anonymized_at).not.toBeNull()
  })

  it('drops raw events after 90 days, visitor days after 7, old session partitions, and expired account codes', async () => {
    const { orgId } = await createSite(env)
    await withOrg(env.admin, orgId, async (tx) => {
      await tx.insertInto('pt_event').values([
        { campaign_id: null, type: 'old', created_at: new Date(Date.now() - 100 * DAY) },
        { campaign_id: null, type: 'new', created_at: new Date(Date.now() - 10 * DAY) }
      ]).execute()
      await tx.insertInto('pt_stat_visitor_day').values([
        { day: addDays(todayIn('UTC'), -8), visitor_hash: 'a' },
        { day: todayIn('UTC'), visitor_hash: 'b' }
      ]).execute()
    })
    const userId = await createAnonymousAccount(env.admin)
    env.accounts.push(userId)
    await env.admin.updateTable('users').set({ created: new Date(Date.now() - 500 * DAY) }).where('id', '=', userId).execute()
    await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: uid() }).execute()
    await env.admin.insertInto('pt_auth_code').values([
      { user_id: userId, purpose: 'sign_in', code_hash: uid(), expires_at: new Date(Date.now() - 2 * DAY) },
      { user_id: userId, purpose: 'sign_in', code_hash: uid(), expires_at: new Date(Date.now() + 3600_000) }
    ]).execute()
    await sql`CREATE TABLE IF NOT EXISTS pt_prayer_session_200001 PARTITION OF pt_prayer_session FOR VALUES FROM ('2000-01-01') TO ('2000-02-01')`.execute(env.admin)

    const ctx = testCtx(env)
    const res = await runRetention(ctx, ctx.log)
    expect(res.partitions_dropped).toBeGreaterThanOrEqual(1)
    const events = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_event').select('type').execute())
    expect(events.map(e => e.type)).toEqual(['new'])
    const days = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_stat_visitor_day').select('visitor_hash').execute())
    expect(days.map(d => d.visitor_hash)).toEqual(['b'])
    const part = await sql<{ r: string | null }>`select to_regclass('pt_prayer_session_200001')::text as r`.execute(env.admin)
    expect(part.rows[0]!.r).toBeNull()
    const future = new Date()
    future.setUTCMonth(future.getUTCMonth() + 2)
    const ahead = `pt_prayer_session_${future.getUTCFullYear()}${String(future.getUTCMonth() + 1).padStart(2, '0')}`
    const exists = await sql<{ r: string | null }>`select to_regclass(${ahead})::text as r`.execute(env.admin)
    expect(exists.rows[0]!.r).toBe(ahead)
    const codes = await env.admin.selectFrom('pt_auth_code').select('id').where('user_id', '=', userId).execute()
    expect(codes).toHaveLength(1)
    // An account with a device is kept.
    expect(await env.admin.selectFrom('users').select('id').where('id', '=', userId).executeTakeFirst()).toBeDefined()
  })

  it('deletes signup requests nobody confirmed in time', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const sub = await createSubscriber(env, orgId, campaignId)
    await withOrg(env.admin, orgId, tx => tx.insertInto('pt_signup_request').values([
      { subscription_id: sub.subscriptionId, campaign_id: campaignId, token_hash: uid(), request: jsonb({ kept: false }), expires_at: new Date(Date.now() - 1000) },
      { subscription_id: sub.subscriptionId, campaign_id: campaignId, token_hash: uid(), request: jsonb({ kept: true }), expires_at: new Date(Date.now() + 3600_000) }
    ]).execute())

    const ctx = testCtx(env)
    const res = await runRetention(ctx, ctx.log)
    expect(res.signup_requests_deleted).toBeGreaterThanOrEqual(1)
    const left = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_signup_request').select('request').execute())
    expect(left.map(r => r.request)).toEqual([{ kept: true }])
  })

  it('sums a campaign\'s sessions into its daily stats before their partition is dropped', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { timezone: 'UTC' })
    await sql`CREATE TABLE IF NOT EXISTS pt_prayer_session_200003 PARTITION OF pt_prayer_session FOR VALUES FROM ('2000-03-01') TO ('2000-04-01')`.execute(env.admin)
    await withOrg(env.admin, orgId, tx => tx.insertInto('pt_prayer_session').values([
      { id: randomUUID(), campaign_id: campaignId, source: 'porch', started_at: new Date('2000-03-15T10:00:00Z'), last_ping_at: new Date('2000-03-15T10:00:00Z'), seconds: 120 },
      { id: randomUUID(), campaign_id: campaignId, source: 'porch', started_at: new Date('2000-03-15T11:00:00Z'), last_ping_at: new Date('2000-03-15T11:00:00Z'), seconds: 60 }
    ]).execute())
    const ctx = testCtx(env)
    await runRetention(ctx, ctx.log)
    const rows = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_stat_daily').select(['day', 'metric', 'value']).where('campaign_id', '=', campaignId).orderBy('metric').execute())
    expect(rows.map(r => [String(r.day), r.metric, Number(r.value)])).toEqual([['2000-03-15', 'prayer_seconds', 180], ['2000-03-15', 'prayers', 2]])
    const left = await sql<{ n: number }>`select count(*)::int as n from pg_class where relname = 'pt_prayer_session_200003'`.execute(env.admin)
    expect(left.rows[0]!.n).toBe(0)
  })

  it('keeps a partition until its sessions are summed', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { timezone: 'UTC' })
    await sql`CREATE TABLE IF NOT EXISTS pt_prayer_session_200004 PARTITION OF pt_prayer_session FOR VALUES FROM ('2000-04-01') TO ('2000-05-01')`.execute(env.admin)
    await withOrg(env.admin, orgId, tx => tx.insertInto('pt_prayer_session').values(
      { id: randomUUID(), campaign_id: campaignId, source: 'porch', started_at: new Date('2000-04-15T10:00:00Z'), last_ping_at: new Date('2000-04-15T10:00:00Z'), seconds: 120 }
    ).execute())
    const setTimezone = (timezone: string) => withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({ timezone }).where('id', '=', campaignId).execute())
    const partitions = async () => (await sql<{ n: number }>`select count(*)::int as n from pg_class where relname = 'pt_prayer_session_200004'`.execute(env.admin)).rows[0]!.n
    const ctx = testCtx(env)

    // A timezone nothing can read makes the campaign's sum fail.
    await setTimezone('Not/A_Zone')
    await maintainSessionPartitions(ctx, ctx.log)
    expect(await partitions()).toBe(1)
    expect(ctx.logs.some(l => l.msg === 'retention.partition_stats_failed')).toBe(true)

    await setTimezone('UTC')
    await maintainSessionPartitions(ctx, ctx.log)
    expect(await partitions()).toBe(0)
    const rows = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_stat_daily').select(['metric', 'value']).where('campaign_id', '=', campaignId).orderBy('metric').execute())
    expect(rows.map(r => [r.metric, Number(r.value)])).toEqual([['prayer_seconds', 120], ['prayers', 1]])
  })

  it('computes the partition cutoff 24 months back', () => {
    expect(partitionCutoff(new Date('2026-09-28T00:00:00Z'))).toBe('202409')
    expect(partitionCutoff(new Date('2026-01-05T00:00:00Z'))).toBe('202401')
  })
})

describe('custom-domain health check', () => {
  it('activates, fails (alerting the admins once) and recovers', async () => {
    const { orgId, slug } = await createSite(env)
    const user = await env.admin.insertInto('users').values({ email: `owner-${uid()}@test.example`, display_name: 'Owner', created: new Date(), updated: new Date() }).returning(['id', 'email']).executeTakeFirstOrThrow()
    env.users.push(user.id)
    await env.admin.insertInto('memberships').values({ user_id: user.id, org_id: orgId, roles: sql`'{admin}'::text[]`, created_at: new Date(), updated_at: new Date() }).execute()
    const hostname = `pray-${uid()}.example.org`
    const domain = await env.admin.insertInto('pt_site_domain').values({ org_id: orgId, hostname }).returning('id').executeTakeFirstOrThrow()
    let next: HostnameStatus['status'] = 'active'
    const ctx = testCtx(env, { hostnameStatus: async (h: string) => ({ id: null, status: h === hostname ? next : 'pending', records: [], detail: 'mock' }) })
    const row = () => env.admin.selectFrom('pt_site_domain').selectAll().where('id', '=', domain.id).executeTakeFirstOrThrow()

    await checkDomains(ctx, ctx.log)
    let d = await row()
    expect(d.status).toBe('active')
    expect(d.activated_at).not.toBeNull()

    next = 'pending'
    await checkDomains(ctx, ctx.log)
    d = await row()
    expect(d.status).toBe('failing')
    expect(d.failing_since).not.toBeNull()
    expect(d.alerted_at).not.toBeNull()
    await checkDomains(ctx, ctx.log)
    const alerts = await env.admin.selectFrom('pt_job').select('id').where('type', '=', 'domain_alert').where('org_id', '=', orgId).execute()
    expect(alerts).toHaveLength(1)

    await drainJobs(ctx, ctx.log)
    const mail = mailsTo(ctx.mails, user.email!)
    expect(mail).toHaveLength(1)
    expect(mail[0]!.subject).toContain(hostname)
    expect(mail[0]!.text).toContain(`http://${slug}.localhost:3380`)

    next = 'active'
    await checkDomains(ctx, ctx.log)
    d = await row()
    expect(d.status).toBe('active')
    expect(d.failing_since).toBeNull()
    expect(d.alerted_at).toBeNull()
  })

  it('without a Cloudflare token checks DNS: a hostname with no CNAME stays pending', async () => {
    const { orgId } = await createSite(env)
    const hostname = `nothing-${uid()}.invalid`
    await env.admin.insertInto('pt_site_domain').values({ org_id: orgId, hostname }).execute()
    const ctx = testCtx(env)
    await checkDomains(ctx, ctx.log)
    const d = await env.admin.selectFrom('pt_site_domain').selectAll().where('hostname', '=', hostname).executeTakeFirstOrThrow()
    expect(d.status).toBe('pending')
    expect(d.last_checked_at).not.toBeNull()
    expect(d.verification).toMatchObject({ detail: 'no-cname' })
  })

  it('leaves addresses on a legacy site host alone', async () => {
    const { orgId } = await createSite(env)
    const hostname = `kept-${uid()}.legacy.example`
    await env.admin.insertInto('pt_site_domain').values({ org_id: orgId, hostname, status: 'active', activated_at: new Date() }).execute()
    const ctx = testCtx(env, { hostnameStatus: async () => ({ id: null, status: 'pending', records: [], detail: 'mock' }) })
    process.env.PT_LEGACY_SITE_HOSTS = 'legacy.example'
    try {
      await checkDomains(ctx, ctx.log)
    } finally {
      delete process.env.PT_LEGACY_SITE_HOSTS
    }
    const d = await env.admin.selectFrom('pt_site_domain').selectAll().where('hostname', '=', hostname).executeTakeFirstOrThrow()
    expect(d.status).toBe('active')
    expect(d.last_checked_at).toBeNull()
    expect(d.alerted_at).toBeNull()
  })
})

describe('stats refresh', () => {
  it('updates the directory entry of an active site and caches coverage of a long 24/7 campaign', async () => {
    const { orgId, slug } = await createSite(env, { languages: ['fr', 'en'] })
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { name: 'Year of prayer', goal: 'coverage', startDate: addDays(today, -10), endDate: addDays(today, 80) })
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_campaign').set({
      description: jsonb({ source: 'en', values: { en: 'A year of prayer', fr: 'Une année de prière' } }),
      branding: jsonb({ image_url: 'https://img.test.example/hero.jpg' })
    }).where('id', '=', campaignId).execute())
    for (let i = 0; i < 2; i++) {
      const s = await createSubscriber(env, orgId, campaignId)
      await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -10), endsOn: addDays(today, 80), time: i ? '10:00' : '09:00', durationMin: 30 })
    }
    await env.admin.insertInto('pt_directory_entry').values({ org_id: orgId, slug, name: 'Test', description: 'Old', image_url: 'https://img.test.example/old.jpg', status: 'listed', updated_at: new Date() }).execute()
    const ctx = testCtx(env)
    await refreshStats(ctx, ctx.log)
    const entry = await env.admin.selectFrom('pt_directory_entry').selectAll().where('org_id', '=', orgId).executeTakeFirstOrThrow()
    expect(entry.people_count).toBe(2)
    expect(entry.campaign_name).toBe('Year of prayer')
    expect(entry.campaign_starts_on).toBe(addDays(today, -10))
    expect(entry.description).toBe('Une année de prière')
    expect(entry.image_url).toBe('https://img.test.example/hero.jpg')
    const cache = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_coverage_cache').selectAll().where('campaign_id', '=', campaignId).executeTakeFirstOrThrow())
    expect(cache.slots.length).toBeGreaterThan(90 * 90)
    expect(cache.slots.filter(n => n > 0).length).toBeGreaterThan(0)
  })

  it('puts a site\'s campaign for the coming Ramadan on its directory entry, beside its main campaign', async () => {
    const { orgId, slug } = await createSite(env)
    const main = await createCampaign(env, orgId, { name: 'All year', startDate: '2026-06-01', endDate: '2027-06-01' })
    const ramadan = await createCampaign(env, orgId, { name: 'Ramadan 2027', goal: 'coverage', startDate: '2027-02-08', endDate: '2027-03-09' })
    await env.admin.updateTable('pt_campaign').set({ kind: 'side', template_key: 'ramadan', place_country: 'NE' }).where('id', '=', ramadan).execute()
    const s = await createSubscriber(env, orgId, ramadan)
    await addCommitment(env, orgId, s.subscriptionId, ramadan, { startsOn: '2027-02-08', endsOn: '2027-03-09', time: '09:00', durationMin: 30 })
    await env.admin.insertInto('pt_directory_entry').values({ org_id: orgId, slug, name: 'Test', status: 'requested', updated_at: new Date() }).execute()
    const ctx = testCtx(env)
    const entry = async (now: string) => {
      ctx.setNow(new Date(now))
      await refreshStats(ctx, ctx.log)
      return await env.admin.selectFrom('pt_directory_entry').selectAll().where('org_id', '=', orgId).executeTakeFirstOrThrow()
    }
    const before = await entry('2027-01-10T12:00:00Z')
    expect(before.campaign_name).toBe('All year')
    expect(before.ramadan).toMatchObject({ year: 2027, name: 'Ramadan 2027', country: 'NE', people: 1, minutes: 900 })
    expect(before.ramadan?.url).toMatch(new RegExp(`^https?://${slug}\\..+/.+`))
    expect((await entry('2027-04-10T12:00:00Z')).ramadan).toMatchObject({ year: 2027, minutes: 900 })
    await env.admin.deleteFrom('pt_campaign').where('id', '=', main).execute()
  })

  it('fills in one site\'s entry on request, from that site\'s campaigns only', async () => {
    const now = new Date('2027-01-10T12:00:00Z')
    const other = await createSite(env)
    await createCampaign(env, other.orgId, { name: 'Another site', startDate: '2027-02-08', endDate: '2027-03-09', templateKey: 'ramadan' })
    const { orgId, slug } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { name: 'Ours', goal: 'coverage', startDate: '2027-02-08', endDate: '2027-03-09', templateKey: 'ramadan' })
    const s = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: '2027-02-08', endsOn: '2027-03-09', durationMin: 30 })
    await env.admin.insertInto('pt_directory_entry').values({ org_id: orgId, slug, name: 'Test', status: 'unlisted', updated_at: now }).execute()
    expect(await withOrg(env.app, orgId, tx => refreshDirectoryEntry(tx, orgId, now))).toBe(false)
    await env.admin.updateTable('pt_directory_entry').set({ status: 'listed' }).where('org_id', '=', orgId).execute()
    expect(await withOrg(env.app, orgId, tx => refreshDirectoryEntry(tx, orgId, now))).toBe(true)
    const entry = await env.admin.selectFrom('pt_directory_entry').selectAll().where('org_id', '=', orgId).executeTakeFirstOrThrow()
    expect(entry).toMatchObject({ campaign_name: 'Ours', people_count: 1, ramadan: { year: 2027, name: 'Ours', people: 1, minutes: 900 } })
  })

  it('leaves a campaign that is not from the Ramadan template off the Ramadan listing', async () => {
    const { orgId, slug } = await createSite(env)
    await createCampaign(env, orgId, { name: 'Church plant', startDate: '2027-02-08', endDate: '2027-03-09' })
    await env.admin.insertInto('pt_directory_entry').values({ org_id: orgId, slug, name: 'Test', status: 'listed', updated_at: new Date() }).execute()
    const ctx = testCtx(env)
    ctx.setNow(new Date('2027-01-10T12:00:00Z'))
    await env.admin.updateTable('pt_campaign').set({ updated_at: new Date('2027-01-10T11:00:00Z') }).where('org_id', '=', orgId).execute()
    await refreshStats(ctx, ctx.log)
    const entry = await env.admin.selectFrom('pt_directory_entry').selectAll().where('org_id', '=', orgId).executeTakeFirstOrThrow()
    expect(entry.campaign_name).toBe('Church plant')
    expect(entry.ramadan).toBeNull()
  })

  it('works out the coming year of a 24/7 campaign that runs for many, for the cache and the goal alike', async () => {
    const { orgId } = await createSite(env)
    const ctx = testCtx(env)
    const today = todayIn(TZ, ctx.now())
    const campaignId = await createCampaign(env, orgId, { goal: 'coverage', startDate: addDays(today, -400), endDate: '9999-12-31' })
    const s = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -400), time: '09:00', durationMin: 60 })
    await refreshStats(ctx, ctx.log)
    const cache = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_coverage_cache').selectAll().where('campaign_id', '=', campaignId).executeTakeFirstOrThrow())
    // 366 days of 15-minute slots, give or take an hour of clock changes; an hour of each day is covered.
    expect(Math.abs(cache.slots.length - 366 * 96)).toBeLessThanOrEqual(4)
    expect(cache.slots.filter(n => n > 0)).toHaveLength(366 * 4)
    const progress = await withOrg(env.app, orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()
      return await goalProgress(tx, campaign, 15, ctx.now())
    })
    expect(progress).toMatchObject({ goal: 'coverage', people: 1, value: coveragePercent(cache.slots) })
  })
})

describe('directory review', () => {
  const today = todayIn(TZ)

  async function requestedSite(o: { startDate?: string, status?: 'draft' | 'published', days?: number, draftDays?: number, people?: number, listing?: 'requested' | 'listed' } = {}) {
    const { orgId, slug } = await createSite(env, { languages: ['fr', 'en'], status: o.status })
    const startDate = o.startDate ?? addDays(today, -5)
    const campaignId = await createCampaign(env, orgId, { startDate, endDate: addDays(startDate, 9), templateKey: 'ramadan' })
    await withOrg(env.admin, orgId, async (tx) => {
      const lib = await tx.insertInto('pt_site_library').values({ title: 'Days', cadence: 'daily' }).returning('id').executeTakeFirstOrThrow()
      await tx.insertInto('pt_campaign_library').values({ campaign_id: campaignId, site_library_id: lib.id }).execute()
      const days = o.days ?? 7
      for (let day = 1; day <= days + (o.draftDays ?? 0); day++) {
        await tx.insertInto('pt_site_entry').values({ site_library_id: lib.id, day, language: 'fr', content: jsonb({ type: 'doc', content: [] }), draft: day > days }).execute()
      }
    })
    for (let i = 0; i < (o.people ?? 1); i++) {
      const s = await createSubscriber(env, orgId, campaignId)
      await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: startDate })
    }
    await env.admin.insertInto('pt_directory_entry').values({ org_id: orgId, slug, name: 'Test', status: o.listing ?? 'requested', requested_at: new Date(), updated_at: new Date() }).execute()
    return orgId
  }
  const review = async (orgId: string) => (await directoryReview(env.admin)).find(e => e.org_id === orgId)!

  it('is ready with an active campaign, published prayer content and someone signed up', async () => {
    const entry = await review(await requestedSite({ draftDays: 2 }))
    expect(entry).toMatchObject({ ready: true, languages: ['fr', 'en'] })
    expect(entry.campaign).toMatchObject({
      status: 'active', start_date: addDays(today, -5), end_date: addDays(today, 4), template_key: 'ramadan', type: 'fixed', goal: 'people', people: 1,
      content_entries: 7, content_until: addDays(today, 1)
    })
  })

  it('is ready with an upcoming campaign that has published prayer content, before anyone signs up', async () => {
    const entry = await review(await requestedSite({ startDate: addDays(today, 3), people: 0 }))
    expect(entry).toMatchObject({ ready: true, campaign: { status: 'upcoming', people: 0 } })
  })

  it('dates the latest prayer content no later than the campaign\'s end', async () => {
    expect((await review(await requestedSite({ days: 20 }))).campaign?.content_until).toBe(addDays(today, 4))
  })

  it.each([
    ['an upcoming campaign has no prayer content', { startDate: addDays(today, 3), days: 0 }],
    ['the campaign has ended', { startDate: addDays(today, -30) }],
    ['its prayer content is all drafts', { days: 0, draftDays: 3 }],
    ['nobody has signed up to an active campaign', { people: 0 }],
    ['the site is not published', { status: 'draft' as const }],
    ['it is already listed', { listing: 'listed' as const }]
  ])('is not ready when %s', async (_, opts) => {
    expect((await review(await requestedSite(opts))).ready).toBe(false)
  })

  describe('hidden until updated', () => {
    const hour = 60 * 60 * 1000
    // Hidden an hour from now, after everything the setup wrote.
    async function hiddenSite() {
      const orgId = await requestedSite()
      const at = new Date(Date.now() + hour)
      await withOrg(env.app, orgId, tx => hideDirectoryEntry(tx, orgId, null, at))
      return { orgId, later: new Date(at.getTime() + hour) }
    }

    it('leaves the review, unlisted, and stays out while only sign-ups, an ended campaign and platform libraries change', async () => {
      const { orgId, later } = await hiddenSite()
      const old = await createCampaign(env, orgId, { startDate: '2026-01-01', endDate: '2026-01-20' })
      const lib = await env.admin.insertInto('pt_library').values({ title: 'Platform', cadence: 'daily', source_language: 'en', license: 'own', published_at: later, created_at: new Date(), updated_at: later }).returning('id').executeTakeFirstOrThrow()
      await withOrg(env.admin, orgId, async (tx) => {
        await tx.updateTable('pt_campaign').set({ ended_at: later, updated_at: later }).where('id', '=', old).execute()
        await tx.updateTable('pt_subscription').set({ updated_at: later }).execute()
        await tx.insertInto('pt_site_library').values({ title: 'Followed', cadence: 'daily', library_id: lib.id }).execute()
      })
      const entry = await review(orgId)
      await withOrg(env.admin, orgId, tx => tx.deleteFrom('pt_site_library').where('library_id', '=', lib.id).execute())
      await env.admin.deleteFrom('pt_library').where('id', '=', lib.id).execute()
      expect(entry).toMatchObject({ status: 'requested', hidden: true, edited_since_hidden: false, ready: false })
    })

    it.each(['pt_site', 'pt_campaign', 'pt_site_entry'] as const)('comes back when the team edits %s', async (table) => {
      const { orgId, later } = await hiddenSite()
      await env.admin.updateTable(table).set({ updated_at: later }).where('org_id', '=', orgId).execute()
      const entry = await review(orgId)
      expect(entry).toMatchObject({ hidden: false, edited_since_hidden: true, ready: true })
      expect(entry.last_edited_at).toEqual(later)
    })

    it('comes back when the team asks again', async () => {
      const { orgId, later } = await hiddenSite()
      await env.admin.updateTable('pt_directory_entry').set({ requested_at: later }).where('org_id', '=', orgId).execute()
      expect(await review(orgId)).toMatchObject({ hidden: false, edited_since_hidden: false, ready: true })
    })
  })

  it('keeps a site with no published campaign, without one', async () => {
    const { orgId, slug } = await createSite(env)
    await createCampaign(env, orgId, { published: false })
    await env.admin.insertInto('pt_directory_entry').values({ org_id: orgId, slug, name: 'Test', status: 'requested', updated_at: new Date() }).execute()
    expect(await review(orgId)).toMatchObject({ campaign: null, ready: false })
  })
})
