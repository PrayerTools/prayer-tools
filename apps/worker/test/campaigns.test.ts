import { sql } from 'kysely'
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { campaignSeries } from '@prayertools/shared/campaigns'
import { landingStories } from '@prayertools/shared/landing'
import { addDays, todayIn } from '@prayertools/shared/dates'
import { jsonb } from '@prayertools/shared/db/json'
import { suppress } from '@prayertools/shared/email/suppression'
import { emailHash } from '@prayertools/shared/tokens'
import { makeText } from '@prayertools/shared/translatable'
import { endCampaign } from '@prayertools/shared/campaign-end'
import { peopleCount } from '@prayertools/shared/stats'
import { refreshReminders, updateCommitment } from '@prayertools/shared/subscriptions'
import { normalizeCampaign } from '@prayertools/shared/campaigns'
import { openEntry } from '@prayertools/shared/progress'
import { contentLength, dayContent } from '@prayertools/shared/content'
import { closeEndedCampaigns, completePersonalStart } from '../src/daily/campaigns'
import { drainJobs } from '../src/jobs/processor'
import { THANK_YOU_BATCH } from '../src/jobs/thank-you'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, makeJobsDue, mailsTo, testCtx, testEnv, type CampaignOpts, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const TZ = 'America/New_York'

async function jobsOf(orgId: string) {
  return await env.admin.selectFrom('pt_job').selectAll().where('org_id', '=', orgId).orderBy('id').execute()
}

describe('end of a shared-calendar campaign', () => {
  it('closes the campaign, queues one thank-you and emails every intercessor except unsubscribed, unverified and suppressed', async () => {
    const { orgId } = await createSite(env, { languages: ['en', 'fr'] })
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, {
      name: 'Lent',
      startDate: addDays(today, -20),
      endDate: addDays(today, -1),
      endMessage: { source: 'en', values: { en: 'See you next year!', fr: 'À l\'année prochaine !' } },
      cta: { label: makeText('en', 'Join the next one'), url: 'https://example.org/next' }
    })
    const a = await createSubscriber(env, orgId, campaignId)
    const fr = await createSubscriber(env, orgId, campaignId, { language: 'fr' })
    const unsub = await createSubscriber(env, orgId, campaignId, { status: 'unsubscribed' })
    const unverified = await createSubscriber(env, orgId, campaignId, { verified: false })
    const suppressed = await createSubscriber(env, orgId, campaignId)
    const inactive = await createSubscriber(env, orgId, campaignId, { status: 'inactive' })
    for (const s of [a, fr, unsub, unverified, suppressed, inactive]) {
      await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -20), endsOn: addDays(today, -1) })
    }
    await withOrg(env.admin, orgId, tx => tx.insertInto('pt_person_total').values({ campaign_id: campaignId, subscription_id: a.subscriptionId, prayers: 3, seconds: 1800 }).execute())
    await suppress(env.admin, suppressed.email, 'complaint', null, 'test')
    try {
      const ctx = testCtx(env)
      const res = await closeEndedCampaigns(ctx, ctx.log)
      expect(res.closed).toBeGreaterThanOrEqual(1)
      const again = await closeEndedCampaigns(ctx, ctx.log)
      expect(again.closed).toBe(0)
      const jobs = await jobsOf(orgId)
      expect(jobs.map(j => j.type)).toEqual(['thank_you'])
      const campaign = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_campaign').select('ended_at').where('id', '=', campaignId).executeTakeFirstOrThrow())
      expect(campaign.ended_at).not.toBeNull()

      await drainJobs(ctx, ctx.log)
      expect(mailsTo(ctx.mails, a.email)).toHaveLength(1)
      expect(mailsTo(ctx.mails, inactive.email)).toHaveLength(1)
      expect(mailsTo(ctx.mails, unsub.email)).toHaveLength(0)
      expect(mailsTo(ctx.mails, unverified.email)).toHaveLength(0)
      expect(mailsTo(ctx.mails, suppressed.email)).toHaveLength(0)
      const mail = mailsTo(ctx.mails, a.email)[0]!
      expect(mail.subject).toContain('Thank you for praying')
      expect(mail.text).toContain('Lent has come to an end')
      expect(mail.text).toContain('You prayed 3 times, for 30 minutes in all.')
      expect(mail.text).toContain('See you next year!')
      expect(mail.text).toContain('Join the next one: https://example.org/next')
      expect(mail.text).toMatch(/See how everyone prayed together, and share a story from your prayer times\. Visit the campaign page: https?:\/\/[^\s/]+\/\n/)
      expect(mail).toMatchObject({ stream: 'site', orgId })
      const frMail = mailsTo(ctx.mails, fr.email)[0]!
      expect(frMail.subject).toContain('Merci')
      expect(frMail.text).toContain('À l\'année prochaine !')
      expect(frMail.text).toMatch(/Voir la page de la campagne: https?:\/\/[^\s/]+\/fr\n/)
      const done = await jobsOf(orgId)
      expect(done[0]!.status).toBe('completed')
      expect(done[0]!.result).toMatchObject({ sent: 3, skipped: 1 })
    } finally {
      await sql`delete from mail_suppressions where address_hash = ${emailHash(suppressed.email)}`.execute(env.admin)
    }
  })

  it('a thank-you retried after a failed send never emails anyone twice', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -10), endDate: addDays(today, -1) })
    const people = []
    for (let i = 0; i < THANK_YOU_BATCH + 5; i++) {
      const s = await createSubscriber(env, orgId, campaignId)
      await addCommitment(env, orgId, s.subscriptionId, campaignId, { startsOn: addDays(today, -10), endsOn: addDays(today, -1) })
      people.push(s)
    }
    let calls = 0
    const sent: string[] = []
    const ctx = testCtx(env, {
      sendMail: async (m) => {
        calls++
        if (calls === THANK_YOU_BATCH + 3) throw new Error('provider hiccup')
        sent.push(m.to)
        return { status: 'queued' as const, outboxId: 'test' }
      }
    })
    await closeEndedCampaigns(ctx, ctx.log)
    await drainJobs(ctx, ctx.log)
    expect((await jobsOf(orgId))[0]!.status).toBe('pending')
    await makeJobsDue(env)
    await drainJobs(ctx, ctx.log)
    const job = (await jobsOf(orgId))[0]!
    expect(job.status).toBe('completed')
    expect(sent.sort()).toEqual(people.map(p => p.email).sort())
  })

  it('does not close campaigns before their end date has passed in their timezone', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -5), endDate: today })
    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)
    const c = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_campaign').select('ended_at').where('id', '=', campaignId).executeTakeFirstOrThrow())
    expect(c.ended_at).toBeNull()
    expect(await jobsOf(orgId)).toHaveLength(0)
  })

  it('leaves draft campaigns open', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -10), endDate: addDays(today, -2), published: false })
    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)
    const c = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_campaign').select('ended_at').where('id', '=', campaignId).executeTakeFirstOrThrow())
    expect(c.ended_at).toBeNull()
    expect(await jobsOf(orgId)).toHaveLength(0)
  })
})

