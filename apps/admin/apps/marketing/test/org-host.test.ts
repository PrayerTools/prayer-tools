// The generic host for orgs that aren't campaign sites (the staff org), and
// the routing that sends each org to its host.
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { sql } from 'kysely'
import { jsonb } from '@prayertools/shared/db/json'
import { CHAMPION_TAG, ensureSystemUser, PURPOSE_CHAMPION_UPDATES, PURPOSE_PLATFORM_NEWS, PURPOSE_STAFF_UPDATES, setConsent, upsertContact } from '@prayertools/shared/crm'
import { unsubscribeInSite } from '@prayertools/shared/unsubscribe-all'
import { accountById, optInChampion, tagChampion } from '@prayertools/shared/accounts'
import { isCampaignSite, ptOrgMarketingOptions } from '@prayertools/shared/marketing-host'
import { audienceCounts } from '../lib/audiences'
import { processMarketing } from '../lib/deliver'
import { createGenericMarketingHost } from '../lib/generic-host'
import { routeMarketingHost } from '../lib/route-host'
import { ptMarketingHosts } from '../../../server/marketing-hosts'
import { addPerson, captureHost, cleanup, closeEnv, createEmail, createSite, createUser, emailRow, testEmail, testEnv, uid, useInboxDomain, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => {
  env = testEnv()
})
afterEach(async () => {
  await cleanup(env)
})
afterAll(async () => {
  await closeEnv(env)
})

// An org with no pt_site and one verified contact opted into News.
async function createOrg(): Promise<{ orgId: string, email: string }> {
  await ensureSystemUser(env.admin)
  const slug = `o-${uid()}`
  const org = await env.admin.insertInto('orgs').values({ slug, name: 'Prayer.Tools Test', created_at: new Date(), updated_at: new Date() }).returning('id').executeTakeFirstOrThrow()
  env.orgs.push(org.id)
  const email = testEmail(env, 'news')
  await withOrg(env.app, org.id, async (tx) => {
    const { channelId } = await upsertContact(tx, { email, name: 'Ruth Reader', source: 'test' })
    await tx.updateTable('crm_channels').set({ verified: true }).where('id', '=', channelId).execute()
    await setConsent(tx, channelId, PURPOSE_PLATFORM_NEWS, true, { wording: { key: 'consent.platform_news' }, surface: 'test', source: 'test' })
  })
  return { orgId: org.id, email }
}

function capturingHosts() {
  const campaign = captureHost()
  const org = createGenericMarketingHost({ ...ptOrgMarketingOptions, send: campaign.send })
  return { mails: campaign.mails, host: routeMarketingHost({ shared: campaign, pick: async (tx, orgId) => await isCampaignSite(tx, orgId) ? campaign : org }) }
}

describe('routing', () => {
  it('gives a campaign site its campaign audiences and any other org News', async () => {
    const site = await createSite(env)
    const { orgId } = await createOrg()
    const siteKeys = await withOrg(env.app, site.orgId, async tx => (await ptMarketingHosts.listAudiences(tx, site.orgId)).map(a => a.key))
    const orgAudiences = await withOrg(env.app, orgId, tx => ptMarketingHosts.listAudiences(tx, orgId))
    expect(siteKeys).toContain('consented_updates')
    expect(orgAudiences.map(a => [a.key, a.purpose])).toEqual([[PURPOSE_PLATFORM_NEWS, PURPOSE_PLATFORM_NEWS], ['champions', PURPOSE_CHAMPION_UPDATES], ['staff_admins', PURPOSE_STAFF_UPDATES]])
  })

  it('leaves orgs that aren\'t sites out of sends to several orgs', async () => {
    const site = await createSite(env)
    const { orgId } = await createOrg()
    expect(await withOrg(env.app, site.orgId, tx => ptMarketingHosts.multiOrgSends!(tx, site.orgId))).toBe(true)
    expect(await withOrg(env.app, orgId, tx => ptMarketingHosts.multiOrgSends!(tx, orgId))).toBe(false)
  })
})

