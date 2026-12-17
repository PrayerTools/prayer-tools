import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { CLICK_PATH, recordClick, verifyClick } from '@prayertools/shared/marketing-clicks'
import { jsonb } from '../lib/db'
import { processMarketing } from '../lib/deliver'
import { evaluateRules } from '../lib/lists'
import type { MarketingTx } from '../lib/types'
import { addPerson, captureHost, cleanup, closeEnv, createSite, testEnv, type TestEnv } from './helpers'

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

const body = { type: 'doc', content: [{ type: 'paragraph', content: [
  { type: 'text', text: 'Sign up ' },
  { type: 'text', text: 'here', marks: [{ type: 'link', attrs: { href: 'https://example.org/join?a=1&b=2' } }] },
  { type: 'text', text: ' or write to ' },
  { type: 'text', text: 'us', marks: [{ type: 'link', attrs: { href: 'mailto:team@example.org' } }] }
] }] }

describe('click tracking', () => {
  it('sends the body\'s web links through the click counter, leaving mail links and the footer alone, and counts real clicks', async () => {
    const site = await createSite(env)
    const person = await addPerson(env, site)
    const emailId = await withOrg(env.app, site.orgId, async tx => (await sql<{ id: string }>`
      INSERT INTO marketing_email (versions, source_language, audiences, status, scheduled_at)
      VALUES (${jsonb({ en: { subject: 'Join', content: body } })}, 'en', ${`{campaign:${site.campaignId}}`}::text[], 'scheduled', ${new Date(Date.now() - 1000)})
      RETURNING id
    `.execute(tx)).rows[0]!.id)
    const host = captureHost()
    await processMarketing({ adminDb: env.admin, appDb: env.app, host, log: () => {} })
    const html = host.mails[0]!.html
    const tracked = [...html.matchAll(new RegExp(`href="[^"]*${CLICK_PATH.replace('~', '\\~')}([^"]+)"`, 'g'))].map(m => m[1]!)
    expect(tracked).toHaveLength(1)
    expect(html).toContain('href="mailto:team@example.org"')
    expect(html).toMatch(/marketing\/unsubscribe\//)
    const click = verifyClick(tracked[0]!)!
    expect(click).toMatchObject({ o: site.orgId, e: emailId, i: 0, u: 'https://example.org/join?a=1&b=2' })
    expect(verifyClick(`${tracked[0]!.slice(0, -2)}xx`)).toBeNull()

    expect(await recordClick(env.app, click)).toBe(false)
    expect(await recordClick(env.app, click, new Date(Date.now() + 60_000))).toBe(true)
    const clicked = await withOrg(env.app, site.orgId, tx => evaluateRules(host, tx as unknown as MarketingTx, site.orgId, { type: 'group', match: 'all', rules: [{ type: 'condition', key: 'clicked', params: { email: emailId } }] }))
    expect([...clicked]).toEqual([person.contactId])
  })
})
