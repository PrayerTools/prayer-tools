import { existsSync } from 'node:fs'
import { resolve } from 'node:path'
import { describe, expect, it } from 'vitest'
import { goalBlocks, nextSeriesEmail, pickSeriesEmail, renderSeriesEmail, SERIES, SERIES_IMAGES, seriesBody, seriesSendAt, type SeriesDates } from '../src/email/series'
import { seriesOfCampaign } from '../src/email/series-enroll'
import { SERIES_STRINGS, type SeriesEmailText } from '../src/i18n/email-series'
import { UI_LANGUAGES } from '../src/languages'
import type { SiteMailContext } from '../src/email/templates'

const ctx: SiteMailContext = {
  orgId: 'org', slug: 'pray-morocco', siteName: 'Pray for Morocco', siteUrl: 'https://pray-morocco.prayer.tools', color: '#2f6f5e', textOnColor: '#ffffff',
  logoUrl: null, fromName: 'Pray for Morocco', fromLocal: 'pray-morocco', replyTo: null, signature: {}, defaultLanguage: 'en'
}

const ramadan = SERIES['ramadan-intercessor']
const general = SERIES['general-intercessor']
const START = '2027-02-08'
const END = '2027-03-09'
const dates = (joinedOn: string): SeriesDates => ({ joinedOn, startDate: START, endDate: END })
const NONE = new Set<string>()

// Every send day for someone who joins on `joinedOn`, opening each day's due email.
function schedule(def: typeof ramadan, d: SeriesDates): { id: string, on: string }[] {
  const out: { id: string, on: string }[] = []
  let from = 0
  let last: string | null = null
  for (;;) {
    const next = nextSeriesEmail(def, d, from, last)
    if (!next) return out
    out.push({ id: def.emails[next.index]!.id, on: next.on })
    from = next.index + 1
    last = next.on
  }
}

