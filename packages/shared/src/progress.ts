// Progress through a personal-start campaign. A person has one commitment per
// such campaign, which records how many entries they have opened in order.
// They move forward by opening the entry they are on, at most once per day
// (once per week for weekly campaigns, once per calendar month for monthly
// ones) in their own timezone.
import type { Tx } from './db/scope'
import type { Cadence } from './db/schema'
import { daysBetween, monthsBetween, todayIn, toIsoDate } from './dates'
import { campaignEntries } from './content'
import type { CampaignRow, CommitmentRow } from './subscriptions'
import { normalizeCampaign } from './campaigns'

// After this many reminders in a row go unopened, reminders drop to weekly.
// Monthly campaigns never drop: they suit content people open rarely.
export const MISSES_BEFORE_WEEKLY = 3

export function periodDays(cadence: Cadence): number {
  return cadence === 'weekly' ? 7 : 1
}

function movedThisPeriod(advanced: string, today: string, cadence: Cadence): boolean {
  if (cadence === 'monthly') return advanced.slice(0, 7) === today.slice(0, 7)
  return daysBetween(advanced, today) < periodDays(cadence)
}

// The first day `entry` can count on: one period per entry after the person
// started, as if they had prayed every day (week, month) since then.
function periodsSince(start: string, day: string, cadence: Cadence): number {
  if (cadence === 'monthly') return monthsBetween(start, day)
  return Math.floor(daysBetween(start, day) / periodDays(cadence))
}

export interface Position {
  // The entry the person is on; `entries + 1` once they have finished.
  current: number
  // They moved forward this day (week), so the next entry opens later.
  movedToday: boolean
  entries: number | null
  finished: boolean
}

export function positionOf(c: Pick<CommitmentRow, 'entries_done' | 'advanced_on' | 'timezone'>, cadence: Cadence, entries: number | null, now: Date = new Date()): Position {
  const done = Number(c.entries_done)
  const advanced = toIsoDate(c.advanced_on as unknown as string | null)
  return {
    current: done + 1,
    movedToday: !!advanced && movedThisPeriod(advanced, todayIn(c.timezone, now), cadence),
    entries,
    finished: !!entries && done >= entries
  }
}

export async function personalCommitment(tx: Tx, subscriptionId: string, campaignId: string): Promise<CommitmentRow | undefined> {
  return await tx.selectFrom('pt_commitment').selectAll()
    .where('subscription_id', '=', subscriptionId).where('campaign_id', '=', campaignId).where('left_at', 'is', null)
    .orderBy('created_at').executeTakeFirst()
}

// Records that the person opened `entry` and moves them forward when it is the
// one they are on and they have not moved forward yet this day (week). Pass
// null to only read their position. Null when the campaign is not
// personal-start or the person has no commitment in it.
//
// `at` is when they prayed it, when that was earlier than now: a prayer made
// offline and sent later counts for the day it was prayed, so the next
// entry still opens the day after it. One prayed before they last moved
// forward is too late to move them again. A day before they started, or one
// earlier than the entry could have opened had they prayed every day since,
// doesn't count either, so backdated prayers can only catch them up to the
// calendar, never take them past it.
export async function openEntry(tx: Tx, subscriptionId: string, campaign: CampaignRow, entry: number | null, now: Date = new Date(), at: Date = now): Promise<Position | null> {
  if (campaign.start_mode !== 'join') return null
  const c = await personalCommitment(tx, subscriptionId, campaign.id)
  if (!c) return null
  const entries = await campaignEntries(tx, normalizeCampaign(campaign))
  const pos = positionOf(c, campaign.cadence, entries, now)
  if (entry !== pos.current || pos.finished) return pos
  const actualToday = todayIn(c.timezone, now)
  const prayedOn = todayIn(c.timezone, at)
  // A clock a little ahead can put `at` on tomorrow; it counts for today.
  const today = prayedOn > actualToday ? actualToday : prayedOn
  const startsOn = toIsoDate(c.starts_on as unknown as string)!
  if (today < startsOn || entry > periodsSince(startsOn, today, campaign.cadence) + 1) return pos
  const advanced = toIsoDate(c.advanced_on as unknown as string | null)
  if (advanced && (today < advanced || movedThisPeriod(advanced, today, campaign.cadence))) return pos
  const moved = await tx.updateTable('pt_commitment')
    .set({ entries_done: entry, advanced_on: today, updated_at: now })
    .where('id', '=', c.id).where('entries_done', '=', entry - 1)
    .returning('id').executeTakeFirst()
  return moved ? positionOf({ ...c, entries_done: entry, advanced_on: today }, campaign.cadence, entries, now) : pos
}
