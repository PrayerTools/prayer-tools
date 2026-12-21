import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { parseLink } from '@prayertools/shared/links'
import { setChampionSeries, startIntercessorSeries, stopIntercessorSeries } from '@prayertools/shared/email/series-enroll'
import { MailNotSent } from '@prayertools/shared/email/mail'
import { emailSeriesChampionJob, runEmailSeries } from '../src/series'
import type { JobContext } from '../src/jobs/registry'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, mailsTo, testCtx, testEmail, testEnv, type TestCtx, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const START = '2027-02-08'
const END = '2027-03-09'

// A subscriber praying with a campaign, started on its series on `joined`.
async function intercessor(o: { templateKey?: string, startDate?: string | null, endDate?: string | null, email?: string, joined: Date }) {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { name: 'Ramadan 2027', templateKey: o.templateKey ?? 'ramadan', startDate: o.startDate === undefined ? START : o.startDate, endDate: o.endDate === undefined ? END : o.endDate, timezone: 'America/New_York' })
  const s = await createSubscriber(env, orgId, campaignId, { email: o.email })
  await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: o.startDate ?? '2027-01-01' })
  await withOrg(env.app, orgId, async (tx) => {
    const sub = await tx.selectFrom('pt_subscription').select(['id', 'user_id', 'timezone']).where('id', '=', s.subscriptionId).executeTakeFirstOrThrow()
    const campaign = await tx.selectFrom('pt_campaign').select(['id', 'template_key', 'start_date', 'end_date', 'timezone']).where('id', '=', campaignId).executeTakeFirstOrThrow()
    await startIntercessorSeries(tx, orgId, sub, campaign, o.joined)
  })
  return { orgId, campaignId, ...s }
}

// Runs the sweep at 9:05am New York time on each day in turn and returns the subjects sent that day.
async function days(ctx: TestCtx, email: string, dates: string[]): Promise<Record<string, string[]>> {
  const out: Record<string, string[]> = {}
  for (const d of dates) {
    const before = mailsTo(ctx.mails, email).length
    ctx.setNow(new Date(`${d}T14:05:00Z`))
    await runEmailSeries(ctx, ctx.log)
    out[d] = mailsTo(ctx.mails, email).slice(before).map(m => m.subject)
  }
  return out
}

async function enrollment(orgId: string, subscriptionId: string) {
  return await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_series_enrollment').selectAll().where('subscription_id', '=', subscriptionId).executeTakeFirstOrThrow())
}