describe('generic host', () => {
  it('counts verified contacts opted into the audience\'s purpose', async () => {
    const { orgId } = await createOrg()
    await withOrg(env.app, orgId, async (tx) => {
      const { channelId } = await upsertContact(tx, { email: testEmail(env, 'out'), name: 'Not Opted', source: 'test' })
      await tx.updateTable('crm_channels').set({ verified: true }).where('id', '=', channelId).execute()
    })
    const counts = await withOrg(env.app, orgId, tx => audienceCounts(ptMarketingHosts, tx as never, orgId, [PURPOSE_PLATFORM_NEWS]))
    expect(counts.combined).toBe(1)
  })

  it('gives each person the language they opted in in, when the org offers it', async () => {
    const { orgId, email } = await createOrg()
    const optIn = async (language: string) => {
      const address = testEmail(env, language)
      await withOrg(env.app, orgId, async (tx) => {
        const { channelId } = await upsertContact(tx, { email: address, name: 'Opted In', source: 'test' })
        await tx.updateTable('crm_channels').set({ verified: true }).where('id', '=', channelId).execute()
        await setConsent(tx, channelId, PURPOSE_PLATFORM_NEWS, true, { wording: { key: 'consent.platform_news' }, surface: 'test', source: 'test', language })
      })
      return address
    }
    const french = await optIn('fr')
    const unoffered = await optIn('xx')
    const members = await withOrg(env.app, orgId, async (tx) => {
      const out: { address: string, language: string }[] = []
      for await (const m of ptMarketingHosts.resolveAudience(tx, orgId, PURPOSE_PLATFORM_NEWS) as AsyncIterable<{ address: string, language: string }>) out.push(m)
      return out
    })
    const languageOf = (address: string) => members.find(m => m.address === address)?.language
    expect(languageOf(french)).toBe('fr')
    expect(languageOf(unoffered)).toBe('en')
    expect(languageOf(email)).toBe('en')
  })

  it('gives a person linked to an account the account\'s language over the one they opted in in', async () => {
    const { orgId, email } = await createOrg()
    const userId = await createUser(env)
    await env.admin.updateTable('users').set({ language: 'es' }).where('id', '=', userId).execute()
    await withOrg(env.app, orgId, tx => tx.updateTable('records_entries').set({ user_id: userId }).where('record_type', '=', 'contacts').execute())
    const members = await withOrg(env.app, orgId, async (tx) => {
      const out: { address: string, language: string }[] = []
      for await (const m of ptMarketingHosts.resolveAudience(tx, orgId, PURPOSE_PLATFORM_NEWS) as AsyncIterable<{ address: string, language: string }>) out.push(m)
      return out
    })
    expect(members).toEqual([expect.objectContaining({ address: email, language: 'es' })])
  })

  it('mails the plain address, whatever text the channel stores', async () => {
    const { orgId, email } = await createOrg()
    await withOrg(env.app, orgId, async (tx) => {
      const contact = await tx.selectFrom('records_entries').select('id').where('record_type', '=', 'contacts').executeTakeFirstOrThrow()
      await sql`INSERT INTO records_field_entries (record_id, field_key, payload, normalized_value) VALUES (${contact.id}, 'tags', ${jsonb({ value: CHAMPION_TAG })}, ${CHAMPION_TAG})`.execute(tx)
      await tx.updateTable('crm_channels').set({ value: `Ruth Reader <${email.toUpperCase()}>` }).where('normalized_value', '=', email).execute()
    })
    for (const audience of [PURPOSE_PLATFORM_NEWS, 'champions']) {
      const addresses = await withOrg(env.app, orgId, async (tx) => {
        const out: string[] = []
        for await (const m of ptMarketingHosts.resolveAudience(tx, orgId, audience) as AsyncIterable<{ address: string }>) out.push(m.address)
        return out
      })
      expect(addresses).toEqual([email])
    }
  })

  it('sends News from the org, branded as the org, with a one-click unsubscribe', async () => {
    await useInboxDomain(env)
    const { orgId, email } = await createOrg()
    const { host, mails } = capturingHosts()
    const emailId = await createEmail(env, orgId, { audiences: [PURPOSE_PLATFORM_NEWS] })
    await processMarketing({ adminDb: env.admin, appDb: env.app, host, now: new Date(), limit: 100, log: () => {} })
    expect(mails).toHaveLength(1)
    const mail = mails[0]!
    expect(mail.to).toBe(email)
    expect(mail.orgId).toBe(orgId)
    expect(mail.fromName).toBe('Prayer.Tools Test')
    expect(mail.subject).toBe('Hello Ruth')
    expect(mail.html).toContain('Prayer.Tools Test')
    expect(mail.unsubscribeUrl).toBeTruthy()
    expect((await emailRow(env, orgId, emailId)).sent).toBe(1)
  })

  it('keeps campaign sites on the campaign host', async () => {
    const site = await createSite(env)
    await addPerson(env, site)
    const { host, mails } = capturingHosts()
    await createEmail(env, site.orgId)
    await processMarketing({ adminDb: env.admin, appDb: env.app, host, now: new Date(), limit: 100, log: () => {} })
    expect(mails).toHaveLength(1)
    expect(mails[0]!.replyTo).toBe('champion@test.example')
  })
})

