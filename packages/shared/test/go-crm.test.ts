import { describe, expect, it, vi } from 'vitest'
import { championRequest, goCrmConfig, goCrmSignature, goCrmTransferToken, newsRequest, ramadanOf, sendGoCrm, statusRequest, subscribeRequest, unsubscribeRequest, verifyGoCrmSignature } from '../src/go-crm'

const cfg = { url: 'https://contact.example.org', token: 'secret-token', site: 'prayer.tools' }
const person = { email: 'a@b.org', name: 'Ann' }

describe('goCrmConfig', () => {
  it('is off unless all three settings are set', () => {
    expect(goCrmConfig({ PT_GO_CRM_URL: 'https://x.org', PT_GO_CRM_TOKEN: 't' })).toBeNull()
    expect(goCrmConfig({ PT_GO_CRM_URL: '', PT_GO_CRM_TOKEN: 't', PT_GO_CRM_SITE: 'prayer.tools' })).toBeNull()
    expect(goCrmConfig({ PT_GO_CRM_URL: 'https://x.org/', PT_GO_CRM_TOKEN: 't', PT_GO_CRM_SITE: 'prayer.tools' }))
      .toEqual({ url: 'https://x.org', token: 't', site: 'prayer.tools' })
  })
})

describe('goCrmTransferToken', () => {
  it('matches the Disciple.Tools site-link token for the UTC hour', () => {
    expect(goCrmTransferToken(cfg, new Date('2026-12-07T14:59:00Z'))).toBe('164303088d9f36bd6150f1e517eb1467')
  })
})

describe('ramadanOf', () => {
  it('places a Ramadan-template campaign in the Ramadan its dates overlap', () => {
    expect(ramadanOf({ template_key: 'ramadan', start_date: '2027-02-08', end_date: '2027-03-09' })).toEqual({ year: 2027 })
  })

  it('uses the next Ramadan when the dates overlap none', () => {
    expect(ramadanOf({ template_key: 'ramadan', start_date: '2029-12-20', end_date: null })).toEqual({ year: 2030 })
  })

  it('is null for other templates, even over Ramadan', () => {
    expect(ramadanOf({ template_key: 'generic', start_date: '2027-01-01', end_date: '2027-12-31' })).toBeNull()
    expect(ramadanOf({ template_key: null, start_date: '2027-02-08', end_date: '2027-03-09' })).toBeNull()
  })
})

describe('newsRequest', () => {
  it('subscribes to both news lists and the campaign-subscriber list, exactly', () => {
    const req = newsRequest(person, { name: 'Pray for X', ramadan: null })
    expect(req.path).toBe('/wp-json/crm-email/create')
    expect(req.body).toEqual({ email: 'a@b.org', name: 'Ann', source: 'p4m_campaign_signup', lists: ['list_23', 'list_22', 'list_29'], exact_lists: true, origin: 'prayer.tools', named_tags: { p4m_campaign_name: 'Pray for X' } })
  })

  it('leaves out the campaign tag without a campaign', () => {
    expect(newsRequest(person, null).body).not.toHaveProperty('named_tags')
  })

  it('adds the Ramadan lists and tag, with the year list when known', () => {
    expect(newsRequest(person, { name: 'R', ramadan: { year: 2026 } }).body).toMatchObject({ lists: ['list_23', 'list_22', 'list_29', 'list_31', 'list_43'], tags: ['p4m_ramadan_subscriber'] })
    expect(newsRequest(person, { name: 'R', ramadan: { year: 2027 } }).body.lists).toEqual(['list_23', 'list_22', 'list_29', 'list_31', 'list_54'])
    expect(newsRequest(person, { name: 'R', ramadan: { year: 2028 } }).body.lists).toEqual(['list_23', 'list_22', 'list_29', 'list_31'])
  })
})