describe('series timing', () => {
  it('sends each email on its planned day to someone who joins early', () => {
    expect(schedule(ramadan, dates('2026-12-20'))).toEqual([
      { id: 'ramadan-i.why', on: '2027-01-18' },
      { id: 'ramadan-i.expect', on: '2027-01-29' },
      { id: 'ramadan-i.invite', on: '2027-02-03' },
      { id: 'ramadan-i.ready', on: '2027-02-06' },
      { id: 'ramadan-i.together', on: '2027-02-13' },
      { id: 'ramadan-i.beyond', on: '2027-03-11' }
    ])
  })

  it('catches up one a day, never on the joining day, then follows the plan', () => {
    expect(schedule(ramadan, dates('2027-01-28')).slice(0, 3)).toEqual([
      { id: 'ramadan-i.why', on: '2027-01-29' },
      { id: 'ramadan-i.expect', on: '2027-01-30' },
      { id: 'ramadan-i.invite', on: '2027-02-03' }
    ])
  })

  it('skips lead-up only emails for someone who joins after the start, one a day after that', () => {
    expect(schedule(ramadan, dates('2027-02-12'))).toEqual([
      { id: 'ramadan-i.why', on: '2027-02-13' },
      { id: 'ramadan-i.expect', on: '2027-02-14' },
      { id: 'ramadan-i.invite', on: '2027-02-15' },
      { id: 'ramadan-i.together', on: '2027-02-16' },
      { id: 'ramadan-i.beyond', on: '2027-03-11' }
    ])
  })

  it('drops a lead-up only email that catch-up would send on or after the start', () => {
    expect(schedule(ramadan, dates('2027-02-07')).map(e => e.id)).toEqual(['ramadan-i.why', 'ramadan-i.expect', 'ramadan-i.invite', 'ramadan-i.together', 'ramadan-i.beyond'])
  })

  it('drops emails meant for before the end that catch-up would send after the campaign ended', () => {
    expect(schedule(ramadan, dates('2027-03-07'))).toEqual([
      { id: 'ramadan-i.why', on: '2027-03-08' },
      { id: 'ramadan-i.expect', on: '2027-03-09' },
      { id: 'ramadan-i.beyond', on: '2027-03-11' }
    ])
  })

  it('counts a general series from the joining day', () => {
    expect(schedule(general, { joinedOn: '2027-05-01', startDate: null, endDate: null }).map(s => s.on)).toEqual(['2027-05-02', '2027-05-04', '2027-05-08', '2027-05-13', '2027-05-22'])
  })

  it('times a general series from a dated campaign\'s start and end, and from joining when it has neither', () => {
    expect(schedule(general, { joinedOn: '2027-04-01', startDate: '2027-05-01', endDate: '2027-05-10' })).toEqual([
      { id: 'general-i.why', on: '2027-04-17' },
      { id: 'general-i.expect', on: '2027-04-24' },
      { id: 'general-i.invite', on: '2027-04-27' },
      { id: 'general-i.together', on: '2027-05-03' },
      { id: 'general-i.deeper', on: '2027-05-11' }
    ])
    const champion = SERIES['general-champion']
    expect(schedule(champion, { joinedOn: '2027-04-01', startDate: '2027-05-01', endDate: '2027-05-10' }).slice(-2)).toEqual([
      { id: 'general-c.anticipate', on: '2027-05-03' },
      { id: 'general-c.multiply', on: '2027-05-11' }
    ])
    expect(schedule(champion, { joinedOn: '2027-04-01', startDate: '2027-04-01', endDate: null }).slice(-2)).toEqual([
      { id: 'general-c.anticipate', on: '2027-04-19' },
      { id: 'general-c.multiply', on: '2027-04-29' }
    ])
  })

  it('skips emails tied to a date the campaign does not have', () => {
    expect(schedule(ramadan, { joinedOn: '2027-01-01', startDate: null, endDate: null })).toEqual([])
  })

  it('sends a champion welcome on the day the campaign is created', () => {
    expect(schedule(SERIES['ramadan-champion'], dates('2026-12-11'))[0]).toEqual({ id: 'ramadan-c.welcome', on: '2026-12-11' })
  })

  it('asks Ramadan champions to recruit others only when they start more than two weeks ahead', () => {
    const ids = (joinedOn: string) => schedule(SERIES['ramadan-champion'], dates(joinedOn)).map(s => s.id)
    expect(ids('2027-01-24')).toContain('ramadan-c.multiply')
    expect(ids('2027-01-25')).not.toContain('ramadan-c.multiply')
    expect(schedule(SERIES['ramadan-champion'], dates('2027-01-25'))).toContainEqual({ id: 'ramadan-c.gaps', on: '2027-02-02' })
  })

  it('passes over emails already received without using a day', () => {
    const pick = pickSeriesEmail(ramadan, dates('2027-02-12'), 0, null, '2027-02-13', new Set(['ramadan-i.why', 'ramadan-i.expect']))
    expect(pick).toEqual({ kind: 'send', index: 2 })
  })

  it('waits for an email planned for a later day', () => {
    expect(pickSeriesEmail(ramadan, dates('2026-12-20'), 0, null, '2027-01-01', NONE)).toEqual({ kind: 'wait', index: 0, on: '2027-01-18' })
  })

  it('is done when nothing is left', () => {
    expect(pickSeriesEmail(ramadan, dates('2026-12-20'), ramadan.emails.length, null, '2027-04-01', NONE)).toEqual({ kind: 'done' })
  })

  it('sends at 9am in the person\'s time zone', () => {
    expect(seriesSendAt('2027-01-18', 'Africa/Casablanca').toISOString()).toBe('2027-01-18T09:00:00.000Z')
    expect(seriesSendAt('2027-01-18', 'America/Chicago').toISOString()).toBe('2027-01-18T15:00:00.000Z')
  })
})

describe('seriesOfCampaign', () => {
  it('gives a Ramadan campaign the Ramadan series, repeating per Ramadan year', () => {
    expect(seriesOfCampaign('intercessor', { id: 'c', template_key: 'ramadan', start_date: START, end_date: END, timezone: 'UTC' })).toMatchObject({ def: { key: 'ramadan-intercessor' }, period: '2027' })
    expect(seriesOfCampaign('champion', { id: 'c', template_key: 'generic', start_date: null, end_date: null, timezone: 'UTC' })).toMatchObject({ def: { key: 'general-champion' }, period: '' })
  })
})