describe('email series sweep', () => {
  it('catches someone who joins during Ramadan up one email a day, skipping lead-up only emails', async () => {
    const s = await intercessor({ joined: new Date('2027-02-12T15:00:00Z') })
    const ctx = testCtx(env)
    const sent = await days(ctx, s.email, ['2027-02-12', '2027-02-13', '2027-02-14', '2027-02-15', '2027-02-16', '2027-02-17'])
    expect(sent).toEqual({
      '2027-02-12': [],
      '2027-02-13': ['Why we pray during Ramadan'],
      '2027-02-14': ['What to expect when it\'s time to pray'],
      '2027-02-15': ['Who could pray with you?'],
      '2027-02-16': ['Praying together'],
      '2027-02-17': []
    })
    const e = await enrollment(s.orgId, s.subscriptionId)
    expect(e.next_at?.toISOString()).toBe('2027-03-11T14:00:00.000Z')
    const [first] = mailsTo(ctx.mails, s.email)
    expect(first).toMatchObject({ stream: 'site', orgId: s.orgId })
    expect(first!.text?.startsWith('Hi Test,')).toBe(true)
    const stop = first!.unsubscribeUrl!.split('/x/')[1]
    expect(parseLink(stop, 'x')).toMatchObject({ subscriptionId: s.subscriptionId, orgId: s.orgId })
    const code = await withOrg(env.admin, s.orgId, tx => tx.selectFrom('pt_subscription').select('referral_code').where('id', '=', s.subscriptionId).executeTakeFirstOrThrow())
    const invite = mailsTo(ctx.mails, s.email).find(m => m.subject === 'Who could pray with you?')!
    expect(invite.text).toMatch(new RegExp(`Invite someone to pray: https?://\\S+\\?invite=${code.referral_code ?? ''}\\n`))
    const log = await withOrg(env.admin, s.orgId, tx => tx.selectFrom('pt_email_log').select('kind').where('subscription_id', '=', s.subscriptionId).execute())
    expect(log.filter(l => l.kind === 'series')).toHaveLength(4)
  })

  it('never sends an email someone already got on another site, and sends one a day across sites', async () => {
    const email = testEmail(env, 'two')
    const a = await intercessor({ templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31', email, joined: new Date('2027-05-01T15:00:00Z') })
    const b = await intercessor({ templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31', email, joined: new Date('2027-05-01T15:00:00Z') })
    const ctx = testCtx(env)
    const sent = await days(ctx, email, ['2027-05-02', '2027-05-03', '2027-05-04', '2027-05-05'])
    expect(sent).toEqual({ '2027-05-02': ['Your prayers matter'], '2027-05-03': ['Making the most of your prayer time'], '2027-05-04': ['Who could pray with you?'], '2027-05-05': ['Praying together'] })
    const sites = mailsTo(ctx.mails, email).map(m => m.orgId)
    expect(new Set(sites).size).toBe(1)
    expect([a.orgId, b.orgId]).toContain(sites[0])
  })

  it('tries a failed send once per run, and again once the claim lease runs out', async () => {
    const s = await intercessor({ joined: new Date('2027-02-12T15:00:00Z') })
    let failing = true
    let attempts = 0
    const ctx = testCtx(env, {
      sendMail: async () => {
        attempts++
        if (failing) throw new Error('provider down')
        return { status: 'queued' as const, outboxId: 'test' }
      }
    })
    ctx.setNow(new Date('2027-02-13T14:05:00Z'))
    expect(await runEmailSeries(ctx, ctx.log)).toMatchObject({ failed: 1 })
    ctx.setNow(new Date('2027-02-13T14:10:00Z'))
    await runEmailSeries(ctx, ctx.log)
    expect(attempts).toBe(1)
    failing = false
    ctx.setNow(new Date('2027-02-13T14:16:00Z'))
    expect(await runEmailSeries(ctx, ctx.log)).toMatchObject({ sent: 1 })
    expect(attempts).toBe(2)
    expect((await enrollment(s.orgId, s.subscriptionId)).claimed_at).toBeNull()
  })

  it('skips an email the mail system refuses for good, and goes on to the next', async () => {
    const s = await intercessor({ joined: new Date('2027-02-12T15:00:00Z') })
    const ctx = testCtx(env, { sendMail: async () => { throw new MailNotSent({ status: 'refused', guard: 'test', reason: 'blocked' }, false) } })
    ctx.setNow(new Date('2027-02-13T14:05:00Z'))
    expect(await runEmailSeries(ctx, ctx.log)).toMatchObject({ skipped: 1 })
    expect((await enrollment(s.orgId, s.subscriptionId)).position).toBe(1)
  })

  it('stops the series of a campaign the person left, though they still pray in another on the site', async () => {
    const s = await intercessor({ joined: new Date('2027-02-12T15:00:00Z') })
    const other = await createCampaign(env, s.orgId, { name: 'All year', templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31' })
    await addCommitment(env, s.orgId, s.subscriptionId, other, { startsOn: '2027-01-01' })
    await withOrg(env.admin, s.orgId, tx => tx.updateTable('pt_commitment').set({ left_at: new Date() }).where('subscription_id', '=', s.subscriptionId).where('campaign_id', '=', s.campaignId).execute())
    const ctx = testCtx(env)
    expect(await days(ctx, s.email, ['2027-02-13'])).toEqual({ '2027-02-13': [] })
    expect(await enrollment(s.orgId, s.subscriptionId)).toMatchObject({ next_at: null, stop_reason: 'left' })
  })

  it('stops when the person uses the stop link', async () => {
    const s = await intercessor({ joined: new Date('2027-02-12T15:00:00Z') })
    await withOrg(env.app, s.orgId, tx => stopIntercessorSeries(tx, s.subscriptionId, { surface: 'test', source: 'test' }))
    const ctx = testCtx(env)
    expect(await days(ctx, s.email, ['2027-02-13'])).toEqual({ '2027-02-13': [] })
    expect(await enrollment(s.orgId, s.subscriptionId)).toMatchObject({ next_at: null, stop_reason: 'stopped_by_person' })
    const consent = await withOrg(env.admin, s.orgId, tx => tx.selectFrom('crm_channel_consents').select(['purpose', 'status']).where('purpose', '=', 'intercessor_series').execute())
    expect(consent).toEqual([{ purpose: 'intercessor_series', status: 'opt_out' }])
  })

  it('stops a general series still running when the person starts a Ramadan series on another site', async () => {
    const email = testEmail(env, 'switch')
    const general = await intercessor({ templateKey: 'generic', startDate: '2027-01-01', endDate: '2027-12-31', email, joined: new Date('2027-01-20T15:00:00Z') })
    await intercessor({ email, joined: new Date('2027-01-25T15:00:00Z') })
    const ctx = testCtx(env)
    ctx.setNow(new Date('2027-01-26T14:05:00Z'))
    const res = await runEmailSeries(ctx, ctx.log)
    expect(res.replaced).toBe(1)
    expect(await enrollment(general.orgId, general.subscriptionId)).toMatchObject({ next_at: null, stop_reason: 'ramadan' })
  })
})

describe('email_series_champion job', () => {
  it('starts the site\'s owner on the Ramadan champion series and sends the welcome the same day from Prayer.Tools', async () => {
    const { orgId } = await createSite(env)
    const ownerEmail = testEmail(env, 'owner')
    const owner = await env.admin.insertInto('users').values({ email: ownerEmail, display_name: 'Owner Person', verified: true }).returning('id').executeTakeFirstOrThrow()
    env.users.push(owner.id)
    await env.admin.insertInto('memberships').values({ user_id: owner.id, org_id: orgId, roles: ['admin'], created_at: new Date(), updated_at: new Date() } as never).execute()
    await env.admin.insertInto('orgs').values({ slug: 'staff', name: 'Prayer.Tools', created_at: new Date(), updated_at: new Date() }).onConflict(oc => oc.column('slug').doNothing()).execute()
    const staff = await env.admin.selectFrom('orgs').select('id').where('slug', '=', 'staff').executeTakeFirstOrThrow()
    const campaignId = await createCampaign(env, orgId, { name: 'Ramadan 2027', templateKey: 'ramadan', startDate: START, endDate: END })
    const ctx = testCtx(env)
    ctx.setNow(new Date('2026-12-11T12:00:00Z'))
    const jctx = { ...ctx, saveProgress: async () => {}, progress: async () => ({}), job: { id: 'j', type: 'email_series_champion', org_id: orgId, reference_type: null, reference_id: null, payload: {}, attempts: 0, max_attempts: 3 } } as JobContext
    expect(await emailSeriesChampionJob(jctx, { orgId, campaignId, creatorId: owner.id })).toEqual({ started: 1 })
    expect(await emailSeriesChampionJob(jctx, { orgId, campaignId, creatorId: owner.id })).toEqual({ started: 0 })
    ctx.setNow(new Date('2026-12-11T14:05:00Z'))
    await runEmailSeries(ctx, ctx.log)
    const [welcome] = mailsTo(ctx.mails, ownerEmail)
    expect(welcome).toMatchObject({ stream: 'platform', orgId: staff.id, subject: 'Welcome, prayer champion' })
    expect(welcome!.text).toContain('Hi Owner,')
    expect(welcome!.unsubscribeUrl).toContain('/my/series/')
    await env.admin.deleteFrom('pt_series_enrollment').where('user_id', '=', owner.id).execute()
  })

  // A champion who owns each given site, started on the general champion series by a campaign on the first.
  async function championOf(sites: string[], now: Date) {
    const email = testEmail(env, 'champ')
    const user = await env.admin.insertInto('users').values({ email, display_name: 'Champ Person', verified: true }).returning('id').executeTakeFirstOrThrow()
    env.users.push(user.id)
    for (const orgId of sites) await env.admin.insertInto('memberships').values({ user_id: user.id, org_id: orgId, roles: ['admin'], created_at: new Date(), updated_at: new Date() } as never).execute()
    await env.admin.insertInto('orgs').values({ slug: 'staff', name: 'Prayer.Tools', created_at: new Date(), updated_at: new Date() }).onConflict(oc => oc.column('slug').doNothing()).execute()
    const campaigns = []
    for (const orgId of sites) campaigns.push(await createCampaign(env, orgId, { templateKey: 'generic', startDate: '2027-05-01', endDate: '2027-12-31' }))
    const ctx = testCtx(env)
    ctx.setNow(now)
    const jctx = { ...ctx, saveProgress: async () => {}, progress: async () => ({}), job: { id: 'j', type: 'email_series_champion', org_id: sites[0]!, reference_type: null, reference_id: null, payload: {}, attempts: 0, max_attempts: 3 } } as JobContext
    expect(await emailSeriesChampionJob(jctx, { orgId: sites[0]!, campaignId: campaigns[0]!, creatorId: user.id })).toEqual({ started: 1 })
    const enrollment = async () => await env.admin.selectFrom('pt_series_enrollment').selectAll().where('user_id', '=', user.id).executeTakeFirstOrThrow()
    return { ctx, email, user, campaigns, enrollment }
  }

  it('moves a champion\'s series to their other campaign when its own campaign is deleted', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    const champ = await championOf([a.orgId, b.orgId], new Date('2027-04-01T12:00:00Z'))
    await withOrg(env.admin, a.orgId, tx => tx.deleteFrom('pt_campaign').where('id', '=', champ.campaigns[0]!).execute())
    champ.ctx.setNow(new Date('2027-04-01T14:05:00Z'))
    await runEmailSeries(champ.ctx, champ.ctx.log)
    expect(mailsTo(champ.ctx.mails, champ.email).map(m => m.subject)).toEqual(['Welcome, prayer champion'])
    expect(await champ.enrollment()).toMatchObject({ campaign_org_id: b.orgId, campaign_id: champ.campaigns[1], stopped_at: null })
    await env.admin.deleteFrom('pt_series_enrollment').where('user_id', '=', champ.user.id).execute()
  })

  it('picks a champion\'s series up again when they turn it back on', async () => {
    const a = await createSite(env)
    const champ = await championOf([a.orgId], new Date('2027-04-01T12:00:00Z'))
    const staff = await env.admin.selectFrom('orgs').select('id').where('slug', '=', 'staff').executeTakeFirstOrThrow()
    const turn = (on: boolean) => withOrg(env.app, staff.id, tx => setChampionSeries(tx, champ.user.id, champ.email, on, { surface: 'test', source: 'test' }, new Date('2027-04-02T12:00:00Z')))
    await turn(false)
    expect(await champ.enrollment()).toMatchObject({ next_at: null, stop_reason: 'stopped_by_person' })
    await turn(true)
    expect(await champ.enrollment()).toMatchObject({ next_at: new Date('2027-04-02T12:00:00Z'), stop_reason: null, stopped_at: null })
    await env.admin.deleteFrom('pt_series_enrollment').where('user_id', '=', champ.user.id).execute()
  })

  it('stops a champion\'s series once they are no longer on any site with a campaign in that series', async () => {
    const a = await createSite(env)
    const champ = await championOf([a.orgId], new Date('2027-04-01T12:00:00Z'))
    await env.admin.deleteFrom('memberships').where('user_id', '=', champ.user.id).execute()
    champ.ctx.setNow(new Date('2027-04-01T14:05:00Z'))
    await runEmailSeries(champ.ctx, champ.ctx.log)
    expect(mailsTo(champ.ctx.mails, champ.email)).toEqual([])
    expect(await champ.enrollment()).toMatchObject({ next_at: null, stop_reason: 'no_campaign' })
    await env.admin.deleteFrom('pt_series_enrollment').where('user_id', '=', champ.user.id).execute()
  })
})
