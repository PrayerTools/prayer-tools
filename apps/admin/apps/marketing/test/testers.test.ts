import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { jsonb } from '../lib/db'
import { orgTesters, pickTesters, TESTER_TAG } from '../lib/testers'
import { addPerson, cleanup, closeEnv, createSite, testEnv, type TestEnv } from './helpers'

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

async function member(orgId: string, name: string, verified = true): Promise<{ id: string, email: string }> {
  const email = `${name.toLowerCase()}-${Math.random().toString(36).slice(2, 8)}@test.example`
  env.emails.push(email)
  const row = await env.admin.insertInto('users').values({ email, display_name: name, verified, created: new Date(), updated: new Date() }).returning('id').executeTakeFirstOrThrow()
  await env.admin.insertInto('memberships').values({ user_id: row.id, org_id: orgId, roles: sql`'{admin}'::text[]` as never, created_at: new Date(), updated_at: new Date() }).execute()
  return { id: row.id, email }
}

describe('testers', () => {
  it('are the team with verified addresses and contacts tagged "tester", the signed-in member first', async () => {
    const site = await createSite(env)
    const me = await member(site.orgId, 'Zara')
    const other = await member(site.orgId, 'Ana')
    await member(site.orgId, 'Unverified', false)
    const tagged = await addPerson(env, site, { name: 'Tess Tester' })
    await addPerson(env, site, { name: 'Not Tagged' })
    await withOrg(env.app, site.orgId, tx => tx.insertInto('records_field_entries' as never).values({ record_id: tagged.contactId, field_key: 'tags', payload: jsonb({ value: TESTER_TAG }), normalized_value: TESTER_TAG } as never).execute())

    const testers = await withOrg(env.app, site.orgId, tx => orgTesters(tx, site.orgId, me.id))
    expect(testers.map(t => [t.id, t.self])).toEqual([
      [`user:${me.id}`, true],
      [`user:${other.id}`, false],
      [`contact:${tagged.contactId}`, false]
    ])
    expect(testers[2]).toMatchObject({ name: 'Tess Tester', address: tagged.email })
  })

  it('send to the member alone when nobody is named, and refuse anyone who isn\'t a tester', () => {
    const testers = [
      { id: 'user:a', name: 'A', address: 'a@x.example', self: true },
      { id: 'contact:b', name: 'B', address: 'b@x.example', self: false }
    ]
    expect(pickTesters(testers, undefined).map(t => t.id)).toEqual(['user:a'])
    expect(pickTesters(testers, ['contact:b', 'contact:b']).map(t => t.id)).toEqual(['contact:b'])
    expect(() => pickTesters(testers, ['contact:c'])).toThrow(/only to the team/)
    expect(() => pickTesters(testers, Array.from({ length: 21 }, (_, i) => `user:${i}`))).toThrow(/20 testers/)
  })
})
