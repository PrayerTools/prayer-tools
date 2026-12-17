import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { registerCrossSiteDb } from '@prayertools/shared/db/cross-site'
import { PT_STAFF_SLUG, staffConditions } from '@prayertools/shared/marketing-conditions'
import { collectRecipients } from '../lib/audiences'
import { jsonb } from '../lib/db'
import { processMarketing } from '../lib/deliver'
import { ListError, listConditions, parseListDefinition } from '../lib/lists'
import type { ListGroup, MarketingTx } from '../lib/types'
import { addPerson, captureHost, cleanup, closeEnv, createEmail, createSite, createUser, emailRow, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => {
  env = testEnv()
  registerCrossSiteDb(env.admin as never)
})
afterEach(async () => {
  await cleanup(env)
})
afterAll(async () => {
  await closeEnv(env)
})

const host = captureHost()
const all = (...rules: ListGroup['rules']): ListGroup => ({ type: 'group', match: 'all', rules })
const any = (...rules: ListGroup['rules']): ListGroup => ({ type: 'group', match: 'any', rules })
const cond = (key: string, params: Record<string, unknown> = {}, not = false) => ({ type: 'condition' as const, key, params, ...(not ? { not: true } : {}) })

async function prayed(orgId: string, campaignId: string, contactId: string, at = new Date()) {
  await withOrg(env.app, orgId, async (tx) => {
    const sub = await tx.selectFrom('pt_subscription').select('id').where('contact_id', '=', contactId).executeTakeFirstOrThrow()
    await tx.insertInto('pt_person_total').values({ campaign_id: campaignId, subscription_id: sub.id, prayers: 3, seconds: 600, last_prayed_at: at }).execute()
  })
}

function recipients(orgId: string, rules: ListGroup, purpose = 'site_updates') {
  return withOrg(env.app, orgId, tx => collectRecipients(host, tx as unknown as MarketingTx, orgId, [], [{ purpose, rules }]))
}

describe('lists', () => {
  it('matches people by the site\'s conditions, combined with all, any and not, under the list\'s purpose', async () => {
    const site = await createSite(env)
    const praying = await addPerson(env, site, { name: 'Amira Haddad' })
    const idle = await addPerson(env, site)
    const outsider = await addPerson(env, site, { commitment: false })
    const noConsent = await addPerson(env, site, { consent: false })
    await prayed(site.orgId, site.campaignId, praying.contactId)
    await prayed(site.orgId, site.campaignId, noConsent.contactId)

    const inCampaign = cond('pt.campaigns', { campaigns: [site.campaignId] })
    const r1 = await recipients(site.orgId, all(inCampaign, cond('pt.prayed_recently', { days: 7 })))
    expect(r1.eligible.map(m => m.address)).toEqual([praying.email])
    expect(r1.noConsent.map(m => m.address)).toEqual([noConsent.email])

    const r2 = await recipients(site.orgId, all(inCampaign, cond('pt.prayed_recently', { days: 7 }, true)))
    expect(r2.eligible.map(m => m.address)).toEqual([idle.email])

    const r3 = await recipients(site.orgId, any(cond('pt.never_prayed'), all(cond('pt.prayed_recently', { days: 7 }))))
    expect(r3.eligible.map(m => m.address).sort()).toEqual([praying.email, idle.email, outsider.email].sort())
    expect(r3.eligible.find(m => m.address === praying.email)).toMatchObject({ purpose: 'site_updates', firstName: 'Amira' })
  })

  it('refuses unknown conditions and purposes, and keeps only a condition\'s own parameters', async () => {
    const site = await createSite(env)
    await withOrg(env.app, site.orgId, async (tx) => {
      const conditions = await listConditions(host, tx as unknown as MarketingTx, site.orgId)
      expect(() => parseListDefinition({ purpose: 'site_updates', rules: all(cond('nope')) }, conditions, ['site_updates'])).toThrow(ListError)
      expect(() => parseListDefinition({ purpose: 'go_news', rules: all() }, conditions, ['site_updates'])).toThrow(ListError)
      const def = parseListDefinition({ purpose: 'site_updates', rules: all(cond('pt.prayed_recently', { days: 99999, extra: 'x' })) }, conditions, ['site_updates'])
      expect(def.rules.rules[0]).toEqual({ type: 'condition', key: 'pt.prayed_recently', params: { days: 3650 } })
    })
  })

  it('sends to a saved list and keeps a copy of its rules from when sending started', async () => {
    const site = await createSite(env)
    const a = await addPerson(env, site)
    await prayed(site.orgId, site.campaignId, a.contactId)
    const rules = all(cond('pt.prayed_recently', { days: 7 }))
    const listId = await withOrg(env.app, site.orgId, async tx => (await tx.insertInto('marketing_list').values({ name: 'Praying this week', purpose: 'site_updates', rules: jsonb(rules) }).returning('id').executeTakeFirstOrThrow()).id)
    const emailId = await createEmail(env, site.orgId, { audiences: [`list:${listId}`] })
    const mailer = captureHost()
    await processMarketing({ adminDb: env.admin, appDb: env.app, host: mailer, log: () => {} })
    expect(mailer.mails.map(m => m.to)).toEqual([a.email])
    expect((await emailRow(env, site.orgId, emailId)).status).toBe('sent')
    const snapshot = await withOrg(env.app, site.orgId, tx => tx.selectFrom('marketing_email').select('list_snapshot').where('id', '=', emailId).executeTakeFirstOrThrow())
    expect(snapshot.list_snapshot).toEqual([{ key: `list:${listId}`, name: 'Praying this week', purpose: 'site_updates', rules }])
  })
})