describe('a campaign ended by hand', () => {
  const HOUR = 3600_000

  async function campaignRow(orgId: string, id: string) {
    return await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_campaign').selectAll().where('id', '=', id).executeTakeFirstOrThrow())
  }
  async function commitmentRow(orgId: string, id: string) {
    return await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select(['next_reminder_utc', 'finished_at']).where('id', '=', id).executeTakeFirstOrThrow())
  }

  it('ends an ongoing campaign, clears its reminders and queues one thank-you; a second call queues nothing more', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { name: 'Everyday', startDate: addDays(today, -40), endMode: 'none' })
    const other = await createCampaign(env, orgId, { name: 'Ramadan', kind: 'side', startDate: addDays(today, -3), endDate: addDays(today, 10) })
    const a = await createSubscriber(env, orgId, campaignId)
    const b = await createSubscriber(env, orgId, campaignId)
    const cid = await addCommitment(env, orgId, a.subscriptionId, campaignId, { startsOn: addDays(today, -40), next: new Date(Date.now() + HOUR) })
    await addCommitment(env, orgId, b.subscriptionId, campaignId, { startsOn: addDays(today, -10), next: new Date(Date.now() + HOUR) })
    const elsewhere = await addCommitment(env, orgId, a.subscriptionId, other, { startsOn: addDays(today, -3), endsOn: addDays(today, 10), next: new Date(Date.now() + HOUR) })
    const ctx = testCtx(env)

    expect((await closeEndedCampaigns(ctx, ctx.log)).closed).toBe(0)
    expect((await campaignRow(orgId, campaignId)).ended_at).toBeNull()

    expect(await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))).toEqual({ ended: true, queued: true })
    const ended = await campaignRow(orgId, campaignId)
    expect(ended.ended_at).not.toBeNull()
    expect(ended.end_mode).toBe('none')
    expect(ended.end_date).toBeNull()
    expect((await commitmentRow(orgId, cid)).next_reminder_utc).toBeNull()
    expect((await commitmentRow(orgId, elsewhere)).next_reminder_utc).not.toBeNull()
    expect((await jobsOf(orgId)).map(j => j.type)).toEqual(['thank_you'])

    expect(await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))).toEqual({ ended: false, queued: false })
    expect((await campaignRow(orgId, campaignId)).ended_at).toEqual(ended.ended_at)
    expect(await jobsOf(orgId)).toHaveLength(1)

    await drainJobs(ctx, ctx.log)
    expect(await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))).toEqual({ ended: false, queued: false })
    expect(await jobsOf(orgId)).toHaveLength(1)
    expect(mailsTo(ctx.mails, a.email)).toHaveLength(1)
    expect(mailsTo(ctx.mails, b.email)).toHaveLength(1)
    expect(mailsTo(ctx.mails, a.email)[0]!.text).toContain('Everyday has come to an end')
  })

  it('queues no thank-you while the site is not published', async () => {
    const { orgId } = await createSite(env, { status: 'draft' })
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(todayIn(TZ), -5), endMode: 'none' })
    expect(await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))).toEqual({ ended: true, queued: false })
    expect(await jobsOf(orgId)).toHaveLength(0)
  })

  it('ends a fixed-date campaign early, and the end-date sweep leaves it alone afterwards', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -5), endDate: addDays(today, -1) })
    const early = await createCampaign(env, orgId, { kind: 'side', startDate: addDays(today, -5), endDate: addDays(today, 5) })
    await withOrg(env.app, orgId, tx => endCampaign(tx, early))
    const ctx = testCtx(env)
    expect((await closeEndedCampaigns(ctx, ctx.log)).closed).toBeGreaterThanOrEqual(1)
    expect((await campaignRow(orgId, campaignId)).ended_at).not.toBeNull()
    expect((await campaignRow(orgId, early)).end_date).toBe(addDays(today, 5))
    const jobs = await jobsOf(orgId)
    expect(jobs.map(j => (j.payload as { campaignId: string }).campaignId).sort()).toEqual([campaignId, early].sort())
  })

  it('keeps reminders off when the person changes their prayer time or is reactivated afterwards', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -40), endMode: 'none' })
    const running = await createCampaign(env, orgId, { kind: 'side', startDate: addDays(today, -3), endDate: addDays(today, 10) })
    const person = await createSubscriber(env, orgId, campaignId)
    const cid = await addCommitment(env, orgId, person.subscriptionId, campaignId, { startsOn: addDays(today, -40), next: new Date(Date.now() + HOUR) })
    const open = await addCommitment(env, orgId, person.subscriptionId, running, { startsOn: addDays(today, -3), endsOn: addDays(today, 10) })
    await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))

    await withOrg(env.app, orgId, async (tx) => {
      const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', person.subscriptionId).executeTakeFirstOrThrow()
      await updateCommitment(tx, sub, cid, { time: '09:30' })
      await refreshReminders(tx, person.subscriptionId)
    })
    expect((await commitmentRow(orgId, cid)).next_reminder_utc).toBeNull()
    expect((await commitmentRow(orgId, open)).next_reminder_utc).not.toBeNull()
  })

  it('counts the people who were praying on its last day', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startDate: addDays(today, -200), endMode: 'none' })
    const dated = await createCampaign(env, orgId, { kind: 'side', startDate: addDays(today, -200), endDate: addDays(today, -100) })
    const stayed = await createSubscriber(env, orgId, campaignId)
    const stopped = await createSubscriber(env, orgId, campaignId, { status: 'inactive' })
    await addCommitment(env, orgId, stayed.subscriptionId, campaignId, { startsOn: addDays(today, -200) })
    await addCommitment(env, orgId, stopped.subscriptionId, campaignId, { startsOn: addDays(today, -200) })
    await addCommitment(env, orgId, stayed.subscriptionId, dated, { startsOn: addDays(today, -200), endsOn: addDays(today, -100) })
    await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))
    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)

    const later = new Date(Date.now() + 30 * 24 * HOUR)
    expect(await withOrg(env.app, orgId, async tx => peopleCount(tx, normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow()), later))).toBe(1)
    expect(await withOrg(env.app, orgId, async tx => peopleCount(tx, normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', dated).executeTakeFirstOrThrow()), later))).toBe(1)
  })

  it('a start-anytime campaign thanks people part-way through once, and nobody who had already finished', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { name: 'Seven days', startMode: 'join', endMode: 'days', lengthDays: 7 })
    const finished = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, finished.subscriptionId, campaignId, { startsOn: addDays(today, -8), entriesDone: 7 })
    const midway = await createSubscriber(env, orgId, campaignId)
    const midwayCommitment = await addCommitment(env, orgId, midway.subscriptionId, campaignId, { startsOn: addDays(today, -3), entriesDone: 3, next: new Date(Date.now() + HOUR) })
    const lastDay = await createSubscriber(env, orgId, campaignId)
    const lastDayCommitment = await addCommitment(env, orgId, lastDay.subscriptionId, campaignId, { startsOn: addDays(today, -7), entriesDone: 7 })
    const ctx = testCtx(env)
    // `finished` is marked and thanked by the sweep; `lastDay` reaches the end only after it has run.
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_commitment').set({ entries_done: 6 }).where('id', '=', lastDayCommitment).execute())
    await completePersonalStart(ctx, ctx.log)
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_commitment').set({ entries_done: 7 }).where('id', '=', lastDayCommitment).execute())

    await withOrg(env.app, orgId, tx => endCampaign(tx, campaignId))
    const after = await completePersonalStart(ctx, ctx.log)
    expect(after.queued).toBe(0)
    expect((await jobsOf(orgId)).map(j => j.type).sort()).toEqual(['thank_you', 'thank_you_person'])
    expect((await commitmentRow(orgId, midwayCommitment)).next_reminder_utc).toBeNull()
    expect((await commitmentRow(orgId, lastDayCommitment)).finished_at).toBeNull()

    await drainJobs(ctx, ctx.log)
    expect(mailsTo(ctx.mails, finished.email)).toHaveLength(1)
    expect(mailsTo(ctx.mails, finished.email)[0]!.text).toContain('You have reached the end of Seven days')
    expect(mailsTo(ctx.mails, midway.email)).toHaveLength(1)
    expect(mailsTo(ctx.mails, midway.email)[0]!.text).toContain('Seven days has come to an end')
    expect(mailsTo(ctx.mails, lastDay.email)).toHaveLength(1)
    expect(mailsTo(ctx.mails, lastDay.email)[0]!.text).toContain('Seven days has come to an end')
    const subs = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select(['id', 'status']).execute())
    expect(subs.map(s => s.status)).toEqual(['completed', 'completed', 'completed'])
    expect(await withOrg(env.app, orgId, async tx => peopleCount(tx, normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow())))).toBe(3)
  })
})

