// Topics of Prayer.Tools' own contact form, shared by the page and the server.
// Each topic's label starts the thread's subject; its key is a tag on the thread.
export const STAFF_CONTACT_TOPICS = {
  question: 'Question',
  gift: 'Giving',
  testimony: 'Testimony',
  translation: 'Translation',
  writing: 'Writing'
} as const

export type StaffContactTopic = keyof typeof STAFF_CONTACT_TOPICS

export function isStaffContactTopic(value: unknown): value is StaffContactTopic {
  return typeof value === 'string' && Object.hasOwn(STAFF_CONTACT_TOPICS, value)
}
