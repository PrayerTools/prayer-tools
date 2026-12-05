import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { accountByEmail, ensureAccount } from '@prayertools/shared/accounts'
import { verifySubscriberAccount } from '../../../scripts/wp-import/accounts'
import { cleanup, closeEnv, createSite, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const DAY = 86_400_000

// An account as the admin app's registration leaves it, with the chosen ways in.
async function registered(o: { verified?: boolean, password?: boolean, session?: boolean, identity?: boolean }): Promise<{ id: string, email: string }> {
  const email = testEmail(env, 'wps')
  const row = await env.admin.insertInto('users').values({ email, display_name: 'Registered', password: o.password ? 'hash' : null, verified: !!o.verified }).returning('id').executeTakeFirstOrThrow()
  if (o.session) await env.admin.insertInto('sessions').values({ user_id: row.id, client: 'web', refresh_token_hash: uid(), expires_at: new Date(Date.now() + DAY) } as never).execute()
  if (o.identity) await env.admin.insertInto('user_identities').values({ user_id: row.id, provider: 'google', subject: uid() }).execute()
  return { id: row.id, email }
}

async function stateOf(id: string) {
  const user = await env.admin.selectFrom('users').select(['verified', 'password']).where('id', '=', id).executeTakeFirstOrThrow()
  const count = async (table: string) => Number((await sql<{ n: string }>`SELECT count(*) AS n FROM ${sql.table(table)} WHERE user_id = ${id}`.execute(env.admin)).rows[0]!.n)
  return { ...user, sessions: await count('sessions'), identities: await count('user_identities') }
}

// The subscriber import's step, inside a site as the import runs it.
async function verify(email: string) {
  const site = await createSite(env)
  return await withOrg(env.app, site.orgId, async tx => verifySubscriberAccount(tx, (await accountByEmail(tx, email))!))
}

const CLEARED = { verified: true, password: null, sessions: 0, identities: 0 }

describe('WordPress import: subscriber accounts in the report', () => {
  it('lists an unverified account that had a password, an admin sign-in and a linked identity', async () => {
    const account = await registered({ password: true, session: true, identity: true })
    expect(await verify(account.email)).toEqual({ email: account.email, operator: false })
    expect(await stateOf(account.id)).toEqual(CLEARED)
  })

  it('lists an account that had only one of them', async () => {
    for (const way of [{ password: true }, { session: true }, { identity: true }]) {
      const account = await registered(way)
      expect(await verify(account.email), JSON.stringify(way)).toEqual({ email: account.email, operator: false })
      expect(await stateOf(account.id)).toEqual(CLEARED)
    }
  })

  it('verifies an account with nothing to clear without listing it', async () => {
    const email = testEmail(env, 'wps')
    const created = await ensureAccount(env.admin, email)
    expect(await verify(email)).toBeNull()
    expect(await stateOf(created.id)).toEqual(CLEARED)

    const bare = await registered({})
    expect(await verify(bare.email)).toBeNull()
    expect(await stateOf(bare.id)).toEqual(CLEARED)
  })

  it('leaves a verified account as it is and does not list it', async () => {
    const account = await registered({ verified: true, password: true, session: true, identity: true })
    expect(await verify(account.email)).toBeNull()
    expect(await stateOf(account.id)).toEqual({ verified: true, password: 'hash', sessions: 1, identities: 1 })
  })
})