describe('next step after a side campaign', () => {
  async function endSide(orgId: string, cta?: CampaignOpts['cta'], main = true) {
    const today = todayIn(TZ)
    const mainId = main ? await createCampaign(env, orgId, { name: 'Everyday', startDate: addDays(today, -30), endMode: 'none' }) : null
    const sideId = await createCampaign(env, orgId, { name: 'Ramadan', kind: 'side', startDate: addDays(today, -10), endDate: addDays(today, -1), cta })
    return { today, mainId, sideId }
  }

  it('invites people to the running main campaign, and tells those already praying in it that they still are', async () => {
    const { orgId } = await createSite(env, { languages: ['en', 'fr'] })
    const { today, mainId, sideId } = await endSide(orgId)
    const newcomer = await createSubscriber(env, orgId, sideId)
    const fr = await createSubscriber(env, orgId, sideId, { language: 'fr' })
    const praying = await createSubscriber(env, orgId, sideId)
    const lapsed = await createSubscriber(env, orgId, sideId)
    for (const s of [newcomer, fr, praying, lapsed]) {
      await addCommitment(env, orgId, s.subscriptionId, sideId, { startsOn: addDays(today, -10), endsOn: addDays(today, -1) })
    }
    await addCommitment(env, orgId, praying.subscriptionId, mainId!, { startsOn: addDays(today, -30) })
    await addCommitment(env, orgId, lapsed.subscriptionId, mainId!, { startsOn: addDays(today, -30), endsOn: addDays(today, -2) })
    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)
    await drainJobs(ctx, ctx.log)

    const invite = mailsTo(ctx.mails, newcomer.email)[0]!
    expect(invite.text).toMatch(/Keep praying with Everyday: https?:\/\/\S+\/signup\?from=c\w+\n/)
    expect(invite.html).toContain('Keep praying with Everyday')
    expect(mailsTo(ctx.mails, fr.email)[0]!.text).toMatch(/Continuez à prier avec Everyday: https?:\/\/\S+\/fr\/signup/)
    expect(mailsTo(ctx.mails, lapsed.email)[0]!.text).toContain('Keep praying with Everyday')
    const still = mailsTo(ctx.mails, praying.email)[0]!
    expect(still.text).toContain('You\'re still praying with Everyday.')
    expect(still.text).not.toContain('Keep praying')
  })

  it('shows the champion\'s own button, or none when they turned it off or there is no main campaign to join', async () => {
    const { orgId } = await createSite(env)
    const own = await endSide(orgId, { label: makeText('en', 'Join the next one'), url: 'https://example.org/next' })
    const off = await endSide(orgId, { mode: 'none' }, false)
    const { orgId: lone } = await createSite(env)
    const noMain = await endSide(lone, undefined, false)
    const people = []
    for (const [site, run] of [[orgId, own], [orgId, off], [lone, noMain]] as const) {
      const s = await createSubscriber(env, site, run.sideId)
      await addCommitment(env, site, s.subscriptionId, run.sideId, { startsOn: addDays(run.today, -10), endsOn: addDays(run.today, -1) })
      people.push(s)
    }
    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)
    await drainJobs(ctx, ctx.log)

    const [withOwn, withNone, withoutMain] = people.map(p => mailsTo(ctx.mails, p.email)[0]!)
    expect(withOwn!.text).toContain('Join the next one: https://example.org/next')
    expect(withOwn!.text).not.toContain('Keep praying')
    for (const m of [withNone!, withoutMain!]) {
      expect(m.text).toContain('Ramadan has come to an end')
      expect(m.text).not.toContain('Keep praying')
      expect(m.text).not.toContain('still praying')
    }
  })
})

