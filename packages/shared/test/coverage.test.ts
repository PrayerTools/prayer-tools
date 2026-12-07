import { describe, expect, it } from 'vitest'
import { buildGrid, campaignWindow, coverageByDay, coverageByTimeOfDay, coverageCalendar, coveragePercent, coverageWindow, openingCoverageDay, slotsByClockHour, slotsInRange } from '../src/coverage'
import type { CommitmentRule } from '../src/schedule'

const NY = 'America/New_York'

function daily(time: string, minutes: number, tz = NY): CommitmentRule {
  return { kind: 'recurring', frequency: 'daily', days_of_week: [], time, timezone: tz, duration_min: minutes, dates: [], starts_on: '2026-01-01', ends_on: null }
}

describe('coverage grid', () => {
  it('counts distinct people when their commitments overlap', () => {
    const grid = buildGrid('2026-03-07', '2026-03-07', NY, [
      { ...daily('07:00', 30), subscription_id: 'first' },
      { ...daily('07:15', 15), subscription_id: 'second' },
      { ...daily('07:15', 15), subscription_id: 'first' }
    ])
    expect(grid.slots.slice(28, 30)).toEqual([1, 2])
  })

  it('a normal day has 96 slots, the spring DST day 92, the autumn DST day 100', () => {
    expect(buildGrid('2026-03-07', '2026-03-07', NY, []).slots).toHaveLength(96)
    expect(buildGrid('2026-03-08', '2026-03-08', NY, []).slots).toHaveLength(92)
    expect(buildGrid('2026-11-01', '2026-11-01', NY, []).slots).toHaveLength(100)
    expect(buildGrid('2026-03-29', '2026-03-29', 'Europe/London', []).slots).toHaveLength(92)
    expect(buildGrid('2026-10-25', '2026-10-25', 'Europe/London', []).slots).toHaveLength(100)
  })

  it('splits a multi-day grid into calendar days in the campaign timezone', () => {
    const grid = buildGrid('2026-03-07', '2026-03-09', NY, [daily('07:00', 30)])
    const days = coverageByDay(grid, '2026-03-07', '2026-03-09', NY)
    expect(days.map(d => d.slots.length)).toEqual([96, 92, 96])
    // 07:00–07:30 is two slots each day, at local slot 28 whatever the offset.
    for (const d of days) {
      expect(d.slots.filter(n => n > 0)).toHaveLength(2)
    }
    expect(days[0]!.slots[28]).toBe(1)
    expect(days[1]!.slots[24]).toBe(1)
    expect(days[2]!.slots[28]).toBe(1)
  })

  it('a commitment in another timezone keeps its own clock across the campaign DST change', () => {
    // 12:00 in London is 07:00 in New York until the US change on 8 March, then 08:00:
    // 7 real hours after midnight on the 23-hour day, 8 hours the day after.
    const grid = buildGrid('2026-03-06', '2026-03-09', NY, [daily('12:00', 15, 'Europe/London')])
    const days = coverageByDay(grid, '2026-03-06', '2026-03-09', NY)
    const covered = days.map(d => d.slots.findIndex(n => n > 0))
    expect(covered).toEqual([28, 28, 28, 32])
  })

  it('counts overlapping intercessors per slot and computes the covered share', () => {
    const grid = buildGrid('2026-03-10', '2026-03-10', NY, [daily('00:00', 60), daily('00:30', 60)])
    expect(grid.slots.slice(0, 7)).toEqual([1, 1, 2, 2, 1, 1, 0])
    expect(coveragePercent(grid.slots)).toBe(Math.round(6 / 96 * 1000) / 10)
    expect(coveragePercent([])).toBe(0)
  })

  it('paused rules add nothing; the window is real instants', () => {
    expect(buildGrid('2026-03-10', '2026-03-10', NY, [{ ...daily('00:00', 60), paused: true }]).slots.every(n => n === 0)).toBe(true)
    const w = campaignWindow('2026-03-08', '2026-03-08', NY)
    expect((w.end.getTime() - w.start.getTime()) / 3600_000).toBe(23)
  })

  it('a pick crossing midnight before the start still marks the first slot', () => {
    const pick: CommitmentRule = { ...daily('00:00', 30), kind: 'dates', frequency: null, dates: ['2026-03-10T03:50:00Z'] }
    const grid = buildGrid('2026-03-10', '2026-03-10', NY, [pick])
    // 23:50 EDT on 9 March for 30 minutes covers 00:00–00:20 on 10 March.
    expect(grid.slots.slice(0, 3)).toEqual([1, 1, 0])
  })
})

