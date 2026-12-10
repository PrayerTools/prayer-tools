import { describe, expect, test } from 'bun:test'
import { parseLandingDraft } from '../server/utils/editor'

describe('parseLandingDraft', () => {
  test('keeps valid campaign answers and drops the rest', () => {
    const d = parseLandingDraft({
      campaign: { name: '  Ramadan 2027 ', start_mode: 'date', start_date: '2027-02-08', end_mode: 'sometimes', end_date: '2027-02-30', goal: 'coverage', goal_target: -3, cadence: 'daily', track_time: false, slug: 'x' }
    })
    expect(d.campaign).toEqual({ name: 'Ramadan 2027', start_mode: 'date', start_date: '2027-02-08', goal: 'coverage', cadence: 'daily', track_time: false })
  })

  test('a cleared date or target stays cleared', () => {
    expect(parseLandingDraft({ campaign: { end_date: null, goal_target: null } }).campaign).toEqual({ end_date: null, goal_target: null })
  })

  test('a one-letter name is left out', () => {
    expect(parseLandingDraft({ campaign: { name: 'R' } }).campaign).toEqual({})
  })

  test('languages keep known codes, and the default falls back to the first', () => {
    expect(parseLandingDraft({ languages: { languages: ['fr', 'xx', 'en', 'fr'], default_language: 'de' } }).languages).toEqual({ languages: ['fr', 'en'], default_language: 'fr' })
    expect(parseLandingDraft({ languages: { languages: ['xx'] } }).languages).toBeUndefined()
  })

  test('no campaign or languages when the editor sends none', () => {
    const d = parseLandingDraft({ landing: {} })
    expect(d.campaign).toBeUndefined()
    expect(d.languages).toBeUndefined()
  })
})