describe('next step after a crisis campaign', () => {
  it('invites people to the campaign that starts after it, at its own address', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    await createCampaign(env, orgId, { name: 'Everyday', startDate: addDays(today, -30), endMode: 'none' })
    const fourId = await createCampaign(env, orgId, { name: 'Four days', kind: 'side', templateKey: 'disaster_4', startDate: addDays(today, -4), endDate: addDays(today, -1) })
    const twelveId = await createCampaign(env, orgId, { name: 'Twelve days', kind: 'side', startDate: today, endDate: addDays(today, 11) })
    const twelve = await env.admin.selectFrom('pt_campaign').select('slug').where('id', '=', twelveId).executeTakeFirstOrThrow()
    const four = await env.admin.selectFrom('pt_campaign').select('slug').where('id', '=', fourId).executeTakeFirstOrThrow()
    const newcomer = await createSubscriber(env, orgId, fourId)
    const praying = await createSubscriber(env, orgId, fourId)
    for (const s of [newcomer, praying]) {
      await addCommitment(env, orgId, s.subscriptionId, fourId, { startsOn: addDays(today, -4), endsOn: addDays(today, -1) })
    }
    await addCommitment(env, orgId, praying.subscriptionId, twelveId, { startsOn: today, endsOn: addDays(today, 11) })
    const ctx = testCtx(env)
    await closeEndedCampaigns(ctx, ctx.log)
    await drainJobs(ctx, ctx.log)

    expect(mailsTo(ctx.mails, newcomer.email)[0]!.text).toContain(`Keep praying with Twelve days: `)
    expect(mailsTo(ctx.mails, newcomer.email)[0]!.text).toContain(`/${twelve.slug}/signup?from=${four.slug}\n`)
    expect(mailsTo(ctx.mails, praying.email)[0]!.text).toContain('You\'re still praying with Twelve days.')
  })
})