describe('slot lengths', () => {
  it('a day has 288 five-minute slots and 24 hour-long slots', () => {
    expect(buildGrid('2026-03-10', '2026-03-10', NY, [], 15, 5).slots).toHaveLength(288)
    expect(buildGrid('2026-03-10', '2026-03-10', NY, [], 15, 60).slots).toHaveLength(24)
    const grid = buildGrid('2026-03-10', '2026-03-11', NY, [daily('07:00', 10)], 15, 5)
    expect(grid.slotMinutes).toBe(5)
    expect(coverageByDay(grid, '2026-03-10', '2026-03-11', NY).map(d => d.slots.filter(n => n > 0).length)).toEqual([2, 2])
  })
})

describe('coverage window', () => {
  const noon = new Date('2026-12-05T17:00:00Z')

  it('is the whole campaign up to 366 days, whatever today is', () => {
    for (const now of [new Date('2020-01-01T00:00:00Z'), noon, new Date('2040-01-01T00:00:00Z')]) {
      expect(coverageWindow('2026-03-07', '2026-03-09', NY, now)).toEqual({ startDate: '2026-03-07', endDate: '2026-03-09' })
      expect(coverageWindow('2026-01-01', '2027-01-01', NY, now)).toEqual({ startDate: '2026-01-01', endDate: '2027-01-01' })
      expect(coverageWindow('2028-01-01', '2028-12-31', NY, now)).toEqual({ startDate: '2028-01-01', endDate: '2028-12-31' })
    }
  })

  it('is 366 days from today for a longer campaign', () => {
    expect(coverageWindow('2025-01-01', '2030-12-31', NY, noon)).toEqual({ startDate: '2026-12-05', endDate: '2027-12-05' })
    expect(coverageWindow('2025-01-01', '9999-12-31', NY, noon)).toEqual({ startDate: '2026-12-05', endDate: '2027-12-05' })
  })

  it('reads today in the campaign timezone', () => {
    const lateEvening = new Date('2026-12-05T03:00:00Z')
    expect(coverageWindow('2025-01-01', '2030-12-31', NY, lateEvening).startDate).toBe('2026-12-04')
    expect(coverageWindow('2025-01-01', '2030-12-31', 'Asia/Tokyo', lateEvening).startDate).toBe('2026-12-05')
  })

  it('stays inside the campaign before it starts, in its last year and once it is over', () => {
    expect(coverageWindow('2027-06-01', '2030-12-31', NY, noon)).toEqual({ startDate: '2027-06-01', endDate: '2028-05-31' })
    expect(coverageWindow('2024-01-01', '2027-03-31', NY, noon)).toEqual({ startDate: '2026-03-31', endDate: '2027-03-31' })
    expect(coverageWindow('2026-01-01', '2027-01-02', NY, noon)).toEqual({ startDate: '2026-01-02', endDate: '2027-01-02' })
    expect(coverageWindow('2020-01-01', '2023-12-31', NY, noon)).toEqual({ startDate: '2022-12-31', endDate: '2023-12-31' })
  })

  it('a multi-year campaign has one year of slots, with each day at its own instants', () => {
    const window = coverageWindow('2025-01-01', '2030-12-31', NY, noon)
    const grid = buildGrid(window.startDate, window.endDate, NY, [daily('07:00', 30)])
    const calendar = coverageCalendar(grid, window.startDate, window.endDate, NY)
    expect(calendar.days).toHaveLength(366)
    expect(calendar.days[0]!.date).toBe('2026-12-05')
    expect(calendar.days.at(-1)).toMatchObject({ date: '2027-12-05', to: grid.slots.length })
    expect(grid.slots).toHaveLength(366 * 96)
    expect(grid.slots.filter(n => n > 0)).toHaveLength(366 * 2)
    // 07:00 EST on the first day is 12:00 UTC.
    expect(slotsInRange(calendar, 28, 29)[0]).toMatchObject({ at: new Date('2026-12-05T12:00:00Z'), count: 1 })
  })
})