describe('champions', () => {
  // A verified contact tagged champion, opted in unless `optIn` is false.
  async function addChampion(orgId: string, optIn = true): Promise<{ channelId: string, contactId: string }> {
    return await withOrg(env.app, orgId, async (tx) => {
      const { channelId, contactId } = await upsertContact(tx, { email: testEmail(env, 'champ'), name: 'Cleo Champion', source: 'test' })
      await tx.updateTable('crm_channels').set({ verified: true }).where('id', '=', channelId).execute()
      await sql`INSERT INTO records_field_entries (record_id, field_key, payload, normalized_value) VALUES (${contactId}, 'tags', ${jsonb({ value: CHAMPION_TAG })}, ${CHAMPION_TAG})`.execute(tx)
      if (optIn) await optInChampion(tx, channelId, 'test')
      return { channelId, contactId }
    })
  }

  const count = (orgId: string) => withOrg(env.app, orgId, async tx => (await audienceCounts(ptMarketingHosts, tx as never, orgId, ['champions'])).combined)

  it('reaches every champion until they unsubscribe', async () => {
    const { orgId } = await createOrg()
    const { channelId } = await addChampion(orgId)
    expect(await count(orgId)).toBe(1)
    await withOrg(env.app, orgId, tx => ptMarketingHosts.withdrawConsent(tx, channelId, PURPOSE_CHAMPION_UPDATES, { source: 'test', surface: 'unsubscribe' }))
    expect(await count(orgId)).toBe(0)
  })

  it('leaves out a champion who never opted in', async () => {
    const { orgId } = await createOrg()
    await addChampion(orgId, false)
    expect(await count(orgId)).toBe(0)
  })

  it('opts a new champion in and keeps an earlier opt-out', async () => {
    const { orgId } = await createOrg()
    const userId = await createUser(env)
    await env.admin.updateTable('users').set({ verified: true }).where('id', '=', userId).execute()
    const account = (await accountById(env.admin as never, userId))!
    await withOrg(env.app, orgId, tx => tagChampion(tx, { ...account, email: account.email! }, 'test'))
    expect(await count(orgId)).toBe(1)
    const channelId = await withOrg(env.app, orgId, async tx => (await tx.selectFrom('crm_channels').select('id').where('normalized_value', '=', account.email!.toLowerCase()).executeTakeFirstOrThrow()).id)
    await withOrg(env.app, orgId, tx => ptMarketingHosts.withdrawConsent(tx, channelId, PURPOSE_CHAMPION_UPDATES, { source: 'test', surface: 'unsubscribe' }))
    await withOrg(env.app, orgId, tx => tagChampion(tx, { ...account, email: account.email! }, 'test'))
    expect(await count(orgId)).toBe(0)
  })

  it('writes to a champion in their account\'s language', async () => {
    const { orgId } = await createOrg()
    const { contactId } = await addChampion(orgId)
    const userId = await createUser(env)
    await env.admin.updateTable('users').set({ language: 'fr' }).where('id', '=', userId).execute()
    await withOrg(env.app, orgId, tx => tx.updateTable('records_entries').set({ user_id: userId }).where('id', '=', contactId).execute())
    const members = await withOrg(env.app, orgId, async (tx) => {
      const out: { contactId: string | null, language: string }[] = []
      for await (const m of ptMarketingHosts.resolveAudience(tx, orgId, 'champions') as AsyncIterable<{ contactId: string | null, language: string }>) out.push(m)
      return out
    })
    expect(members.find(m => m.contactId === contactId)?.language).toBe('fr')
  })

  it('opts a champion out when they stop all email', async () => {
    const { orgId } = await createOrg()
    const { contactId } = await addChampion(orgId)
    const userId = await createUser(env)
    await withOrg(env.app, orgId, async (tx) => {
      await tx.updateTable('records_entries').set({ user_id: userId }).where('id', '=', contactId).execute()
      await unsubscribeInSite(tx, userId, { wording: { key: 'my.stop_all' }, surface: 'test', source: 'test' })
    })
    expect(await count(orgId)).toBe(0)
  })
})

describe('staff admins', () => {
  async function addMember(orgId: string, roles: string[], verified = true): Promise<string> {
    const userId = await createUser(env)
    await env.admin.updateTable('users').set({ verified }).where('id', '=', userId).execute()
    await env.admin.insertInto('memberships').values({ user_id: userId, org_id: orgId, roles: sql`${`{${roles.join(',')}}`}::text[]` as never, created_at: new Date(), updated_at: new Date() }).execute()
    return userId
  }

  const members = (orgId: string) => withOrg(env.app, orgId, async (tx) => {
    const out: { channelId: string, address: string, language: string }[] = []
    for await (const m of ptMarketingHosts.resolveAudience(tx, orgId, 'staff_admins') as AsyncIterable<{ channelId: string, address: string, language: string }>) out.push(m)
    return out
  })
  const count = (orgId: string) => withOrg(env.app, orgId, async tx => (await audienceCounts(ptMarketingHosts, tx as never, orgId, ['staff_admins'])).combined)

  it('reaches the org\'s verified admins until they unsubscribe', async () => {
    const { orgId } = await createOrg()
    await addMember(orgId, ['admin'])
    await addMember(orgId, ['pt-editor'])
    await addMember(orgId, ['admin'], false)
    expect(await count(orgId)).toBe(1)
    const [admin] = await members(orgId)
    await withOrg(env.app, orgId, tx => ptMarketingHosts.withdrawConsent(tx, admin!.channelId, PURPOSE_STAFF_UPDATES, { source: 'test', surface: 'unsubscribe' }))
    expect(await count(orgId)).toBe(0)
  })

  it('writes to an admin in their account\'s language', async () => {
    const { orgId } = await createOrg()
    const userId = await addMember(orgId, ['admin'])
    await env.admin.updateTable('users').set({ language: 'fr' }).where('id', '=', userId).execute()
    expect((await members(orgId))[0]?.language).toBe('fr')
  })
})