describe('personal-start completion', () => {
  it('marks the subscription completed after the last entry is opened, stops reminders and sends the personal thank-you', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { name: 'Seven days', startMode: 'join', endMode: 'days', lengthDays: 7 })
    const done = await createSubscriber(env, orgId, campaignId)
    const cid = await addCommitment(env, orgId, done.subscriptionId, campaignId, { startsOn: addDays(today, -8), entriesDone: 7, next: new Date(Date.now() + 3600_000) })
    const midway = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, midway.subscriptionId, campaignId, { startsOn: addDays(today, -30), entriesDone: 6 })
    const ctx = testCtx(env)
    const res = await completePersonalStart(ctx, ctx.log)
    expect(res.completed).toBeGreaterThanOrEqual(1)
    const subs = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select(['id', 'status', 'completed_at']).execute())
    expect(subs.find(s => s.id === done.subscriptionId)!.status).toBe('completed')
    expect(subs.find(s => s.id === midway.subscriptionId)!.status).toBe('active')
    const c = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select('next_reminder_utc').where('id', '=', cid).executeTakeFirstOrThrow())
    expect(c.next_reminder_utc).toBeNull()
    expect((await jobsOf(orgId)).map(j => j.type)).toEqual(['thank_you_person'])
    expect((await completePersonalStart(ctx, ctx.log)).queued).toBe(0)

    await drainJobs(ctx, ctx.log)
    const mails = mailsTo(ctx.mails, done.email)
    expect(mails).toHaveLength(1)
    expect(mails[0]!.text).toContain('You have reached the end of Seven days')
    expect(mailsTo(ctx.mails, midway.email)).toHaveLength(0)
  })

  it('without a length, runs for as many entries as the content has', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: null })
    const done = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, done.subscriptionId, campaignId, { startsOn: addDays(today, -6), entriesDone: 5 })
    const midway = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, midway.subscriptionId, campaignId, { startsOn: addDays(today, -6), entriesDone: 4 })
    const ctx = testCtx(env)
    const statusOf = async (id: string) => (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('status').where('id', '=', id).executeTakeFirstOrThrow())).status

    await completePersonalStart(ctx, ctx.log)
    expect(await statusOf(done.subscriptionId)).toBe('active')

    await withOrg(env.admin, orgId, async (tx) => {
      const lib = await tx.insertInto('pt_site_library').values({ title: 'Five days', cadence: 'daily' }).returning('id').executeTakeFirstOrThrow()
      await tx.insertInto('pt_campaign_library').values({ campaign_id: campaignId, site_library_id: lib.id }).execute()
      for (let day = 1; day <= 5; day++) {
        await tx.insertInto('pt_site_entry').values({ site_library_id: lib.id, day, language: 'en', content: jsonb({ type: 'doc', content: [] }) }).execute()
      }
    })
    await completePersonalStart(ctx, ctx.log)
    expect(await statusOf(done.subscriptionId)).toBe('completed')
    expect(await statusOf(midway.subscriptionId)).toBe('active')
  })

  it('thanks each finished campaign once, also when the person finishes another later', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const first = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 3 })
    const second = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 3 })
    const person = await createSubscriber(env, orgId, first)
    await addCommitment(env, orgId, person.subscriptionId, first, { startsOn: addDays(today, -5), entriesDone: 3 })
    const ctx = testCtx(env)
    await completePersonalStart(ctx, ctx.log)

    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_subscription').set({ status: 'active', completed_at: null }).where('id', '=', person.subscriptionId).execute())
    const later = await addCommitment(env, orgId, person.subscriptionId, second, { startsOn: addDays(today, -2), entriesDone: 1 })
    await completePersonalStart(ctx, ctx.log)
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_commitment').set({ entries_done: 3 }).where('id', '=', later).execute())
    await completePersonalStart(ctx, ctx.log)

    const thanks = (await jobsOf(orgId)).filter(j => j.type === 'thank_you_person').map(j => (j.payload as { campaignId: string }).campaignId)
    expect(thanks).toEqual([first, second])
  })

  it('thanks a finished personal-start campaign while a side campaign is still running', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const personal = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 3 })
    const side = await createCampaign(env, orgId, { kind: 'side', startDate: addDays(today, -3), endDate: addDays(today, 10) })
    const person = await createSubscriber(env, orgId, personal)
    await addCommitment(env, orgId, person.subscriptionId, personal, { startsOn: addDays(today, -5), entriesDone: 3 })
    await addCommitment(env, orgId, person.subscriptionId, side, { startsOn: addDays(today, -3), endsOn: addDays(today, 10) })
    const ctx = testCtx(env)
    await completePersonalStart(ctx, ctx.log)

    expect((await jobsOf(orgId)).map(j => j.type)).toEqual(['thank_you_person'])
    const sub = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('status').where('id', '=', person.subscriptionId).executeTakeFirstOrThrow())
    expect(sub.status).toBe('active')
  })
})

