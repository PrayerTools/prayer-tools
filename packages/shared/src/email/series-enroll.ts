// Starting a person on an email series. Intercessors start inside the site's
// org when the site's welcome email goes out; champions start inside the
// staff org when they create a campaign (the worker's email_series_champion job).
import { sql } from 'kysely'
import type { Tx } from '../db/scope'
import { normalizeEmail, primaryEmailOf, PURPOSE_CHAMPION_SERIES, PURPOSE_INTERCESSOR_SERIES, setConsent, type ConsentCapture } from '../crm'
import { todayIn, toIsoDate } from '../dates'
import { ramadanOf } from '../go-crm'
import { nextSeriesEmail, seriesFor, seriesPeriod, seriesSendAt, type SeriesAudience, type SeriesDates, type SeriesDef } from './series'

export interface SeriesCampaign {
  id: string
  template_key: string | null
  start_date: string | Date | null
  end_date: string | Date | null
  timezone: string
}

export function seriesOfCampaign(audience: SeriesAudience, c: SeriesCampaign): { def: SeriesDef, period: string } {
  const start = toIsoDate(c.start_date)
  const ramadan = ramadanOf({ template_key: c.template_key, start_date: start, end_date: toIsoDate(c.end_date) })
  const def = seriesFor(audience, !!ramadan)
  return { def, period: seriesPeriod(def, ramadan?.year ?? (start ? Number(start.slice(0, 4)) : null)) }
}

export function seriesDates(joinedOn: string, c: Pick<SeriesCampaign, 'start_date' | 'end_date'>): SeriesDates {
  return { joinedOn, startDate: toIsoDate(c.start_date), endDate: toIsoDate(c.end_date) }
}

// Where an enrollment stands: the next email's position and when it is due,
// or none left.
export function seriesSchedule(def: SeriesDef, dates: SeriesDates, from: number, lastSentOn: string | null, timezone: string): { position: number, nextAt: Date | null } {
  const next = nextSeriesEmail(def, dates, from, lastSentOn)
  return next ? { position: next.index, nextAt: seriesSendAt(next.on, timezone) } : { position: def.emails.length, nextAt: null }
}

interface Start {
  audience: SeriesAudience
  userId: string
  subscriptionId?: string | null
  contactId?: string | null
  campaignOrgId: string
  campaign: SeriesCampaign
  timezone: string
  now: Date
}

// Inserts the enrollment unless the person already has this series (and
// Ramadan year) in this org. A Ramadan series stops the person's general
// series of the same audience still running here; the worker does the same
// across orgs.
async function start(tx: Tx, s: Start): Promise<boolean> {
  const { def, period } = seriesOfCampaign(s.audience, s.campaign)
  const joinedOn = todayIn(s.timezone, s.now)
  const { position, nextAt } = seriesSchedule(def, seriesDates(joinedOn, s.campaign), 0, null, s.timezone)
  const row = await tx.insertInto('pt_series_enrollment').values({
    series: def.key,
    user_id: s.userId,
    subscription_id: s.subscriptionId ?? null,
    contact_id: s.contactId ?? null,
    campaign_org_id: s.campaignOrgId,
    campaign_id: s.campaign.id,
    period,
    joined_on: joinedOn,
    timezone: s.timezone,
    position,
    next_at: nextAt,
    finished_at: nextAt ? null : s.now
  }).onConflict(oc => oc.doNothing()).returning('id').executeTakeFirst()
  if (row && def.ramadan) await stopGeneralSeries(tx, s.audience, s.userId, s.now)
  return !!row
}

export async function stopGeneralSeries(tx: Tx, audience: SeriesAudience, userId: string, now: Date): Promise<number> {
  const res = await tx.updateTable('pt_series_enrollment')
    .set({ next_at: null, claimed_at: null, stopped_at: now, stop_reason: 'ramadan' })
    .where('org_id', '=', sql<string>`current_org_id()`)
    .where('series', '=', seriesFor(audience, false).key)
    .where('user_id', '=', userId)
    .where('next_at', 'is not', null)
    .executeTakeFirst()
  return Number(res.numUpdatedRows ?? 0)
}

// Runs inside the site's org.
export async function startIntercessorSeries(tx: Tx, orgId: string, sub: { id: string, user_id: string | null, timezone: string }, campaign: SeriesCampaign, now = new Date()): Promise<boolean> {
  if (!sub.user_id) return false
  return await start(tx, { audience: 'intercessor', userId: sub.user_id, subscriptionId: sub.id, campaignOrgId: orgId, campaign, timezone: sub.timezone, now })
}

