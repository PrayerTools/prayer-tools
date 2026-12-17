import { describe, expect, it } from 'vitest'
import { registerEmailBlock } from '../lib/blocks'
import { builtinBlocks } from '../lib/blocks-builtin'
import { applyTexts, deriveTranslations, extractTexts, untranslatedCount } from '../lib/builder-content'
import { pickLanguage } from '../lib/render'
import type { EmailVersions, TiptapDoc } from '../lib/types'

for (const b of builtinBlocks) registerEmailBlock(b)

const text = (t: string) => [{ type: 'text', text: t }]
const design: TiptapDoc = {
  type: 'doc',
  content: [
    { type: 'heading', attrs: { level: 2, uid: 'h1' }, content: text('Ramadan is coming') },
    { type: 'mktSection', attrs: { uid: 's1', background: '#eef2ff' }, content: [
      { type: 'paragraph', attrs: { uid: 'p1' }, content: [{ type: 'text', text: 'Pray ', marks: [{ type: 'bold' }] }, { type: 'text', text: 'with us' }] }
    ] },
    { type: 'mktButton', attrs: { uid: 'b1', label: 'Sign up', href: 'https://prayer.tools', color: '#2563eb', align: 'center' } },
    { type: 'paragraph', attrs: { uid: 'p2' } }
  ]
}

describe('builder content', () => {
  it('reads the design\'s words by block id: text blocks, and blocks\' text fields', () => {
    expect(extractTexts(design)).toEqual({
      'h1': text('Ramadan is coming'),
      'p1': [{ type: 'text', text: 'Pray ', marks: [{ type: 'bold' }] }, { type: 'text', text: 'with us' }],
      'b1.label': 'Sign up'
    })
  })

  it('puts a translation\'s words into the design, keeping the layout and every untranslated word', () => {
    const fr = applyTexts(design, { 'h1': text('Le Ramadan arrive'), 'b1.label': 'S\'inscrire' })
    expect(fr.content![0]).toMatchObject({ type: 'heading', attrs: { uid: 'h1' }, content: text('Le Ramadan arrive') })
    expect(fr.content![1]!.content![0]!.content).toEqual(design.content![1]!.content![0]!.content)
    expect(fr.content![2]!.attrs).toMatchObject({ label: 'S\'inscrire', href: 'https://prayer.tools', color: '#2563eb' })
    expect(untranslatedCount(design, { 'h1': text('x'), 'b1.label': 'y' })).toBe(1)
  })

  it('rebuilds every translation from the source design on save', () => {
    const versions: EmailVersions = {
      en: { subject: 'Hi', content: design },
      fr: { subject: 'Salut', content: { type: 'doc', content: [] }, texts: { h1: text('Le Ramadan arrive') } }
    }
    const out = deriveTranslations(versions, 'en')
    expect(out.fr!.content.content).toHaveLength(4)
    expect(out.fr!.content.content![0]!.content).toEqual(text('Le Ramadan arrive'))
  })

  it('sends the source language to readers of a translation that is not finished', () => {
    const all = { 'h1': text('a'), 'p1': text('b'), 'b1.label': 'c' }
    const versions = (texts: Record<string, unknown>): EmailVersions => deriveTranslations({
      en: { subject: 'Hi', content: design },
      fr: { subject: 'Salut', content: design, texts: texts as never }
    }, 'en')
    expect(pickLanguage(versions({ h1: text('a') }), 'en', 'fr')).toBe('en')
    expect(pickLanguage(versions(all), 'en', 'fr')).toBe('fr')
  })
})