describe('draft prayer content', () => {
  it('is left out of the day shown but still counts toward a join campaign\'s length', async () => {
    const { orgId } = await createSite(env, { languages: ['en', 'fr'] })
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: null })
    const midway = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, midway.subscriptionId, campaignId, { startsOn: addDays(today, -6), entriesDone: 3 })
    const done = await createSubscriber(env, orgId, campaignId)
    await addCommitment(env, orgId, done.subscriptionId, campaignId, { startsOn: addDays(today, -6), entriesDone: 5 })
    const doc = (text: string) => jsonb({ type: 'doc', content: [{ type: 'paragraph', content: [{ type: 'text', text }] }] })
    await withOrg(env.admin, orgId, async (tx) => {
      const lib = await tx.insertInto('pt_site_library').values({ title: 'Weeks', cadence: 'daily' }).returning('id').executeTakeFirstOrThrow()
      await tx.insertInto('pt_campaign_library').values({ campaign_id: campaignId, site_library_id: lib.id }).execute()
      for (let day = 1; day <= 5; day++) {
        await tx.insertInto('pt_site_entry').values({ site_library_id: lib.id, day, language: 'en', content: doc(`en ${day}`), draft: day > 3 }).execute()
      }
      await tx.insertInto('pt_site_entry').values({ site_library_id: lib.id, day: 2, language: 'fr', content: doc('fr 2'), draft: true }).execute()
      await tx.insertInto('pt_site_entry').values({ site_library_id: lib.id, day: 4, language: 'fr', content: doc('fr 4') }).execute()
    })

    await withOrg(env.admin, orgId, async (tx) => {
      expect(await contentLength(tx, campaignId)).toBe(3)
      expect(await contentLength(tx, campaignId, { drafts: true })).toBe(5)
      const text = async (day: number, lang: string) => (await dayContent(tx, campaignId, day, lang, 'en')).map(b => JSON.stringify(b.doc).match(/"text":"([^"]+)"/)?.[1])
      expect(await text(3, 'en')).toEqual(['en 3'])
      expect(await text(4, 'en')).toEqual([])
      expect(await text(2, 'fr')).toEqual(['en 2'])
      expect(await text(4, 'fr')).toEqual([])
    })

    const ctx = testCtx(env)
    await completePersonalStart(ctx, ctx.log)
    const status = async (id: string) => (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('status').where('id', '=', id).executeTakeFirstOrThrow())).status
    expect(await status(midway.subscriptionId)).toBe('active')
    expect(await status(done.subscriptionId)).toBe('completed')
  })
})

