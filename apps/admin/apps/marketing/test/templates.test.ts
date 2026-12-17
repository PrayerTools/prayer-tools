import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { SITE_TEMPLATES, STAFF_TEMPLATES } from '@prayertools/shared/marketing-templates'
import { jsonb } from '../lib/db'
import { cleanup, closeEnv, createSite, testEnv, versions, type TestEnv } from './helpers'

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

describe('templates', () => {
  it('belong to one org: another site never sees them', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    await withOrg(env.app, a.orgId, tx => tx.insertInto('marketing_template').values({ name: 'Monthly update', versions: jsonb(versions()), source_language: 'en' }).execute())
    const seen = (orgId: string) => withOrg(env.app, orgId, tx => tx.selectFrom('marketing_template').select('name').execute())
    expect((await seen(a.orgId)).map(t => t.name)).toEqual(['Monthly update'])
    expect(await seen(b.orgId)).toEqual([])
  })

  it('ship built-in ones for sites and the staff org, each with a subject and body in English', () => {
    for (const t of [...SITE_TEMPLATES, ...STAFF_TEMPLATES]) {
      expect(t.versions.en?.subject).toBeTruthy()
      expect(t.versions.en?.content.content?.length).toBeGreaterThan(0)
    }
    expect(new Set(SITE_TEMPLATES.map(t => t.key)).size).toBe(SITE_TEMPLATES.length)
  })
})
