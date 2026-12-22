import { describe, expect, test } from 'bun:test'
import { describeRule, newCommitment, singleTime } from '../app/utils/commitment'

const t = (key: string) => key
const daily = { kind: 'recurring', frequency: 'daily', time: '06:00:00', timezone: 'America/New_York' }

describe('one-day campaigns', () => {
  test('a daily time is described by its date', () => {
    expect(describeRule({ ...daily, onlyDay: '2027-01-01' }, 'en', t)).toMatch(/^Friday, January 1 at 6:00\sAM$/)
    expect(describeRule({ ...daily, onlyDay: null }, 'en', t)).toBe('commitment.daily_at')
  })

  test('one picked slot is a single time, several are not', () => {
    const picks = { kind: 'dates', frequency: null, time: '23:00', timezone: 'America/New_York' }
    expect(singleTime({ ...picks, dates: ['2027-01-02T04:00:00.000Z'] })?.toISOString()).toBe('2027-01-02T04:00:00.000Z')
    expect(singleTime({ ...picks, dates: ['2027-01-02T04:00:00.000Z', '2027-01-02T04:15:00.000Z'] })).toBeNull()
  })

  test('a new time repeats daily whatever the content pace', () => {
    expect(newCommitment('required', 15, 'weekly', '2027-01-01').frequency).toBe('daily')
    expect(newCommitment('required', 15, 'weekly').frequency).toBe('weekly')
  })
})
