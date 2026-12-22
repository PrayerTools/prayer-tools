// One subscription per account per site, shared by the web and the app: a
// phone signing in joins the account's web subscription, and a web sign-up
// confirming an address takes in the account's app subscription.
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail, createAnonymousAccount } from '@prayertools/shared/accounts'
import { appSignIn } from '@prayertools/shared/app-sign-in'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { addCommitment, cleanup, closeEnv, createCampaign, createSite, createSubscriber, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

async function phoneOn(orgId: string, campaignId: string, o: { userId?: string, status?: 'active' | 'inactive' } = {}) {
  const userId = o.userId ?? await createAnonymousAccount(env.admin)
  if (!o.userId) {
    env.users.push(userId)
    await env.admin.insertInto('pt_user_device').values({ user_id: userId, credential_hash: hashToken(randomToken(32)) }).execute()
  }
  const sub = await withOrg(env.admin, orgId, tx => tx.insertInto('pt_subscription').values({
    user_id: userId, email: false, app_synced_at: new Date(), status: o.status ?? 'active', language: 'en', timezone: 'UTC', referral_code: uid()
  }).returning('id').executeTakeFirstOrThrow())
  const commitmentId = await addCommitment(env, orgId, sub.id, campaignId, { startsOn: '2026-01-01' })
  await withOrg(env.admin, orgId, tx => tx.insertInto('pt_person_total').values({ campaign_id: campaignId, subscription_id: sub.id, prayers: 3, seconds: 600 }).execute())
  return { userId, subscriptionId: sub.id, commitmentId }
}

const subsOf = (orgId: string, userId: string) =>
  withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').selectAll().where('org_id', '=', orgId).where('user_id', '=', userId).execute())
const commitmentSub = async (orgId: string, id: string) =>
  (await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_commitment').select('subscription_id').where('id', '=', id).executeTakeFirstOrThrow())).subscription_id
const totalOf = async (orgId: string, subscriptionId: string) =>
  await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_person_total').select(['prayers', 'seconds']).where('subscription_id', '=', subscriptionId).executeTakeFirst())

describe('one subscription per account per site', () => {
  it('moves a phone\'s prayer times into the account\'s web subscription when it signs in', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const web = await createSubscriber(env, orgId, campaignId)
    const account = (await accountByEmail(env.admin, web.email))!
    const phone = await phoneOn(orgId, campaignId)
    await appSignIn(env.app, phone.userId, 'google', { subject: `s-${uid()}`, email: web.email, name: 'Ruth', picture: null }, null)
    const subs = await subsOf(orgId, account.id)
    expect(subs).toHaveLength(1)
    expect(subs[0]).toMatchObject({ id: web.subscriptionId, email: true, contact_id: web.contactId })
    expect(subs[0]!.app_synced_at).not.toBeNull()
    expect(await commitmentSub(orgId, phone.commitmentId)).toBe(web.subscriptionId)
    const total = await totalOf(orgId, web.subscriptionId)
    expect([total?.prayers, Number(total?.seconds)]).toEqual([3, 600])
  })

  it('takes the account\'s app subscription into a web sign-up once its address is confirmed', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const email = testEmail(env)
    const user = await env.admin.insertInto('users').values({ email, display_name: '', verified: true }).returning('id').executeTakeFirstOrThrow()
    env.users.push(user.id)
    const phone = await phoneOn(orgId, campaignId, { userId: user.id })
    const web = await createSubscriber(env, orgId, campaignId, { email })
    const subs = await subsOf(orgId, user.id)
    expect(subs).toHaveLength(1)
    expect(subs[0]).toMatchObject({ id: web.subscriptionId, email: true })
    expect(subs[0]!.app_synced_at).not.toBeNull()
    expect(await commitmentSub(orgId, phone.commitmentId)).toBe(web.subscriptionId)
  })

  it('keeps email off when the web subscription was unsubscribed and the phone still prays', async () => {
    const { orgId } = await createSite(env)
    const campaignId = await createCampaign(env, orgId, { endMode: 'none' })
    const web = await createSubscriber(env, orgId, campaignId, { status: 'unsubscribed' })
    const phone = await phoneOn(orgId, campaignId)
    await appSignIn(env.app, phone.userId, 'google', { subject: `s-${uid()}`, email: web.email, name: 'Ruth', picture: null }, null)
    const [sub] = await withOrg(env.admin, orgId, tx => tx.selectFrom('pt_subscription').selectAll().where('id', '=', web.subscriptionId).execute())
    expect(sub).toMatchObject({ status: 'active', email: false })
  })

  it('keeps an account\'s subscriptions on other sites apart', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    const campaignA = await createCampaign(env, a.orgId, { endMode: 'none' })
    const campaignB = await createCampaign(env, b.orgId, { endMode: 'none' })
    const email = testEmail(env)
    await createSubscriber(env, a.orgId, campaignA, { email })
    await createSubscriber(env, b.orgId, campaignB, { email })
    const account = (await accountByEmail(env.admin, email))!
    expect(await subsOf(a.orgId, account.id)).toHaveLength(1)
    expect(await subsOf(b.orgId, account.id)).toHaveLength(1)
  })
})
