import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { createAnonymousAccount } from '@prayertools/shared/accounts'
import { moveAppSubscriptionsToZone } from '@prayertools/shared/app-timezone'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

async function account(): Promise<string> {
  const userId = await createAnonymousAccount(env.admin)
  env.users.push(userId)
  return userId
}

// `userId`'s subscription on a new site, with a prayer time in London.
async function joinSite(userId: string, synced = true) {
  const { orgId } = await createSite(env)
  const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
  const sub = await withOrg(env.admin, orgId, tx => tx.insertInto('pt_subscription').values({
    user_id: userId, app_synced_at: synced ? new Date() : null, language: 'en', timezone: 'Europe/London', referral_code: uid()
  }).returning('id').executeTakeFirstOrThrow())
  const commitmentId = await addCommitment(env, orgId, sub.id, campaignId, { startsOn: '2026-01-01', timezone: 'Europe/London' })
  return { orgId, subscriptionId: sub.id, commitmentId }
}

const zoneOf = async (orgId: string, subscriptionId: string) =>
  (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').select('timezone').where('id', '=', subscriptionId).executeTakeFirstOrThrow())).timezone
const commitmentZone = async (orgId: string, commitmentId: string) =>
  (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select('timezone').where('id', '=', commitmentId).executeTakeFirstOrThrow())).timezone

describe('a phone moving to a new time zone', () => {
  it('moves every subscription the app synced to it, site by site', async () => {
    const userId = await account()
    const a = await joinSite(userId)
    const b = await joinSite(userId)
    expect(await moveAppSubscriptionsToZone(env.app, userId, 'Australia/Sydney')).toBe(2)
    expect(await zoneOf(a.orgId, a.subscriptionId)).toBe('Australia/Sydney')
    expect(await zoneOf(b.orgId, b.subscriptionId)).toBe('Australia/Sydney')
  })

  it('leaves prayer times, subscriptions the app never pulled and other people as they are', async () => {
    const userId = await account()
    const app = await joinSite(userId)
    const web = await joinSite(userId, false)
    const other = await joinSite(await account())
    await moveAppSubscriptionsToZone(env.app, userId, 'Australia/Sydney')
    expect(await commitmentZone(app.orgId, app.commitmentId)).toBe('Europe/London')
    expect(await zoneOf(web.orgId, web.subscriptionId)).toBe('Europe/London')
    expect(await zoneOf(other.orgId, other.subscriptionId)).toBe('Europe/London')
  })

  it('changes nothing when the subscriptions already have the zone', async () => {
    const userId = await account()
    await joinSite(userId)
    expect(await moveAppSubscriptionsToZone(env.app, userId, 'Europe/London')).toBe(0)
  })
})
