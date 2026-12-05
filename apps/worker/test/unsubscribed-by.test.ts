// Who unsubscribed decides who may start the reminders again: the site's team
// switches back only what it stopped; a person who stopped their own gets a
// restart link whose button they press themselves.
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail } from '@prayertools/shared/accounts'
import { anonymizeSubscription, createWebSignup, issueRestartToken, RESTART_LINK_DAYS, restartLinkValid, restartSubscription, setStatusAsStaff, setSubscriptionStatus, unsubscribedByPerson } from '@prayertools/shared/subscriptions'
import { unsubscribeInSite } from '@prayertools/shared/unsubscribe-all'
import { DAY } from '../src/util'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

async function praying() {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
  const sub = await createSubscriber(env, orgId, campaignId)
  const commitmentId = await addCommitment(env, orgId, sub.subscriptionId, campaignId, { startsOn: '2026-01-01', next: new Date(Date.now() + 3_600_000) })
  return { orgId, campaignId, commitmentId, ...sub }
}

async function row(orgId: string, id: string) {
  return await withOrg(env.app, orgId, tx => tx.selectFrom('pt_subscription').select(['status', 'unsubscribed_by', 'unsubscribed_at', 'restart_token_hash', 'restart_sent_at']).where('id', '=', id).executeTakeFirstOrThrow())
}

async function nextReminder(orgId: string, commitmentId: string) {
  return (await withOrg(env.app, orgId, tx => tx.selectFrom('pt_commitment').select('next_reminder_utc').where('id', '=', commitmentId).executeTakeFirstOrThrow())).next_reminder_utc
}

describe('who unsubscribed', () => {
  it('is recorded as the person unless the team did it, and cleared when reminders start again', async () => {
    const p = await praying()
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed'))
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'person' })

    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'active'))
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'active', unsubscribed_by: null, unsubscribed_at: null })

    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed', 'staff'))
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'staff' })
  })

  it('is the person when they stop everything from My prayer', async () => {
    const p = await praying()
    const account = (await accountByEmail(env.admin, p.email))!
    await withOrg(env.app, p.orgId, tx => unsubscribeInSite(tx, account.id, { wording: { key: 'my.stop_all' }, surface: 'test', source: 'test' }))
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'person' })
  })

  it('is cleared when the person signs up again', async () => {
    const p = await praying()
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed'))
    await withOrg(env.app, p.orgId, async (tx) => {
      const campaign = await tx.selectFrom('pt_campaign').selectAll().where('id', '=', p.campaignId).executeTakeFirstOrThrow()
      await createWebSignup(tx, { campaign, email: p.email, language: 'en', timezone: 'UTC', commitments: [], consents: {}, preVerified: true, capture: { surface: 'test', source: 'test' } })
    })
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'active', unsubscribed_by: null })
  })
})

describe('a status set by the site\'s team', () => {
  it('never changes someone who unsubscribed themselves', async () => {
    const p = await praying()
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed', 'person'))
    for (const status of ['active', 'inactive', 'completed'] as const) {
      expect(await withOrg(env.app, p.orgId, tx => setStatusAsStaff(tx, p.subscriptionId, status)), status).toBe(false)
      expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'person' })
    }
    expect(await nextReminder(p.orgId, p.commitmentId)).toBeNull()

    // Saving "unsubscribed" again does not make it the team's to undo.
    expect(await withOrg(env.app, p.orgId, tx => setStatusAsStaff(tx, p.subscriptionId, 'unsubscribed'))).toBe(true)
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'person' })
    expect(await withOrg(env.app, p.orgId, tx => setStatusAsStaff(tx, p.subscriptionId, 'active'))).toBe(false)
  })

  it('treats an unsubscribe with nobody recorded as the person\'s own', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const sub = await createSubscriber(env, orgId, campaignId, { status: 'unsubscribed' })
    const before = await row(orgId, sub.subscriptionId)
    expect(before.unsubscribed_by).toBeNull()
    expect(unsubscribedByPerson(before)).toBe(true)
    expect(await withOrg(env.app, orgId, tx => setStatusAsStaff(tx, sub.subscriptionId, 'active'))).toBe(false)
    expect((await row(orgId, sub.subscriptionId)).status).toBe('unsubscribed')
  })

  it('switches back someone the team unsubscribed, and reactivates someone who is only inactive', async () => {
    const p = await praying()
    expect(await withOrg(env.app, p.orgId, tx => setStatusAsStaff(tx, p.subscriptionId, 'unsubscribed'))).toBe(true)
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'staff' })
    expect(await nextReminder(p.orgId, p.commitmentId)).toBeNull()

    expect(await withOrg(env.app, p.orgId, tx => setStatusAsStaff(tx, p.subscriptionId, 'active'))).toBe(true)
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'active', unsubscribed_by: null })
    expect(await nextReminder(p.orgId, p.commitmentId)).not.toBeNull()

    for (const status of ['inactive', 'completed', 'active'] as const) {
      expect(await withOrg(env.app, p.orgId, tx => setStatusAsStaff(tx, p.subscriptionId, status)), status).toBe(true)
      expect((await row(p.orgId, p.subscriptionId)).status).toBe(status)
    }
  })
})

