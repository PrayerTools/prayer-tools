// Messages to Prayer.Tools itself, sent from its own pages into the staff org's inbox.
import type { Tx } from './db/scope'
import { upsertContact } from './crm'
import { notifyInboxThread, openInboxThread } from './inbox'
import { STAFF_CONTACT_TOPICS, type StaffContactTopic } from './staff-contact-topics'

// Runs inside the staff org. `email` is already normalized.
export async function openStaffContactThread(tx: Tx, staffOrgId: string, input: { email: string, name: string | null, topic: StaffContactTopic, message: string }): Promise<{ conversationId: string }> {
  const contact = await upsertContact(tx, { email: input.email, name: input.name, source: 'contact form' })
  const subject = `${STAFF_CONTACT_TOPICS[input.topic]}: ${input.message.split('\n')[0]!.slice(0, 80)}`
  const thread = await openInboxThread(tx, { channelId: contact.channelId, fromEmail: input.email, fromName: input.name, subject, body: input.message, source: 'contact_form', tags: ['contact', input.topic] })
  await notifyInboxThread(tx, staffOrgId, { conversationId: thread.conversationId, fromEmail: input.email, fromName: input.name, subject, body: input.message })
  return thread
}
