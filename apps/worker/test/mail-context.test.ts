import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg, type Db } from '@prayertools/shared/db/scope'
import { createPtMail, providePtMail } from '@prayertools/shared/email/mail'
import { loadSiteMailContext } from '@prayertools/shared/email/templates'
import { jsonb } from '@prayertools/shared/db/json'
import { APP_URL, cleanup, closeEnv, createSite, testEnv, type TestEnv } from './helpers'

let env: TestEnv
let single: Db
beforeAll(() => {
  env = testEnv()
  single = createDb(APP_URL, { max: 1 })
})
afterEach(async () => { await cleanup(env) })
afterAll(async () => {
  await single.destroy()
  await closeEnv(env)
})

describe('site mail context', () => {
  // The public server's mail kernel shares the request pool: a lookup that
  // needed a second connection inside a site transaction deadlocked it.
  it('loads inside a site transaction without a second connection from the same pool', async () => {
    const { orgId } = await createSite(env)
    // Without a reply-to of its own, the site's inbox sender is resolved.
    await withOrg(env.admin, orgId, tx => tx.updateTable('pt_site').set({ email_identity: jsonb({}) }).execute())
    providePtMail(async () => createPtMail({ db: single, secretKey: '0'.repeat(64) }))
    const loaded = withOrg(single, orgId, tx => loadSiteMailContext(tx, orgId)).then(c => c.orgId)
    const hung = new Promise(r => setTimeout(() => r('hung'), 5000))
    expect(await Promise.race([loaded, hung])).toBe(orgId)
  })
})