describe('grid size limit', () => {
  it('builds a whole 366-day campaign, the extra hour of a second autumn clock change included', () => {
    const grid = buildGrid('2027-10-31', '2028-10-30', 'Europe/London', [])
    expect(grid.slots).toHaveLength(366 * 96 + 4)
    const days = coverageByDay(grid, '2027-10-31', '2028-10-30', 'Europe/London')
    expect(days).toHaveLength(366)
    expect(days.at(-1)!.slots).toHaveLength(96)
  })

  it('never allocates more than a year of slots, whatever the end date', () => {
    for (const end of ['2031-12-31', '9999-12-30', '9999-12-31']) {
      const grid = buildGrid('2026-01-01', end, NY, [daily('07:00', 30)])
      expect(grid.slots).toHaveLength(367 * 96)
      expect(grid.end.getTime() - grid.start.getTime()).toBe(367 * 86_400_000)
      expect(grid.slots.filter(n => n > 0)).toHaveLength(367 * 2)
    }
    expect(buildGrid('2026-01-01', '9999-12-31', NY, [], 15, 5).slots).toHaveLength(367 * 288)
    expect(buildGrid('2026-01-01', '9999-12-31', NY, [], 15, 60).slots).toHaveLength(367 * 24)
  })

  it('lists only the days the grid holds', () => {
    const grid = buildGrid('2026-01-01', '9999-12-31', NY, [])
    const days = coverageByDay(grid, '2026-01-01', '9999-12-31', NY)
    expect(days).toHaveLength(367)
    expect(days.at(-1)!.date).toBe('2027-01-02')
    expect(coverageCalendar(grid, '2026-01-01', '9999-12-31', NY).days.at(-1)!.to).toBe(grid.slots.length)
  })
})

describe('coverage by time of day', () => {
  const grid = buildGrid('2026-03-07', '2026-03-10', NY, [daily('07:00', 30)])
  const counts = { start: grid.start.toISOString(), slotMinutes: 15, slots: grid.slots }
  const from = new Date('2026-03-07T05:00:00Z')

  it('counts every coming day at each local time, across DST', () => {
    const rows = coverageByTimeOfDay(counts, NY, from)
    expect(rows.find(r => r.minute === 7 * 60)).toEqual({ minute: 420, total: 4, covered: 4, minPeople: 1, maxPeople: 1 })
    expect(rows.find(r => r.minute === 7 * 60 + 30)).toEqual({ minute: 450, total: 4, covered: 0, minPeople: 0, maxPeople: 0 })
    // 02:00 does not exist on the spring DST day.
    expect(rows.find(r => r.minute === 2 * 60)!.total).toBe(3)
  })

  it('reads the same slots in another timezone', () => {
    const rows = coverageByTimeOfDay(counts, 'Europe/London', from)
    expect(rows.filter(r => r.covered > 0).map(r => r.minute)).toEqual([11 * 60, 11 * 60 + 15, 12 * 60, 12 * 60 + 15])
  })

  it('reports the count range across matching days, including uncovered days', () => {
    const response = { start: '2026-03-07T12:00:00Z', slotMinutes: 1440, slots: [0, 3, 1] }
    const rows = coverageByTimeOfDay(response, 'UTC', from)
    expect(rows).toEqual([{ minute: 720, total: 3, covered: 2, minPeople: 0, maxPeople: 3 }])
  })

  it('skips slots before now', () => {
    expect(coverageByTimeOfDay(counts, NY, new Date('2026-03-09T04:00:00Z')).find(r => r.minute === 420)!.total).toBe(2)
  })

})

