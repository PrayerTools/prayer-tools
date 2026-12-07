import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { importAccount } from '../../../scripts/wp-import/accounts'
import { cleanup, closeEnv, testEmail, testEnv, uid, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

const DAY = 86_400_000

// An account someone registered in the admin app: a password, an admin
// sign-in, a linked Google identity and a pending password reset.
async function registered(o: { verified: boolean, operator?: boolean, name?: string }): Promise<{ id: string, email: string }> {
  const email = testEmail(env, 'wp')
  const row = await env.admin.insertInto('users').values({ email, display_name: o.name ?? 'Registered', password: 'hash', verified: o.verified, is_admin: !!o.operator }).returning('id').executeTakeFirstOrThrow()
  await env.admin.insertInto('sessions').values({ user_id: row.id, client: 'web', refresh_token_hash: uid(), expires_at: new Date(Date.now() + DAY) } as never).execute()
  await env.admin.insertInto('user_identities').values({ user_id: row.id, provider: 'google', subject: uid() }).execute()
  await sql`INSERT INTO password_reset_requests (user_id, token, expires) VALUES (${row.id}, ${uid()}, ${new Date(Date.now() + DAY)})`.execute(env.admin)
  return { id: row.id, email }
}

async function stateOf(id: string) {
  const user = await env.admin.selectFrom('users').select(['verified', 'is_admin', 'password', 'display_name']).where('id', '=', id).executeTakeFirstOrThrow()
  const count = async (table: string) => Number((await sql<{ n: string }>`SELECT count(*) AS n FROM ${sql.table(table)} WHERE user_id = ${id}`.execute(env.admin)).rows[0]!.n)
  return { ...user, sessions: await count('sessions'), identities: await count('user_identities'), resets: await count('password_reset_requests') }
}

const CLEARED = { password: null, sessions: 0, identities: 0, resets: 0 }
const KEPT = { password: 'hash', sessions: 1, identities: 1, resets: 1 }

describe('WordPress import accounts', () => {
  it('creates a verified account for a new address, an operator for a super admin, and reports neither', async () => {
    const member = await importAccount(env.admin, { email: testEmail(env, 'wp'), name: 'Team Member', operator: false })
    const admin = await importAccount(env.admin, { email: testEmail(env, 'wp').toUpperCase(), name: null, operator: true })
    expect(member.cleared).toBeNull()
    expect(admin.cleared).toBeNull()
    expect(await stateOf(member.id)).toMatchObject({ verified: true, is_admin: false, display_name: 'Team Member', ...CLEARED })
    expect(await stateOf(admin.id)).toMatchObject({ verified: true, is_admin: true, display_name: '', ...CLEARED })
  })

  it('clears what was set up on an unverified account before verifying it', async () => {
    const account = await registered({ verified: false })
    const res = await importAccount(env.admin, { email: account.email, name: 'From WordPress', operator: false })
    expect(res).toEqual({ id: account.id, cleared: { email: account.email, operator: false } })
    expect(await stateOf(account.id)).toMatchObject({ verified: true, is_admin: false, display_name: 'Registered', ...CLEARED })
  })

  it('clears an unverified account before making it an operator', async () => {
    const account = await registered({ verified: false, name: '' })
    const res = await importAccount(env.admin, { email: account.email, name: 'Super Admin', operator: true })
    expect(res.cleared).toEqual({ email: account.email, operator: true })
    expect(await stateOf(account.id)).toMatchObject({ verified: true, is_admin: true, display_name: 'Super Admin', ...CLEARED })
  })

  it('clears a verified account before making it an operator', async () => {
    const account = await registered({ verified: true })
    const res = await importAccount(env.admin, { email: account.email, name: null, operator: true })
    expect(res.cleared).toEqual({ email: account.email, operator: true })
    expect(await stateOf(account.id)).toMatchObject({ verified: true, is_admin: true, ...CLEARED })
  })

  it('leaves a verified account alone when it gains nothing', async () => {
    const member = await registered({ verified: true })
    const operator = await registered({ verified: true, operator: true })
    expect((await importAccount(env.admin, { email: member.email, name: 'Other name', operator: false })).cleared).toBeNull()
    expect((await importAccount(env.admin, { email: operator.email, name: null, operator: true })).cleared).toBeNull()
    // A super admin no longer on the WordPress list keeps the operator role given here.
    expect((await importAccount(env.admin, { email: operator.email, name: null, operator: false })).cleared).toBeNull()
    expect(await stateOf(member.id)).toMatchObject({ verified: true, is_admin: false, display_name: 'Registered', ...KEPT })
    expect(await stateOf(operator.id)).toMatchObject({ verified: true, is_admin: true, ...KEPT })
  })

  it('running again keeps the way in an operator set up after the first run', async () => {
    const email = testEmail(env, 'wp')
    const first = await importAccount(env.admin, { email, name: 'Super Admin', operator: true })
    await env.admin.updateTable('users').set({ password: 'hash' }).where('id', '=', first.id).execute()
    await env.admin.insertInto('sessions').values({ user_id: first.id, client: 'web', refresh_token_hash: uid(), expires_at: new Date(Date.now() + DAY) } as never).execute()
    const again = await importAccount(env.admin, { email, name: 'Super Admin', operator: true })
    expect(again).toEqual({ id: first.id, cleared: null })
    expect(await stateOf(first.id)).toMatchObject({ verified: true, is_admin: true, password: 'hash', sessions: 1 })
  })
})
