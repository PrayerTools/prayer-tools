import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest'
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { openStaffContactThread } from '@prayertools/shared/staff-contact'
import { isStaffContactTopic } from '@prayertools/shared/staff-contact-topics'
import { cleanup, closeEnv, createSite, testEmail, testEnv, type TestEnv } from './helpers'

let env: TestEnv
beforeAll(() => { env = testEnv() })
afterEach(async () => { await cleanup(env) })
afterAll(async () => { await closeEnv(env) })

async function member(orgId: string, role: string): Promise<string> {
  const row = await env.admin.insertInto('users').values({ email: testEmail(env, role), display_name: role, created: new Date(), updated: new Date() }).returning('id').executeTakeFirstOrThrow()
  env.users.push(row.id)
  await env.admin.insertInto('memberships').values({ user_id: row.id, org_id: orgId, roles: sql`${`{${role}}`}::text[]` as never, created_at: new Date(), updated_at: new Date() }).execute()
  return row.id
}

describe('the platform contact form', () => {
  it('opens a tagged thread in the org and notifies its admins', async () => {
    const { orgId } = await createSite(env)
    const admin = await member(orgId, 'admin')
    await member(orgId, 'pt-editor')
    const email = testEmail(env, 'writer')
    const { conversationId } = await withOrg(env.app, orgId, tx => openStaffContactThread(tx, orgId, { email, name: 'Writer Person', topic: 'testimony', message: 'God answered\n\nThe <b>whole</b> story' }))

    const { thread, message, notified, consents } = await withOrg(env.app, orgId, async tx => ({
      thread: await tx.selectFrom('inbox_conversations').select(['subject', 'status', 'source', 'tags']).where('id', '=', conversationId).executeTakeFirstOrThrow(),
      message: await tx.selectFrom('inbox_messages').select(['from_email', 'body_text', 'body_html']).where('conversation_id', '=', conversationId).executeTakeFirstOrThrow(),
      notified: await tx.selectFrom('notifications').select(['user_id', 'link']).where('link', '=', `/inbox/${conversationId}`).execute(),
      consents: await tx.selectFrom('crm_channel_consents').select('purpose').execute()
    }))
    expect(thread).toEqual({ subject: 'Testimony: God answered', status: 'open', source: 'contact_form', tags: ['contact', 'testimony'] })
    expect(message.from_email).toBe(email)
    expect(message.body_text).toContain('The <b>whole</b> story')
    expect(message.body_html).toContain('&lt;b&gt;whole')
    expect(notified.map(n => n.user_id)).toEqual([admin])
    expect(consents).toEqual([])
  })

  it('accepts only its own topics', () => {
    expect(isStaffContactTopic('gift')).toBe(true)
    expect(isStaffContactTopic('toString')).toBe(false)
    expect(isStaffContactTopic(undefined)).toBe(false)
  })
})