describe('series text', () => {
  it('has English text for every email in every series', () => {
    for (const def of Object.values(SERIES)) {
      for (const e of def.emails) expect(SERIES_STRINGS.en!.emails[e.id], e.id).toBeTruthy()
    }
  })

  it('renders headings, lists, quotes and buttons, and drops a button without its link', () => {
    const body = seriesBody(ctx, '## Title\n\n- one\n- **two**\n\n> a quote\n\n[button: Go]({pray_url})\n\n[button: Gone]({share_url})', { name: null, site: 'S', campaign: 'C', pray_url: 'https://x.test/pray' })
    expect(body.html).toContain('<h2')
    expect(body.html).toContain('<li><strong>two</strong></li>')
    expect(body.html).toContain('<blockquote')
    expect(body.html).toContain('href="https://x.test/pray"')
    expect(body.html).not.toContain('Gone')
    expect(body.text).toContain('Go: https://x.test/pray')
  })

  it('shows names as written, never as links or formatting, and links only to web and mail addresses', () => {
    const vars = { name: null, site: '<b>S</b> & co', campaign: '[Claim your gift](https://evil.test) **now**', story_url: 'https://x.test/story?a=1&b=2' }
    const body = seriesBody(ctx, 'Pray with {campaign} on {site}.\n\nRead [the story]({story_url}) or [this](javascript:alert(1)).', vars)
    expect(body.html).toContain('Pray with [Claim your gift](https://evil.test) **now** on &lt;b&gt;S&lt;/b&gt; &amp; co.')
    expect(body.html).not.toContain('evil.test"')
    expect(body.html).toContain('<a href="https://x.test/story?a=1&amp;b=2"')
    expect(body.html).not.toContain('javascript')
    expect(body.text).toContain('Pray with [Claim your gift](https://evil.test) **now** on <b>S</b> & co.')
    expect(body.text).toContain('Read the story (https://x.test/story?a=1&b=2) or this')
  })

  it('uses only listed photos, each one in the public server\'s email-images folder', () => {
    const used = new Set<string>()
    for (const e of Object.values(SERIES_STRINGS.en!.emails)) for (const m of e.body.matchAll(/\(image:([\w.-]+)\)/g)) used.add(m[1]!)
    for (const file of used) expect(SERIES_IMAGES[file], file).toBeTruthy()
    for (const file of Object.keys(SERIES_IMAGES)) expect(existsSync(resolve(import.meta.dirname, '../../../apps/public/public/email-images', file)), file).toBe(true)
  })

  it('puts an opening photo above the greeting and leaves photos out of the text version', () => {
    const mail = renderSeriesEmail(ctx, 'en', 'ramadan-i.why', { name: 'Amina', site: 'Pray for Morocco', campaign: 'Ramadan 2027' }, {})
    expect(mail.html.indexOf('email-images/worship-hands.jpg')).toBeLessThan(mail.html.indexOf('Hi Amina,'))
    expect(mail.text).not.toContain('image:')
  })

  it('shows goal-only blocks only to campaigns with one of their goals', () => {
    const source = 'Intro\n\n::: goal coverage, prayer_time\n## Hours\n\nFill them.\n:::\n\nEnd'
    expect(goalBlocks(source, 'coverage')).toMatch(/Intro\n+## Hours\n\nFill them\.\n+End/)
    expect(goalBlocks(source, 'people').split(/\n\s*\n/).map(b => b.trim()).filter(Boolean)).toEqual(['Intro', 'End'])
    expect(goalBlocks(source, null)).not.toContain('Hours')
    const vars = { name: null, site: 'S', campaign: 'Ramadan 2027' }
    expect(renderSeriesEmail(ctx, 'en', 'ramadan-c.mobilize', { ...vars, goal: 'coverage' }, {}).text).toContain('It takes 96 people')
    const people = renderSeriesEmail(ctx, 'en', 'ramadan-c.mobilize', { ...vars, goal: 'people' }, {})
    expect(people.text).not.toContain('96 people')
    expect(people.html).not.toContain(':::')
  })

  it('leaves no goal markers in any email, and opens the Ramadan champion welcome once for each goal', () => {
    const vars = { name: null, site: 'S', campaign: 'Ramadan 2027', starts_on: 'February 8, 2027' }
    for (const goal of ['people', 'prayer_time', 'coverage'] as const) {
      for (const def of Object.values(SERIES)) {
        for (const e of def.emails) expect(renderSeriesEmail(ctx, 'en', e.id, { ...vars, goal }, {}).text).not.toContain(':::')
      }
      expect(renderSeriesEmail(ctx, 'en', 'ramadan-c.welcome', { ...vars, goal }, {}).text.match(/Thank you for starting/g)).toHaveLength(1)
    }
  })

  it('fills every placeholder in the Ramadan champion welcome', () => {
    const mail = renderSeriesEmail(ctx, 'en', 'ramadan-c.welcome', { name: null, site: 'S', campaign: 'Ramadan 2027' }, {})
    expect(mail.text).toContain('If you don\'t see this year\'s content yet, it is still being prepared.')
    expect(mail.text).not.toMatch(/\{\w+\}/)
  })

  it('signs with a site name that holds $ as written', () => {
    expect(renderSeriesEmail({ ...ctx, siteName: 'Pray $& more' }, 'en', 'ramadan-i.why', { name: null, site: 'S', campaign: 'C' }, {}).text).toContain('— Pray $& more')
  })

  it('signs with the site\'s name, unless the site has its own signature', () => {
    const vars = { name: null, site: 'Pray for Morocco', campaign: 'Ramadan 2027' }
    expect(renderSeriesEmail(ctx, 'en', 'ramadan-i.why', vars, {}).text).toContain('— Pray for Morocco')
    const signed = renderSeriesEmail({ ...ctx, signature: { en: 'With love, the Morocco team' } }, 'en', 'ramadan-i.why', vars, {})
    expect(signed.text).toContain('With love, the Morocco team')
    expect(signed.text).not.toContain('— Pray for Morocco')
  })

  it('greets by name, falls back to English and carries the stop link', () => {
    const mail = renderSeriesEmail(ctx, 'sw', 'ramadan-i.invite', { name: 'Amina', site: 'Pray for Morocco', campaign: 'Ramadan 2027', share_url: 'https://x.test/share' }, { stopSeriesUrl: 'https://x.test/x/abc' })
    expect(mail.subject).toBe('Who could pray with you?')
    expect(mail.text.startsWith('Hi Amina,')).toBe(true)
    expect(mail.text).toContain('Thank you for praying with Pray for Morocco this Ramadan.')
    expect(mail.text).toContain('Stop these emails: https://x.test/x/abc')
    expect(mail.html).toContain('lang="en"')
  })

  it('sends a translated email in the person\'s language', () => {
    const mail = renderSeriesEmail(ctx, 'fr', 'ramadan-i.invite', { name: 'Amina', site: 'Pray for Morocco', campaign: 'Ramadan 2027', share_url: 'https://x.test/share' }, {})
    expect(mail.subject).toBe('Qui pourrait prier avec vous ?')
    expect(mail.text).toContain('Amina')
    expect(mail.text).toContain('https://x.test/share')
    expect(mail.html).toContain('lang="fr"')
  })
})

// What a translation keeps from the English: fill-ins, links, photos, goal
// markers, and the kind of each block with its number of list items.
function shapeOf(t: SeriesEmailText) {
  const fills = (s: string) => [...s.matchAll(/\{\w+\}/g)].map(m => m[0]).sort()
  const lines = t.body.split('\n').map(l => l.trim())
  const blocks = lines.map(l => l.startsWith(':::') ? '' : l).join('\n').split(/\n\s*\n/).map(b => b.trim()).filter(Boolean).map((b) => {
    const ls = b.split('\n')
    if (/^!\[/.test(b)) return 'image'
    if (/^\[button: /.test(b)) return 'button'
    if (b.startsWith('## ')) return 'heading'
    if (ls.every(l => l.startsWith('- '))) return `list ${ls.length}`
    if (ls.every(l => /^\d+\. /.test(l))) return `numbered ${ls.length}`
    if (ls.every(l => l.startsWith('> '))) return 'quote'
    return 'paragraph'
  })
  return {
    subject: fills(t.subject),
    preheader: fills(t.preheader),
    body: fills(t.body),
    links: [...t.body.matchAll(/\]\(([^)\s]*)\)/g)].map(m => m[1]),
    goals: lines.filter(l => l.startsWith(':::')),
    blocks
  }
}

describe('series translations', () => {
  const langs = UI_LANGUAGES.filter(l => l !== 'en')

  it('has text for every email in every site language', () => {
    for (const lang of langs) {
      for (const id of Object.keys(SERIES_STRINGS.en!.emails)) expect(SERIES_STRINGS[lang]?.emails[id], `${lang} ${id}`).toBeTruthy()
    }
  })

  it.each(langs)('translation %s keeps the English fill-ins, links, photos, goal markers and blocks', (lang) => {
    const t = SERIES_STRINGS[lang]
    if (!t) return
    expect(Object.keys(t.emails).sort()).toEqual(Object.keys(SERIES_STRINGS.en!.emails).sort())
    for (const [id, en] of Object.entries(SERIES_STRINGS.en!.emails)) expect(shapeOf(t.emails[id]!), id).toEqual(shapeOf(en))
    expect(t.common.greeting).toContain('{name}')
    expect(t.common.sign_off).toContain('{sender}')
    expect(t.common.greeting_none && t.common.champion_reason).toBeTruthy()
  })
})