// Runs inside the staff org; `contactId` is the champion's contact there.
export async function startChampionSeries(tx: Tx, c: { userId: string, contactId: string, campaignOrgId: string, campaign: SeriesCampaign }, now = new Date()): Promise<boolean> {
  return await start(tx, { audience: 'champion', userId: c.userId, contactId: c.contactId, campaignOrgId: c.campaignOrgId, campaign: c.campaign, timezone: c.campaign.timezone, now })
}

// ── Stopping ────────────────────────────────────────────────────────────────

// The stop link in an intercessor's series emails: records the opt-out on the
// subscription's address and stops its enrollments. Runs inside the site's org.
export async function stopIntercessorSeries(tx: Tx, subscriptionId: string, capture: Omit<ConsentCapture, 'wording'>, now = new Date()): Promise<boolean> {
  const sub = await tx.selectFrom('pt_subscription').select(['id', 'contact_id']).where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub) return false
  const email = sub.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
  if (email) await setConsent(tx, email.channelId, PURPOSE_INTERCESSOR_SERIES, false, { ...capture, wording: { key: 'series.stop' } })
  await tx.updateTable('pt_series_enrollment')
    .set({ next_at: null, claimed_at: null, stopped_at: now, stop_reason: 'stopped_by_person' })
    .where('subscription_id', '=', sub.id)
    .where('next_at', 'is not', null)
    .execute()
  return true
}

// Staff-org email channels holding the account's address or linked to it.
async function championSeriesChannels(tx: Tx, userId: string, email: string | null): Promise<{ id: string, status: string | null }[]> {
  const normalized = email ? normalizeEmail(email).normalized : null
  const rows = await sql<{ id: string, status: string | null }>`
    SELECT DISTINCT ch.id, k.status FROM crm_channels ch
    LEFT JOIN crm_channel_consents k ON k.channel_id = ch.id AND k.purpose = ${PURPOSE_CHAMPION_SERIES}
    WHERE ch.channel_type = 'email' AND (
      ch.normalized_value = ${normalized}
      OR ch.id IN (SELECT cc.channel_id FROM crm_contact_channels cc JOIN records_entries r ON r.id = cc.record_id WHERE r.user_id = ${userId})
    )
  `.execute(tx)
  return rows.rows
}

// Whether the account gets the champion series; null when it never started
// one and never chose. Runs inside the staff org.
export async function championSeriesState(tx: Tx, userId: string, email: string | null): Promise<boolean | null> {
  const channels = await championSeriesChannels(tx, userId, email)
  if (channels.some(c => c.status === 'opt_out')) return false
  if (channels.some(c => c.status === 'opt_in')) return true
  const enrolled = await tx.selectFrom('pt_series_enrollment').select('id').where('user_id', '=', userId).executeTakeFirst()
  return enrolled ? true : null
}

// Turns the champion series on or off for an account; off also stops the
// series running now, and on picks up where the person stopped it (a past
// year's Ramadan series stays stopped). Runs inside the staff org.
export async function setChampionSeries(tx: Tx, userId: string, email: string | null, grant: boolean, capture: Omit<ConsentCapture, 'wording'>, now = new Date()): Promise<boolean> {
  const channels = await championSeriesChannels(tx, userId, email)
  for (const c of channels) await setConsent(tx, c.id, PURPOSE_CHAMPION_SERIES, grant, { ...capture, wording: { key: 'series.champion' } })
  if (!grant) {
    await tx.updateTable('pt_series_enrollment')
      .set({ next_at: null, claimed_at: null, stopped_at: now, stop_reason: 'stopped_by_person' })
      .where('user_id', '=', userId)
      .where('next_at', 'is not', null)
      .execute()
  } else {
    // Due now: the sweep works out which email is next and when.
    await tx.updateTable('pt_series_enrollment')
      .set({ next_at: now, claimed_at: null, stopped_at: null, stop_reason: null })
      .where('user_id', '=', userId)
      .where('stop_reason', '=', 'stopped_by_person')
      .where(eb => eb.or([eb('period', '=', ''), eb('period', '>=', String(now.getUTCFullYear()))]))
      .execute()
  }
  return channels.length > 0
}
