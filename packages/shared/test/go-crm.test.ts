import { describe, expect, it, vi } from 'vitest'
import { championRequest, goCrmConfig, goCrmTransferToken, newsRequest, ramadanOf, sendGoCrm } from '../src/go-crm'

const cfg = { url: 'https://contact.example.org', token: 'secret-token', site: 'prayer.tools' }
const dated = (start: string, end: string, template: string | null = 'generic') =>
  ({ template_key: template, start_mode: 'date' as const, start_date: start, end_mode: 'date' as const, end_date: end })

describe('goCrmConfig', () => {
  it('is off unless all three settings are set', () => {
    expect(goCrmConfig({ PT_GO_CRM_URL: 'https://x.org', PT_GO_CRM_TOKEN: 't' })).toBeNull()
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
  it('places a campaign over Ramadan in its year', () => {
    expect(ramadanOf(dated('2027-02-08', '2027-03-09', 'ramadan'))).toEqual({ year: 2027 })
    expect(ramadanOf(dated('2027-02-01', '2027-03-15'))).toEqual({ year: 2027 })
  })

  it('is null for other campaigns', () => {
    expect(ramadanOf(dated('2027-05-01', '2027-05-30'))).toBeNull()
  })
})

describe('newsRequest', () => {
  it('subscribes to Prayer.Tools News and the campaign-subscriber list', () => {
    const req = newsRequest({ kind: 'news', email: 'a@b.org', name: 'Ann', source: 'p4m_campaign_signup', campaignName: 'Pray for X', ramadan: false, ramadanYear: null })
    expect(req.path).toBe('/wp-json/crm-email/create')
    expect(req.body).toEqual({ email: 'a@b.org', name: 'Ann', source: 'p4m_campaign_signup', lists: ['list_23', 'list_29'], named_tags: { p4m_campaign_name: 'Pray for X' } })
  })

  it('adds the Ramadan lists and tag, with the year list when known', () => {
    const req = newsRequest({ kind: 'news', email: 'a@b.org', name: null, source: 'p4m_campaign_signup', campaignName: null, ramadan: true, ramadanYear: 2026 })
    expect(req.body).toMatchObject({ lists: ['list_23', 'list_29', 'list_31', 'list_43'], tags: ['p4m_ramadan_subscriber'] })
    const next = newsRequest({ kind: 'news', email: 'a@b.org', name: null, source: 'p4m_campaign_signup', campaignName: null, ramadan: true, ramadanYear: 2027 })
    expect(next.body.lists).toEqual(['list_23', 'list_29', 'list_31', 'list_54'])
    const unlisted = newsRequest({ kind: 'news', email: 'a@b.org', name: null, source: 'p4m_campaign_signup', campaignName: null, ramadan: true, ramadanYear: 2028 })
    expect(unlisted.body.lists).toEqual(['list_23', 'list_29', 'list_31'])
  })
})

describe('championRequest', () => {
  const person = { email: 'c@d.org', name: 'Cam' }

  it('sends a new site as a campaign creator', () => {
    const req = championRequest({ kind: 'champion', userId: 'u', orgId: 'o', ramadan: false, ramadanYear: null }, person, 'https://x.prayer.tools')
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
    const req = championRequest({ kind: 'champion', userId: 'u', orgId: 'o', ramadan: true, ramadanYear: 2026 }, person, null)
    expect(req.body.tags).toEqual({ values: [{ value: 'add_to_mailing_list_30' }, { value: 'add_to_mailing_list_44' }, { value: 'Ramadan 2026 Champion' }] })
    expect(req.body).not.toHaveProperty('instance_links')
    const next = championRequest({ kind: 'champion', userId: 'u', orgId: 'o', ramadan: true, ramadanYear: 2027 }, person, null)
    expect(next.body.tags).toEqual({ values: [{ value: 'add_to_mailing_list_30' }, { value: 'add_to_mailing_list_55' }, { value: 'Ramadan 2027 Champion' }] })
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