describe('a day\'s slots', () => {
  const clock = (tz: string) => {
    const fmt = new Intl.DateTimeFormat('en-GB', { hour: '2-digit', minute: '2-digit', hourCycle: 'h23', timeZone: tz })
    return (at: Date) => fmt.format(at)
  }
  // 7–9 March 2026 in New York: a 96-slot day, the 92-slot spring day, a 96-slot day.
  const spring = coverageCalendar(buildGrid('2026-03-07', '2026-03-09', NY, [daily('07:00', 30)]), '2026-03-07', '2026-03-09', NY)
  // 31 October–1 November 2026: a 96-slot day, then the 100-slot autumn day.
  const autumn = coverageCalendar(buildGrid('2026-10-31', '2026-11-01', NY, [daily('01:00', 60)]), '2026-10-31', '2026-11-01', NY)

  it('gives each day its range of the grid, DST days included', () => {
    expect(spring.days.map(d => [d.from, d.to])).toEqual([[0, 96], [96, 188], [188, 284]])
    expect(autumn.days.map(d => [d.from, d.to])).toEqual([[0, 96], [96, 196]])
    expect(spring.slots).toHaveLength(284)
    expect(spring).toMatchObject({ start: '2026-03-07T05:00:00.000Z', slotMinutes: 15, timezone: NY })
    expect(spring.days[1]).toMatchObject({ date: '2026-03-08', percent: Math.round(2 / 92 * 1000) / 10 })
  })

  it('places every slot at its real instant with its count', () => {
    const day = spring.days[1]!
    const slots = slotsInRange(spring, day.from, day.to, new Date('2026-03-08T12:00:00Z'))
    expect(slots).toHaveLength(92)
    expect(slots[0]).toEqual({ index: 96, at: new Date('2026-03-08T05:00:00Z'), count: 0, past: true })
    // 07:00 EDT is 11:00 UTC, 24 slots into the 23-hour day.
    expect(slots[24]).toMatchObject({ at: new Date('2026-03-08T11:00:00Z'), count: 1, past: true })
    expect(slots[28]).toMatchObject({ at: new Date('2026-03-08T12:00:00Z'), count: 0, past: false })
    expect(slots.filter(s => s.count > 0)).toHaveLength(2)
    expect(slotsInRange(spring, 280, 400)).toHaveLength(4)
  })

  it('the spring DST day has 23 clock hours and no 02:00', () => {
    const day = spring.days[1]!
    const hours = slotsByClockHour(slotsInRange(spring, day.from, day.to), NY)
    expect(hours).toHaveLength(23)
    expect(hours.every(h => h.length === 4)).toBe(true)
    const at = clock(NY)
    expect(hours.slice(0, 4).map(h => at(h[0]!.at))).toEqual(['00:00', '01:00', '03:00', '04:00'])
    expect(hours[1]!.map(s => at(s.at))).toEqual(['01:00', '01:15', '01:30', '01:45'])
  })

  it('the autumn DST day has 25 clock hours, 01:00 twice', () => {
    const day = autumn.days[1]!
    const slots = slotsInRange(autumn, day.from, day.to)
    expect(slots).toHaveLength(100)
    const hours = slotsByClockHour(slots, NY)
    expect(hours).toHaveLength(25)
    expect(hours.every(h => h.length === 4)).toBe(true)
    const at = clock(NY)
    expect(hours.slice(0, 4).map(h => at(h[0]!.at))).toEqual(['00:00', '01:00', '01:00', '02:00'])
    expect(hours[2]![0]!.at.getTime() - hours[1]![0]!.at.getTime()).toBe(3_600_000)
    // A daily 01:00 commitment covers the first 01:00 hour only.
    expect(hours.slice(0, 4).map(h => h.map(s => s.count))).toEqual([[0, 0, 0, 0], [1, 1, 1, 1], [0, 0, 0, 0], [0, 0, 0, 0]])
  })

  it('groups by the clock of the timezone shown, whatever the slot length', () => {
    const half = coverageCalendar(buildGrid('2026-03-10', '2026-03-10', NY, [], 15, 30), '2026-03-10', '2026-03-10', NY)
    const slots = slotsInRange(half, 0, half.slots.length)
    expect(slotsByClockHour(slots, NY).map(h => h.length)).toEqual(Array.from({ length: 24 }, () => 2))
    // Midnight in New York is 09:30 in Kolkata, so the first and last hours there hold one slot.
    const kolkata = slotsByClockHour(slots, 'Asia/Kolkata')
    expect(kolkata).toHaveLength(25)
    expect(kolkata.map(h => h.length)).toEqual([1, ...Array.from({ length: 23 }, () => 2), 1])
    expect(clock('Asia/Kolkata')(kolkata[1]![0]!.at)).toBe('10:00')
    expect(slotsByClockHour([], NY)).toEqual([])
  })

  it('opens on today, else the first day with an open slot, else the first day', () => {
    const days = [{ date: '2026-03-07', percent: 100 }, { date: '2026-03-08', percent: 97.8 }, { date: '2026-03-09', percent: 100 }]
    expect(openingCoverageDay(days, '2026-03-09')).toBe('2026-03-09')
    expect(openingCoverageDay(days, '2026-03-01')).toBe('2026-03-08')
    expect(openingCoverageDay(days.map(d => ({ ...d, percent: 100 })), '2026-04-01')).toBe('2026-03-07')
    expect(openingCoverageDay([], '2026-03-07')).toBeNull()
  })
})
