// A site's campaign for the coming Ramadan, as prayer.tools' own Ramadan page
// lists it. The worker writes it to the site's directory entry once a day.
import type { Tx } from './db/scope'
import type { CampaignRow } from './subscriptions'
import { campaignUrl } from './campaigns'
import { addDays } from './dates'
import { occurrenceCount } from './schedule'
import { activeRules, goalProgress } from './stats'
import { campaignStatus, isPublishedCampaign, pickCurrentCampaign, RAMADAN_START_DATES } from './setup'

export const RAMADAN_DAYS = 30
// How long after a Ramadan starts its campaigns stay listed.
const LISTED_DAYS = 210

export interface RamadanListing {
  year: number
  name: string
  url: string
  country: string | null
  people: number
  percent: number | null
  minutes: number
}

// The first day of the Ramadan being listed on `today`: the next one, or the
// last one until its results have been up for a while.
export function listedRamadanStart(today: string): string | null {
  return RAMADAN_START_DATES.find(d => today < addDays(d, LISTED_DAYS)) ?? null
}

// Start dates that put a Ramadan campaign in this Ramadan and not another year's.
export function ramadanWindow(start: string): { from: string, to: string } {
  return { from: addDays(start, 1 - RAMADAN_DAYS), to: addDays(start, RAMADAN_DAYS - 1) }
}

// The site's published campaign made from the Ramadan template for this Ramadan.
export async function ramadanListing(tx: Tx, campaigns: CampaignRow[], siteUrl: string, defaultMinutes: number, now: Date = new Date()): Promise<RamadanListing | null> {
  const start = listedRamadanStart(now.toISOString().slice(0, 10))
  if (!start) return null
  const { from, to } = ramadanWindow(start)
  const c = campaigns.find(x => x.template_key === 'ramadan' && isPublishedCampaign(x) && x.start_mode === 'date' && x.start_date && x.start_date >= from && x.start_date <= to)
  if (!c?.start_date) return null
  const last = c.end_mode === 'date' && c.end_date && c.end_date < addDays(start, RAMADAN_DAYS) ? c.end_date : addDays(start, RAMADAN_DAYS - 1)
  let minutes = 0
  for (const r of await activeRules(tx, c.id, { ended: campaignStatus(c, now) === 'ended' })) {
    if (!r.paused) minutes += occurrenceCount(r, c.start_date, last) * (r.duration_min ?? defaultMinutes)
  }
  const progress = await goalProgress(tx, c, defaultMinutes, now)
  return {
    year: Number(start.slice(0, 4)),
    name: c.name,
    url: campaignUrl(siteUrl, c, pickCurrentCampaign(campaigns, now)?.campaign.id),
    country: c.place_country,
    people: progress.people,
    percent: progress.percent,
    minutes: Math.round(minutes)
  }
}
