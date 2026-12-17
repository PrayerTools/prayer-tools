// prayer.tools' built-in email templates: a starting point a site or the
// staff org copies and makes its own. English; teams translate their copy.
import type { TiptapDoc, TiptapNode } from './db/schema'

interface BuiltinTemplate {
  key: string
  name: string
  description: string
  versions: Record<string, { subject: string, preheader?: string, content: TiptapDoc }>
  source_language: string
}

const p = (text: string): TiptapNode => ({ type: 'paragraph', content: [{ type: 'text', text }] })
const h = (text: string): TiptapNode => ({ type: 'heading', attrs: { level: 2 }, content: [{ type: 'text', text }] })
const list = (...items: string[]): TiptapNode => ({ type: 'bulletList', content: items.map(t => ({ type: 'listItem', content: [p(t)] })) })
const button = (label: string, href: string): TiptapNode => ({ type: 'button', attrs: { label, href } })
const doc = (...content: TiptapNode[]): TiptapDoc => ({ type: 'doc', content })

function template(key: string, name: string, description: string, subject: string, preheader: string, content: TiptapDoc): BuiltinTemplate {
  return { key, name, description, versions: { en: { subject, preheader, content } }, source_language: 'en' }
}

export const SITE_TEMPLATES: BuiltinTemplate[] = [
  template('launch', 'Campaign launch', 'Invite people to pray in a campaign that is about to start.',
    '{campaign_name} starts soon', 'Choose a time to pray with us.',
    doc(
      p('Dear {first_name},'),
      p('{campaign_name} starts soon, and we would love you to pray with us.'),
      h('How you can take part'),
      list('Choose a time each day to pray.', 'Use the prayer guide we send each day.', 'Invite a friend to pray with you.'),
      button('Choose a prayer time', '{site_link}'),
      p('Thank you for standing with us in prayer.')
    )),
  template('update', 'Prayer update', 'Share news and answers to prayer during a campaign.',
    'An update from {site_name}', 'What God is doing, and how to keep praying.',
    doc(
      p('Dear {first_name},'),
      p('Thank you for praying. Here is what has happened since we started.'),
      h('Answers to prayer'),
      p('Share one or two stories here.'),
      h('Please keep praying for'),
      list('A first prayer request.', 'A second prayer request.'),
      button('Pray today', '{site_link}')
    )),
  template('thanks', 'Thank you', 'Thank everyone after a campaign ends.',
    'Thank you for praying', 'Together we covered {past_campaign} in prayer.',
    doc(
      p('Dear {first_name},'),
      p('{past_campaign} has ended. Thank you for every prayer you prayed.'),
      p('Share what the prayer covered and any stories you have heard.'),
      p('We will let you know when we pray together again.')
    ))
]

export const STAFF_TEMPLATES: BuiltinTemplate[] = [
  template('newsletter', 'Newsletter', 'A regular round-up of news.',
    'News from {org_name}', 'What is new, and how to pray.',
    doc(
      p('Dear {first_name},'),
      h('What is new'),
      p('Share the main news here.'),
      h('Campaigns to pray with'),
      list('A campaign starting soon.', 'Another one to join.'),
      h('How to pray this month'),
      p('One focus for prayer.')
    )),
  template('announcement', 'Announcement', 'One piece of news with one thing to do.',
    'Something new from {org_name}', 'One thing we want you to know.',
    doc(
      p('Dear {first_name},'),
      p('Say the news in a sentence or two.'),
      p('Say why it matters and what you are asking people to do.'),
      button('Find out more', 'https://prayer.tools')
    ))
]