describe('the staff org\'s cross-site conditions', () => {
  async function staffOrg(): Promise<string> {
    const existing = await env.admin.selectFrom('orgs').select('id').where('slug', '=', PT_STAFF_SLUG).executeTakeFirst()
    if (existing) return existing.id
    const row = await env.admin.insertInto('orgs').values({ slug: PT_STAFF_SLUG, name: 'Prayer.Tools', created_at: new Date(), updated_at: new Date() }).returning('id').executeTakeFirstOrThrow()
    env.orgs.push(row.id)
    return row.id
  }

  async function resolve(key: string, params: Record<string, unknown> = {}) {
    const orgId = await staffOrg()
    return await withOrg(env.app, orgId, async (tx) => {
      const c = (await staffConditions(tx, orgId)).find(c => c.key === key)!
      return await c.resolve(tx, orgId, params)
    })
  }

  it('finds the accounts that prayed in a year\'s Ramadan campaigns on any site', async () => {
    const site = await createSite(env)
    await withOrg(env.app, site.orgId, tx => tx.updateTable('pt_campaign').set({ template_key: 'ramadan', start_date: '2026-02-18', end_mode: 'date', end_date: '2026-03-19' }).where('id', '=', site.campaignId).execute())
    const p = await addPerson(env, site)
    await prayed(site.orgId, site.campaignId, p.contactId)
    const userId = (await env.admin.selectFrom('pt_subscription').select('user_id').where('contact_id', '=', p.contactId).executeTakeFirstOrThrow()).user_id
    expect(userId).toBeTruthy()
    expect(await resolve('pt.prayed_in', { template: 'ramadan', year: 2026 })).toContain(userId)
    expect(await resolve('pt.prayed_in', { template: 'ramadan', year: 2027 })).not.toContain(userId)
  })

  it('finds the admins of sites with an active or upcoming campaign', async () => {
    const running = await createSite(env)
    const ended = await createSite(env)
    await withOrg(env.app, ended.orgId, tx => tx.updateTable('pt_campaign').set({ ended_at: new Date() }).where('id', '=', ended.campaignId).execute())
    const a = await createUser(env)
    const b = await createUser(env)
    await env.admin.insertInto('memberships').values([
      { user_id: a, org_id: running.orgId, roles: sql`'{admin}'::text[]` as never, created_at: new Date(), updated_at: new Date() },
      { user_id: b, org_id: ended.orgId, roles: sql`'{admin}'::text[]` as never, created_at: new Date(), updated_at: new Date() }
    ]).execute()
    const found = await resolve('pt.champion_running')
    expect(found).toContain(a)
    expect(found).not.toContain(b)
  })

  it('is offered to the staff org only', async () => {
    const site = await createSite(env)
    expect(await withOrg(env.app, site.orgId, tx => staffConditions(tx, site.orgId))).toEqual([])
  })
})