describe('campaign series', () => {
  it('collects every run relaunched from the same first campaign, oldest first', async () => {
    const { orgId } = await createSite(env)
    const first = await createCampaign(env, orgId, { name: '2025' })
    const second = await createCampaign(env, orgId, { name: '2026', relaunchOf: first })
    const third = await createCampaign(env, orgId, { name: '2027', relaunchOf: second })
    const sibling = await createCampaign(env, orgId, { name: '2026 again', relaunchOf: first })
    const draft = await createCampaign(env, orgId, { name: '2028', relaunchOf: third, published: false })
    const other = await createCampaign(env, orgId, { name: 'Other' })

    const ids = (rows: { id: string }[]) => rows.map(r => r.id)
    await withOrg(env.admin, orgId, async (tx) => {
      expect(ids(await campaignSeries(tx, third))).toEqual([first, second, third, sibling])
      expect(ids(await campaignSeries(tx, first, { drafts: true }))).toEqual([first, second, third, sibling, draft])
      expect(ids(await campaignSeries(tx, other))).toEqual([other])
      expect(await campaignSeries(tx, 'not-an-id')).toEqual([])
    })
  })

  it('a side campaign\'s landing page shows published stories from its whole series until it chooses its own', async () => {
    const { orgId } = await createSite(env)
    const main = await createCampaign(env, orgId, { name: 'Main' })
    const y2025 = await createCampaign(env, orgId, { name: '2025', kind: 'side' })
    const y2026 = await createCampaign(env, orgId, { name: '2026', kind: 'side', relaunchOf: y2025 })
    const other = await createCampaign(env, orgId, { name: 'Other', kind: 'side' })

    await withOrg(env.admin, orgId, async (tx) => {
      const story = (body: string, campaignId: string | null, at: string, o: { published?: boolean, may_publish?: boolean } = {}) => tx.insertInto('pt_story').values({
        body,
        campaign_id: campaignId,
        language: 'en',
        wording_version: '1',
        may_publish: o.may_publish ?? true,
        published: o.published ?? true,
        published_at: new Date(at),
        created_at: new Date(at)
      }).returning('id').executeTakeFirstOrThrow().then(r => r.id)
      await story('old run', y2025, '2025-03-01')
      await story('this run', y2026, '2026-03-01')
      const unpublished = await story('unpublished', y2026, '2026-03-02', { published: false })
      const notAllowed = await story('not allowed', y2026, '2026-03-03', { may_publish: false })
      await story('other campaign', other, '2026-03-04')
      const fromMain = await story('main', main, '2026-03-05')
      await story('no campaign', null, '2026-03-06')

      const bodies = (rows: { body: string }[]) => rows.map(r => r.body)
      expect(bodies(await landingStories(tx, { campaignId: y2026 }))).toEqual(['this run', 'old run'])
      expect(bodies(await landingStories(tx, { campaignId: y2025 }))).toEqual(['this run', 'old run'])
      expect(bodies(await landingStories(tx))).toEqual(['no campaign', 'main', 'other campaign', 'this run', 'old run'])
      expect(bodies(await landingStories(tx, { campaignId: y2026, storyIds: [unpublished, notAllowed, fromMain] }))).toEqual(['main', 'unpublished'])
      expect(await landingStories(tx, { campaignId: y2026, storyIds: [] })).toEqual([])
    })
  })
})