describe('a restart link', () => {
  async function unsubscribed(by: 'person' | 'staff' = 'person') {
    const p = await praying()
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed', by))
    return p
  }

  it('restarts the reminders only when its button is pressed, and only once', async () => {
    const p = await unsubscribed()
    const token = (await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId)))!
    expect(token).toBeTruthy()
    // Issuing the link and opening its page change nothing.
    expect(await withOrg(env.app, p.orgId, tx => restartLinkValid(tx, token))).toBe(true)
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'unsubscribed', unsubscribed_by: 'person' })
    expect(await nextReminder(p.orgId, p.commitmentId)).toBeNull()

    const restarted = await withOrg(env.app, p.orgId, tx => restartSubscription(tx, token))
    expect(restarted).toMatchObject({ id: p.subscriptionId, status: 'active' })
    expect(await row(p.orgId, p.subscriptionId)).toMatchObject({ status: 'active', unsubscribed_by: null, restart_token_hash: null })
    expect(await nextReminder(p.orgId, p.commitmentId)).not.toBeNull()

    expect(await withOrg(env.app, p.orgId, tx => restartLinkValid(tx, token))).toBe(false)
    expect(await withOrg(env.app, p.orgId, tx => restartSubscription(tx, token))).toBeNull()
  })

  it('is sent at most once in seven days, also after it was used', async () => {
    const p = await unsubscribed()
    const now = new Date()
    const token = (await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId, now)))!
    expect(await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId, new Date(now.getTime() + 6 * DAY)))).toBeNull()
    expect(await withOrg(env.app, p.orgId, tx => restartLinkValid(tx, token, now))).toBe(true)

    await withOrg(env.app, p.orgId, tx => restartSubscription(tx, token, now))
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed', 'person'))
    expect(await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId, new Date(now.getTime() + DAY)))).toBeNull()
    expect(await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId, new Date(now.getTime() + RESTART_LINK_DAYS * DAY)))).toBeTruthy()
  })

  it('stops working after seven days', async () => {
    const p = await unsubscribed()
    const now = new Date()
    const token = (await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId, now)))!
    const later = new Date(now.getTime() + RESTART_LINK_DAYS * DAY + 1000)
    expect(await withOrg(env.app, p.orgId, tx => restartLinkValid(tx, token, later))).toBe(false)
    expect(await withOrg(env.app, p.orgId, tx => restartSubscription(tx, token, later))).toBeNull()
    expect((await row(p.orgId, p.subscriptionId)).status).toBe('unsubscribed')
  })

  it('stops working once the status changed some other way', async () => {
    const p = await unsubscribed()
    const token = (await withOrg(env.app, p.orgId, tx => issueRestartToken(tx, p.subscriptionId)))!
    // The person starts their reminders again themselves, then stops them again.
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'active'))
    await withOrg(env.app, p.orgId, tx => setSubscriptionStatus(tx, p.subscriptionId, 'unsubscribed', 'person'))
    expect(await withOrg(env.app, p.orgId, tx => restartSubscription(tx, token))).toBeNull()
    expect((await row(p.orgId, p.subscriptionId)).status).toBe('unsubscribed')
  })

  it('is only for someone who unsubscribed themselves', async () => {
    const byStaff = await unsubscribed('staff')
    expect(await withOrg(env.app, byStaff.orgId, tx => issueRestartToken(tx, byStaff.subscriptionId))).toBeNull()

    const active = await praying()
    expect(await withOrg(env.app, active.orgId, tx => issueRestartToken(tx, active.subscriptionId))).toBeNull()

    const gone = await unsubscribed()
    const token = (await withOrg(env.app, gone.orgId, tx => issueRestartToken(tx, gone.subscriptionId)))!
    await withOrg(env.app, gone.orgId, tx => anonymizeSubscription(tx, gone.subscriptionId))
    expect(await withOrg(env.app, gone.orgId, tx => restartSubscription(tx, token))).toBeNull()
    expect(await withOrg(env.app, gone.orgId, tx => restartLinkValid(tx, 'no-such-token'))).toBe(false)
  })
})