describe('list requests', () => {
  it('subscribes to only the lists given', () => {
    expect(subscribeRequest(person, ['list_22'])).toEqual({ path: '/wp-json/crm-email/create', body: { email: 'a@b.org', name: 'Ann', source: 'p4m_campaign_signup', lists: ['list_22'], exact_lists: true, origin: 'prayer.tools' } })
  })

  it('unsubscribes from the lists given', () => {
    expect(unsubscribeRequest('a@b.org', ['list_23'])).toEqual({ path: '/wp-json/crm-email/unsubscribe', body: { email: 'a@b.org', lists: ['list_23'], source: 'prayer.tools', origin: 'prayer.tools' } })
  })

  it('asks for both news lists', () => {
    expect(statusRequest(['a@b.org'])).toEqual({ path: '/wp-json/crm-email/status', body: { emails: ['a@b.org'], lists: ['list_23', 'list_22'] } })
  })
})

describe('verifyGoCrmSignature', () => {
  const now = new Date('2026-12-07T12:00:00Z')
  const ts = String(now.getTime() / 1000)
  const body = '{"email":"a@b.org","removed":["list_22"]}'

  it('accepts the CRM\'s HMAC of the timestamp and body', () => {
    expect(goCrmSignature('s3cret', '1765108800', body)).toBe('86bdbe4b24e482c4fc51ff94549a1acb2ac006d52db3be2484e8009c2fe841db')
    expect(verifyGoCrmSignature('s3cret', ts, goCrmSignature('s3cret', ts, body), body, now)).toBe(true)
  })

  it('refuses another secret, a changed body, an old timestamp or a missing header', () => {
    const sig = goCrmSignature('s3cret', ts, body)
    expect(verifyGoCrmSignature('other', ts, sig, body, now)).toBe(false)
    expect(verifyGoCrmSignature('s3cret', ts, sig, body.replace('22', '23'), now)).toBe(false)
    expect(verifyGoCrmSignature('s3cret', ts, sig, body, new Date(now.getTime() + 600_000))).toBe(false)
    expect(verifyGoCrmSignature('s3cret', undefined, sig, body, now)).toBe(false)
    expect(verifyGoCrmSignature('', ts, sig, body, now)).toBe(false)
  })
})

describe('championRequest', () => {
  const champ = { email: 'c@d.org', name: 'Cam' }

  it('sends a new site as a campaign creator', () => {
    const req = championRequest(champ, 'https://x.prayer.tools', null)
    expect(req.path).toBe('/wp-json/dt-campaign/v1/contact/import')
    expect(req.query).toEqual({ email: 'c@d.org' })
    expect(req.body).toEqual({
      user_info: { name: 'Cam', email: 'c@d.org' },
      source: 'p4m_campaign_create',
      instance_links: 'https://x.prayer.tools',
      tags: { values: [{ value: 'add_to_mailing_list_27' }] },
      steps_taken: { values: [{ value: 'P4M Campaign Creator' }] }
    })
  })

  it('sends a Ramadan campaign to the Ramadan champion lists', () => {
    const req = championRequest(champ, null, { year: 2026 })
    expect(req.body.tags).toEqual({ values: [{ value: 'add_to_mailing_list_30' }, { value: 'add_to_mailing_list_44' }, { value: 'Ramadan 2026 Champion' }] })
    expect(req.body).not.toHaveProperty('instance_links')
    expect(championRequest(champ, null, { year: 2027 }).body.tags).toEqual({ values: [{ value: 'add_to_mailing_list_30' }, { value: 'add_to_mailing_list_55' }, { value: 'Ramadan 2027 Champion' }] })
  })
})

describe('sendGoCrm', () => {
  it('posts JSON with the bearer token and query', async () => {
    const fetchImpl = vi.fn(async () => new Response('{}', { status: 200 }))
    await sendGoCrm(cfg, { path: '/wp-json/x', query: { email: 'a@b.org' }, body: { a: 1 } }, new Date('2026-12-07T14:00:00Z'), fetchImpl as unknown as typeof fetch)
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [URL, RequestInit]
    expect(String(url)).toBe('https://contact.example.org/wp-json/x?email=a%40b.org')
    expect(init.headers).toMatchObject({ 'Authorization': 'Bearer 164303088d9f36bd6150f1e517eb1467' })
    expect(init.body).toBe('{"a":1}')
  })
})
