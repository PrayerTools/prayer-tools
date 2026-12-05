import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { withOrg } from '@prayertools/shared/db/scope'
import { jsonb } from '@prayertools/shared/db/json'
import { sendingAddressTaken, slugOfAnotherOrg } from '@prayertools/shared/site-names'
import { cleanup, closeEnv, createSite, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

async function siteSendingFrom(local: string): Promise<{ orgId: string, slug: string }> {
  const site = await createSite(env)
  await withOrg(env.admin, site.orgId, tx => tx.updateTable('pt_site').set({ email_identity: jsonb({ from_local: local }) }).where('org_id', '=', site.orgId).execute())
  return site
}

describe('sendingAddressTaken', () => {
  it('finds the site that sends from a local part, whatever site asks', async () => {
    const local = `hello-${uid()}`
    const sender = await siteSendingFrom(local)
    const other = await createSite(env)
    expect(await sendingAddressTaken(env.admin, local)).toBe(true)
    expect(await sendingAddressTaken(env.admin, local, other.orgId)).toBe(true)
    expect(await sendingAddressTaken(env.admin, local.toUpperCase())).toBe(true)
    expect(sender.orgId).not.toBe(other.orgId)
  })

  it('leaves out the site that asks about its own address', async () => {
    const local = `hello-${uid()}`
    const sender = await siteSendingFrom(local)
    expect(await sendingAddressTaken(env.admin, local, sender.orgId)).toBe(false)
  })

  it('is false for a local part no site sends from', async () => {
    await siteSendingFrom(`hello-${uid()}`)
    expect(await sendingAddressTaken(env.admin, `free-${uid()}`)).toBe(false)
  })

  it('needs the BYPASSRLS connection: inside one site, another site\'s address is not visible', async () => {
    const local = `hello-${uid()}`
    await siteSendingFrom(local)
    const other = await createSite(env)
    const seen = await withOrg(env.app, other.orgId, tx => tx.selectFrom('pt_site').select('org_id').execute())
    expect(seen.map(r => r.org_id)).toEqual([other.orgId])
    expect(await sendingAddressTaken(env.app, local)).toBe(false)
  })
})

describe('slugOfAnotherOrg', () => {
  it('is true for another site\'s address and false for the site\'s own or an unused one', async () => {
    const a = await createSite(env)
    const b = await createSite(env)
    expect(await withOrg(env.app, a.orgId, tx => slugOfAnotherOrg(tx, b.slug, a.orgId))).toBe(true)
    expect(await withOrg(env.app, a.orgId, tx => slugOfAnotherOrg(tx, a.slug, a.orgId))).toBe(false)
    expect(await withOrg(env.app, a.orgId, tx => slugOfAnotherOrg(tx, `free-${uid()}`, a.orgId))).toBe(false)
  })
})