describe('moving forward in a start-anytime campaign', () => {
  it('counts a prayer sent late for the day it was prayed', async () => {
    const HOUR = 3600_000
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 10 })
    const person = await createSubscriber(env, orgId, campaignId)
    const commitment = await addCommitment(env, orgId, person.subscriptionId, campaignId, { startsOn: addDays(today, -3), entriesDone: 2, advancedOn: addDays(today, -2) })
    const now = new Date()
    const yesterday = new Date(now.getTime() - 24 * HOUR)
    const open = (entry: number, at: Date) => withOrg(env.app, orgId, async (tx) => {
      const campaign = normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow())
      return await openEntry(tx, person.subscriptionId, campaign, entry, now, at)
    })
    const state = () => withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select(['entries_done', 'advanced_on']).where('id', '=', commitment).executeTakeFirstOrThrow())

    // Entry 3, prayed offline yesterday and sent today, counts for yesterday ...
    expect(await open(3, yesterday)).toMatchObject({ current: 4 })
    expect(await state()).toMatchObject({ entries_done: 3, advanced_on: todayIn(TZ, yesterday) })
    // ... so entry 4, prayed today, still moves them forward.
    expect(await open(4, now)).toMatchObject({ current: 5, movedToday: true })
    // A second entry the same day doesn't, nor one prayed before they last moved.
    expect(await open(5, now)).toMatchObject({ current: 5 })
    expect(await open(5, new Date(now.getTime() - 48 * HOUR))).toMatchObject({ current: 5 })
    expect(await state()).toMatchObject({ entries_done: 4, advanced_on: today })
  })

  it('backdated prayers catch a person up to the calendar, never past it', async () => {
    const DAY = 86_400_000
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 30 })
    const person = await createSubscriber(env, orgId, campaignId)
    const commitment = await addCommitment(env, orgId, person.subscriptionId, campaignId, { startsOn: addDays(today, -2), entriesDone: 0 })
    const now = new Date()
    const open = (entry: number, at: Date) => withOrg(env.app, orgId, async (tx) => {
      const campaign = normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow())
      return await openEntry(tx, person.subscriptionId, campaign, entry, now, at)
    })
    const state = () => withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select(['entries_done', 'advanced_on']).where('id', '=', commitment).executeTakeFirstOrThrow())

    // A prayer dated before they started doesn't count.
    expect(await open(1, new Date(now.getTime() - 10 * DAY))).toMatchObject({ current: 1 })
    // Rising backdated prayers, one a day from 80 days back, can't step them
    // through an entry per request: they get as far as today allows (entry 3,
    // started two days ago) and no further.
    for (let back = 80; back >= 0; back--) {
      const { current } = (await open((await state()).entries_done + 1, new Date(now.getTime() - back * DAY)))!
      expect(current).toBeLessThanOrEqual(4)
    }
    expect(await state()).toMatchObject({ entries_done: 3, advanced_on: today })
  })

  it('a prayer stamped just past midnight counts for today', async () => {
    const { orgId } = await createSite(env)
    const today = todayIn(TZ)
    const campaignId = await createCampaign(env, orgId, { startMode: 'join', endMode: 'days', lengthDays: 10 })
    const person = await createSubscriber(env, orgId, campaignId)
    const commitment = await addCommitment(env, orgId, person.subscriptionId, campaignId, { startsOn: today, entriesDone: 0 })
    const now = new Date()
    await withOrg(env.app, orgId, async (tx) => {
      const campaign = normalizeCampaign(await tx.selectFrom('pt_campaign').selectAll().where('id', '=', campaignId).executeTakeFirstOrThrow())
      return await openEntry(tx, person.subscriptionId, campaign, 1, now, new Date(now.getTime() + 86_400_000))
    })
    const row = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select(['entries_done', 'advanced_on']).where('id', '=', commitment).executeTakeFirstOrThrow())
    expect(row).toMatchObject({ entries_done: 1, advanced_on: today })
  })
})
