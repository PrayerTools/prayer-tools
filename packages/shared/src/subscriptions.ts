// Subscriptions (a person on a site) and commitments (their prayer times in a
// campaign). Used by the public server, the app API, the admin app and the
// worker; every function runs inside the site's org.
import { sql, type Selectable } from 'kysely'
import type { Tx } from './db/scope'
import type { PtCampaignTable, PtCommitmentTable, PtSubscriptionTable, UnsubscribedBy } from './db/schema'
import { addDays, todayIn, toIsoDate, zonedInstant } from './dates'
import { nextReminderUtc, reminderLeadMs, usesWeekdays, validateRule, type CommitmentRule } from './schedule'
import { campaignEntries } from './content'
import { hashToken, randomToken, shortCode } from './tokens'
import { consentHistory, consentState, contactsByEmail, deleteChannelIfUnused, markChannelVerified, normalizeEmail, primaryEmailOf, setConsent, upsertContact, type ConsentCapture } from './crm'
import { accountById, ensureAccount, linkSubscriptionToAccount, markAccountVerified } from './accounts'
import { bumpStat } from './stats'
import { durationOptions, durationRule, frequencyOptions } from './setup'
import { normalizeCampaign } from './campaigns'

export type CampaignRow = Selectable<PtCampaignTable>
export type SubscriptionRow = Selectable<PtSubscriptionTable>
export type CommitmentRow = Selectable<PtCommitmentTable>

export const VERIFY_TOKEN_DAYS = 7
export const RESTART_LINK_DAYS = 7

export function ruleOf(c: Pick<CommitmentRow, 'kind' | 'frequency' | 'days_of_week' | 'day_of_month' | 'time' | 'timezone' | 'duration_min' | 'dates' | 'starts_on' | 'ends_on' | 'paused'>): CommitmentRule {
  return {
    kind: c.kind,
    frequency: c.frequency,
    days_of_week: (c.days_of_week ?? []).map(Number),
    day_of_month: c.day_of_month,
    time: c.time,
    timezone: c.timezone,
    duration_min: c.duration_min,
    dates: c.dates ?? [],
    starts_on: toIsoDate(c.starts_on as unknown as string)!,
    ends_on: toIsoDate(c.ends_on as unknown as string | null),
    paused: c.paused
  }
}

export interface RuleInput {
  kind?: 'recurring' | 'dates'
  frequency?: 'daily' | 'weekly' | 'monthly'
  days_of_week?: number[]
  day_of_month?: number | null
  time: string
  timezone?: string
  duration_min?: number | null
  dates?: string[]
}

// A commitment's date window: shared-calendar campaigns run from the later of
// the campaign start and the join date to the campaign end; personal-start
// commitments run from the person's own start, never before the campaign's
// start date when it has one, and store no end: a person finishes by reaching
// the last entry (see progress.ts).
export async function commitmentWindow(tx: Tx, campaign: CampaignRow, subscriptionId: string | null, tz: string): Promise<{ starts_on: string, ends_on: string | null }> {
  const c = normalizeCampaign(campaign)
  const today = todayIn(tz)
  if (c.start_mode === 'join') {
    let anchor = today
    if (subscriptionId) {
      const first = await tx
        .selectFrom('pt_commitment')
        .select(eb => eb.fn.min('starts_on').as('first'))
        .where('subscription_id', '=', subscriptionId)
        .where('campaign_id', '=', c.id)
        .where('left_at', 'is', null)
        .executeTakeFirst()
      const f = toIsoDate(first?.first as string | null | undefined)
      if (f) anchor = f
    }
    if (c.start_date && c.start_date > anchor) anchor = c.start_date
    return { starts_on: anchor, ends_on: null }
  }
  const start = c.start_date && c.start_date > today ? c.start_date : today
  return { starts_on: start, ends_on: c.end_mode === 'date' ? c.end_date : null }
}

export function validateRuleForCampaign(input: RuleInput, campaign: CampaignRow): string[] {
  const kind = input.kind ?? 'recurring'
  const errors = validateRule({ ...input, kind, frequency: input.frequency ?? null, days_of_week: input.days_of_week ?? [], dates: input.dates ?? [], duration_min: input.duration_min ?? null })
  if (kind === 'dates' && campaign.goal !== 'coverage') errors.push('kind')
  if (kind === 'recurring' && !frequencyOptions(campaign.cadence).includes(input.frequency ?? 'daily')) errors.push('frequency')
  const rule = durationRule(campaign.goal, campaign.track_time)
  if (rule === 'required' && !input.duration_min) errors.push('duration_min')
  else if (campaign.goal === 'coverage' && !durationOptions(campaign).includes(input.duration_min!)) errors.push('duration_min')
  return errors
}

// Reminder emails go out only for active, verified subscriptions with email
// on. The app reminds on the phone by itself.
function remindersOn(sub: Pick<SubscriptionRow, 'status' | 'email' | 'verified_at'>): boolean {
  return sub.status === 'active' && sub.email && !!sub.verified_at
}

// The most prayer times one person holds in one campaign. Coverage and people
// counts are computed from every commitment, so the number is bounded.
export const MAX_COMMITMENTS_PER_CAMPAIGN = 24

export class CommitmentLimitError extends Error {
  statusCode = 409
  statusMessage = 'commitment_limit'
  constructor() {
    super('commitment_limit')
  }
}

type RuleFields = Pick<CommitmentRow, 'kind' | 'frequency' | 'day_of_month' | 'timezone' | 'duration_min'> & { time: string, days_of_week: readonly (number | string)[] | null, dates: readonly (Date | string)[] | null }

// Two prayer times with the same key are the same prayer time.
export function ruleKey(c: RuleFields): string {
  return JSON.stringify([
    c.kind, c.frequency, (c.days_of_week ?? []).map(Number).sort(), c.day_of_month ?? null, String(c.time).slice(0, 5), c.timezone, c.duration_min ?? null,
    (c.dates ?? []).map(d => new Date(d).getTime()).sort()
  ])
}

// A person has one commitment per personal-start campaign, because it carries
// their progress: adding another updates its prayer time instead, and
// restarts the campaign when they had finished it. Elsewhere, adding a prayer
// time the person already has returns that one, and one past
// MAX_COMMITMENTS_PER_CAMPAIGN throws CommitmentLimitError. Calls for one
// subscription take turns (a row lock until the transaction ends), so an app
// retrying a save whose first attempt is still running gets the same prayer
// time back instead of a second one, and the limit holds.
export async function insertCommitment(tx: Tx, sub: SubscriptionRow, campaign: CampaignRow, input: RuleInput): Promise<CommitmentRow> {
  await tx.selectFrom('pt_subscription').select('id').where('id', '=', sub.id).forUpdate().execute()
  if (campaign.start_mode === 'join') {
    const existing = await tx.selectFrom('pt_commitment').select(['id', 'entries_done', 'timezone']).where('subscription_id', '=', sub.id).where('campaign_id', '=', campaign.id).where('left_at', 'is', null).executeTakeFirst()
    if (existing) {
      const entries = await campaignEntries(tx, normalizeCampaign(campaign))
      if (entries && existing.entries_done >= entries) {
        const today = todayIn(input.timezone || existing.timezone)
        const start = normalizeCampaign(campaign).start_date
        const restart = start && start > today ? start : today
        await tx.updateTable('pt_commitment').set({ entries_done: 0, advanced_on: null, finished_at: null, starts_on: restart }).where('id', '=', existing.id).execute()
      }
      return (await updateCommitment(tx, sub, existing.id, input))!
    }
  }
  const tz = input.timezone || sub.timezone
  const window = await commitmentWindow(tx, campaign, sub.id, tz)
  const kind = input.kind ?? 'recurring'
  const rule = durationRule(campaign.goal, campaign.track_time)
  const values = {
    subscription_id: sub.id,
    campaign_id: campaign.id,
    kind,
    frequency: kind === 'dates' ? null : (input.frequency ?? 'daily'),
    days_of_week: kind === 'dates' || !usesWeekdays({ frequency: input.frequency ?? null, day_of_month: input.day_of_month }) ? [] : [...new Set(input.days_of_week ?? [])].sort(),
    day_of_month: kind === 'recurring' && input.frequency === 'monthly' ? (input.day_of_month ?? null) : null,
    time: input.time,
    timezone: tz,
    duration_min: rule === 'hidden' ? null : (input.duration_min ?? null),
    dates: kind === 'dates' ? (input.dates ?? []).map(d => new Date(d)) : [],
    starts_on: window.starts_on,
    ends_on: window.ends_on
  }
  const held = await tx.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', sub.id).where('campaign_id', '=', campaign.id).where('left_at', 'is', null).execute()
  const same = held.find(c => ruleKey(c) === ruleKey(values))
  if (same) return same
  if (held.length >= MAX_COMMITMENTS_PER_CAMPAIGN) throw new CommitmentLimitError()
  const next = remindersOn(sub) && !campaign.ended_at
    ? nextReminderUtc({ ...values, paused: false } as CommitmentRule, undefined, reminderLeadMs(campaign.goal))
    : null
  return await tx
    .insertInto('pt_commitment')
    .values({ ...values, days_of_week: sql`${`{${values.days_of_week.join(',')}}`}::smallint[]`, dates: sql`${values.dates}::timestamptz[]`, next_reminder_utc: next })
    .returningAll()
    .executeTakeFirstOrThrow()
}

export async function updateCommitment(tx: Tx, sub: SubscriptionRow, commitmentId: string, patch: Partial<RuleInput> & { paused?: boolean }): Promise<CommitmentRow | null> {
  const existing = await tx.selectFrom('pt_commitment').selectAll().where('id', '=', commitmentId).where('subscription_id', '=', sub.id).where('left_at', 'is', null).executeTakeFirst()
  if (!existing) return null
  const merged = {
    ...ruleOf(existing),
    ...(patch.frequency ? { frequency: patch.frequency } : {}),
    ...(patch.days_of_week ? { days_of_week: [...new Set(patch.days_of_week)].sort() } : {}),
    ...(patch.day_of_month !== undefined ? { day_of_month: patch.day_of_month } : {}),
    ...(patch.time ? { time: patch.time } : {}),
    ...(patch.timezone ? { timezone: patch.timezone } : {}),
    ...(patch.duration_min !== undefined ? { duration_min: patch.duration_min } : {}),
    ...(patch.paused !== undefined ? { paused: patch.paused } : {})
  }
  if (merged.frequency !== 'monthly') merged.day_of_month = null
  if (!usesWeekdays(merged)) merged.days_of_week = []
  const campaign = await tx.selectFrom('pt_campaign').select(['ended_at', 'goal']).where('id', '=', existing.campaign_id).executeTakeFirstOrThrow()
  const next = remindersOn(sub) && !campaign.ended_at ? nextReminderUtc(merged, undefined, reminderLeadMs(campaign.goal)) : null
  return await tx
    .updateTable('pt_commitment')
    .set({
      frequency: merged.frequency,
      days_of_week: sql`${`{${merged.days_of_week.join(',')}}`}::smallint[]`,
      day_of_month: merged.day_of_month ?? null,
      time: merged.time,
      timezone: merged.timezone,
      duration_min: merged.duration_min,
      paused: merged.paused ?? false,
      next_reminder_utc: next,
      claimed_at: null,
      updated_at: new Date()
    })
    .where('id', '=', commitmentId)
    .returningAll()
    .executeTakeFirst() ?? null
}

// Recomputes next_reminder_utc for every commitment of a subscription, after
// verification, a status change or a timezone change. Commitments in campaigns
// the person left keep none, and those in ended campaigns get none.
export async function refreshReminders(tx: Tx, subscriptionId: string): Promise<void> {
  const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub) return
  const commitments = await tx
    .selectFrom('pt_commitment as c')
    .innerJoin('pt_campaign as k', 'k.id', 'c.campaign_id')
    .selectAll('c')
    .select(['k.ended_at as campaign_ended_at', 'k.goal as campaign_goal'])
    .where('c.subscription_id', '=', subscriptionId)
    .where('c.left_at', 'is', null)
    .execute()
  for (const c of commitments) {
    const next = remindersOn(sub) && !c.campaign_ended_at
      ? nextReminderUtc(ruleOf(c), undefined, reminderLeadMs(c.campaign_goal))
      : null
    await tx.updateTable('pt_commitment').set({ next_reminder_utc: next, claimed_at: null }).where('id', '=', c.id).execute()
  }
}

// Leaving a campaign ends the person's commitments in it and stops their
// reminders. The rows stay, so a fixed campaign keeps counting them; prayer
// times still ahead, today's included, are dropped. Returns how many commitments it ended.
export async function leaveCampaign(tx: Tx, subscriptionId: string, campaignId: string, now: Date = new Date()): Promise<number> {
  const rows = await tx
    .selectFrom('pt_commitment')
    .select(['id', 'kind', 'time', 'timezone', 'dates'])
    .where('subscription_id', '=', subscriptionId)
    .where('campaign_id', '=', campaignId)
    .where('left_at', 'is', null)
    .execute()
  await endCommitments(tx, rows, now)
  return rows.length
}

// Stops one prayer time the way leaving its campaign would. False when the
// subscription has no such prayer time still running.
export async function stopCommitment(tx: Tx, subscriptionId: string, commitmentId: string, now: Date = new Date()): Promise<boolean> {
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(commitmentId)) return false
  const rows = await tx
    .selectFrom('pt_commitment')
    .select(['id', 'kind', 'time', 'timezone', 'dates'])
    .where('id', '=', commitmentId)
    .where('subscription_id', '=', subscriptionId)
    .where('left_at', 'is', null)
    .execute()
  await endCommitments(tx, rows, now)
  return rows.length > 0
}

// The last day is today once today's prayer time has begun, otherwise yesterday,
// so a time still ahead today no longer fills its slot.
export async function endCommitments(tx: Tx, rows: Pick<CommitmentRow, 'id' | 'kind' | 'time' | 'timezone' | 'dates'>[], now: Date): Promise<void> {
  for (const c of rows) {
    const today = todayIn(c.timezone, now)
    const ahead = c.kind === 'recurring' && zonedInstant(today, c.time, c.timezone) > now
    const past = c.kind === 'dates' ? (c.dates ?? []).map(d => new Date(d)).filter(d => d <= now) : []
    await tx
      .updateTable('pt_commitment')
      .set({
        // One that had already ended keeps its own, earlier last day.
        ends_on: sql`LEAST(ends_on, ${ahead ? addDays(today, -1) : today}::date)`,
        ...(c.kind === 'dates' ? { dates: sql`${past}::timestamptz[]` } : {}),
        left_at: now,
        next_reminder_utc: null,
        claimed_at: null,
        updated_at: now
      })
      .where('id', '=', c.id)
      .execute()
  }
}

// ── Signup ─────────────────────────────────────────────────────────────────

export interface SignupInput {
  campaign: CampaignRow
  email: string
  name?: string | null
  language: string
  timezone: string
  commitments: RuleInput[]
  // `platformNews` is granted by the caller once the address is verified.
  consents: { siteUpdates?: boolean, platformNews?: boolean, custom?: string[] }
  consentLabels?: Record<string, string>
  answers?: Record<string, unknown>
  referredBy?: string | null
  joinedFrom?: string | null
  // Google / Apple sign-in: the address is already verified.
  preVerified?: boolean
  capture: Omit<ConsentCapture, 'wording'>
}

export interface SignupResult {
  subscription: SubscriptionRow
  // Set once the address is verified: the account the subscription is linked to.
  userId: string | null
  contactId: string
  channelId: string
  verifyToken: string | null
  newSubscription: boolean
  // The address became verified with this signup (Google / Apple sign-in, or a contact already verified on the site).
  verifiedNow: boolean
  // A personal-start campaign holds one prayer time per person: when this
  // signup replaced a different one set in the app, the time it has now
  // (HH:MM), for the person to be told.
  timeKept: string | null
}

// The address a subscription answers for: its account's, else its contact's
// primary email, which a confirmed one needs flagged verified on the site.
export async function subscriptionEmail(tx: Tx, sub: Pick<SubscriptionRow, 'user_id' | 'contact_id' | 'verified_at'>): Promise<string | null> {
  if (sub.user_id) {
    const account = await accountById(tx, sub.user_id)
    return account?.email ? normalizeEmail(account.email).normalized : null
  }
  const primary = sub.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
  if (!primary || (sub.verified_at && !primary.verified)) return null
  return primary.email
}

// Where a signup with this address lands: the address's contact and that
// contact's subscription, if any. A contact whose subscription does not answer
// for the address is `passed` over, so a confirmed subscription never vouches
// for an address that is not its own.
export async function signupTarget(tx: Tx, email: string): Promise<{ contactId: string | null, subscription: SubscriptionRow | null, passed: string[] }> {
  const { normalized } = normalizeEmail(email)
  const passed: string[] = []
  for (const c of await contactsByEmail(tx, normalized)) {
    const sub = await tx.selectFrom('pt_subscription').selectAll().where('contact_id', '=', c.contactId).executeTakeFirst()
    if (sub && await subscriptionEmail(tx, sub) !== normalized) {
      passed.push(c.contactId)
      continue
    }
    return { contactId: c.contactId, subscription: sub ?? null, passed }
  }
  return { contactId: null, subscription: null, passed }
}

// The subscription a public signup form for `email` may not change without
// its owner's say, if any: one confirmed on the site, or one an account holds
// (an app user's, named on the site when they signed in). The form then asks
// the owner by email, and changes nothing until they confirm.
export async function signupOwnerToAsk(tx: Tx, email: string): Promise<SubscriptionRow | null> {
  const { subscription: sub } = await signupTarget(tx, email)
  return sub && (sub.verified_at || sub.user_id) ? sub : null
}

export async function createWebSignup(tx: Tx, input: SignupInput): Promise<SignupResult> {
  let userId: string | null = null
  const target = await signupTarget(tx, input.email)
  const contact = await upsertContact(tx, {
    email: input.email,
    name: input.name,
    data: { ...(input.answers ?? {}), pt_language: input.language },
    source: 'web signup',
    skip: target.passed
  })
  let sub = await tx.selectFrom('pt_subscription').selectAll().where('contact_id', '=', contact.contactId).executeTakeFirst()
  const newSubscription = !sub
  const wasVerified = !!sub?.verified_at
  let verifyToken: string | null = null
  const verified = input.preVerified || !!sub?.verified_at || contact.verified
  if (!sub) {
    let referredBy: string | null = null
    if (input.referredBy) {
      const ref = await tx.selectFrom('pt_subscription').select('referral_code').where('referral_code', '=', input.referredBy).executeTakeFirst()
      referredBy = ref?.referral_code ?? null
    }
    sub = await tx
      .insertInto('pt_subscription')
      .values({
        contact_id: contact.contactId,
        language: input.language,
        timezone: input.timezone,
        referral_code: shortCode(6),
        referred_by: referredBy,
        joined_from: input.joinedFrom?.slice(0, 100) ?? null,
        verified_at: verified ? new Date() : null,
        last_activity_at: new Date(),
        checkin_cycle_started_at: new Date()
      })
      .returningAll()
      .executeTakeFirstOrThrow()
  } else {
    sub = await tx
      .updateTable('pt_subscription')
      .set({
        language: input.language,
        timezone: input.timezone,
        ...(sub.status === 'unsubscribed' || sub.status === 'inactive' || sub.status === 'completed' ? { status: 'active', unsubscribed_at: null, unsubscribed_by: null, restart_token_hash: null, inactive_at: null, completed_at: null } : {}),
        ...(verified && !sub.verified_at ? { verified_at: new Date() } : {}),
        // Signing up on the web asks for email, also on a subscription made in the app.
        email: true,
        last_activity_at: new Date(),
        updated_at: new Date()
      })
      .where('id', '=', sub.id)
      .returningAll()
      .executeTakeFirstOrThrow()
  }
  if (!sub.verified_at) {
    verifyToken = randomToken(24)
    sub = await tx
      .updateTable('pt_subscription')
      .set({ verify_token_hash: hashToken(verifyToken), verify_expires_at: new Date(Date.now() + VERIFY_TOKEN_DAYS * 86_400_000), verify_email: normalizeEmail(input.email).normalized })
      .where('id', '=', sub.id)
      .returningAll()
      .executeTakeFirstOrThrow()
  } else {
    await markChannelVerified(tx, contact.channelId)
    const account = await ensureAccount(tx, input.email, input.language)
    await markAccountVerified(tx, account.id)
    await linkSubscriptionToAccount(tx, sub.id, { ...account, verified: true })
    sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', sub.id).executeTakeFirstOrThrow()
    userId = sub.user_id
  }
  const before = await appPersonalTime(tx, sub, input.campaign)
  // A signup past the limit keeps the prayer times the person has.
  for (const c of input.commitments) {
    await insertCommitment(tx, sub, input.campaign, c).catch((err) => {
      if (!(err instanceof CommitmentLimitError)) throw err
    })
  }

  const capture = (key: string, label?: string): ConsentCapture => ({ ...input.capture, wording: label ? { label } : { key } })
  if (input.consents.siteUpdates) await setConsent(tx, contact.channelId, 'site_updates', true, capture('consent.site_updates'))
  for (const key of input.consents.custom ?? []) {
    await setConsent(tx, contact.channelId, `custom:${key}`, true, capture(`custom:${key}`, input.consentLabels?.[key]))
  }

  const today = todayIn(input.campaign.timezone)
  if (newSubscription) {
    await bumpStat(tx, input.campaign.id, today, 'signups')
    if (sub.referred_by) await bumpStat(tx, input.campaign.id, today, 'share_signups')
  }
  if (sub.verified_at && newSubscription) await bumpStat(tx, input.campaign.id, today, 'verifications')
  const after = before === null ? null : await appPersonalTime(tx, sub, input.campaign)
  const timeKept = after !== null && after !== before ? after : null
  return { subscription: sub, userId, contactId: contact.contactId, channelId: contact.channelId, verifyToken, newSubscription, verifiedNow: !!sub.verified_at && !wasVerified, timeKept }
}

// The current prayer time (HH:MM) of a subscription the app uses, in a
// personal-start campaign; null otherwise.
async function appPersonalTime(tx: Tx, sub: SubscriptionRow, campaign: CampaignRow): Promise<string | null> {
  if (!sub.app_synced_at || campaign.start_mode !== 'join') return null
  const row = await tx.selectFrom('pt_commitment').select('time').where('subscription_id', '=', sub.id).where('campaign_id', '=', campaign.id).where('left_at', 'is', null).executeTakeFirst()
  return row ? String(row.time).slice(0, 5) : null
}

export async function verifySubscription(tx: Tx, token: string): Promise<SubscriptionRow | null> {
  const sub = await tx.selectFrom('pt_subscription').selectAll().where('verify_token_hash', '=', hashToken(token)).executeTakeFirst()
  if (!sub) return null
  if (sub.verify_expires_at && new Date(sub.verify_expires_at) < new Date()) return null
  // The link proves the address it was mailed to, so it stops working once the
  // contact's address is another one.
  const email = sub.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
  if (!email || !sub.verify_email || normalizeEmail(email.email).normalized !== sub.verify_email) return null
  // A subscription that has an account confirms that account's address only.
  if (sub.user_id && await subscriptionEmail(tx, sub) !== sub.verify_email) return null
  await markChannelVerified(tx, email.channelId)
  await tx
    .updateTable('pt_subscription')
    .set({ verified_at: sub.verified_at ?? new Date(), verify_token_hash: null, verify_expires_at: null, verify_email: null, updated_at: new Date() })
    .where('id', '=', sub.id)
    .execute()
  const account = await ensureAccount(tx, sub.verify_email, sub.language)
  await markAccountVerified(tx, account.id)
  await linkSubscriptionToAccount(tx, sub.id, { ...account, verified: true })
  const updated = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', sub.id).executeTakeFirstOrThrow()
  await refreshReminders(tx, sub.id)
  if (!sub.verified_at) {
    const campaign = await tx.selectFrom('pt_commitment').select('campaign_id').where('subscription_id', '=', sub.id).orderBy('created_at', 'desc').executeTakeFirst()
    const c = campaign ? await tx.selectFrom('pt_campaign').select(['id', 'timezone']).where('id', '=', campaign.campaign_id).executeTakeFirst() : null
    await bumpStat(tx, c?.id ?? null, todayIn(c?.timezone ?? 'UTC'), 'verifications')
  }
  return updated
}

// `by` is recorded when the status becomes unsubscribed: the person, unless
// the site's team did it. Any change of status uses up a restart link.
export async function setSubscriptionStatus(tx: Tx, subscriptionId: string, status: SubscriptionRow['status'], by: UnsubscribedBy = 'person'): Promise<void> {
  const now = new Date()
  await tx
    .updateTable('pt_subscription')
    .set({
      status,
      unsubscribed_at: status === 'unsubscribed' ? now : null,
      unsubscribed_by: status === 'unsubscribed' ? by : null,
      restart_token_hash: null,
      inactive_at: status === 'inactive' ? now : null,
      completed_at: status === 'completed' ? now : null,
      ...(status === 'active' ? { checkin_cycle_started_at: now, last_activity_at: now } : {}),
      updated_at: now
    })
    .where('id', '=', subscriptionId)
    .execute()
  await refreshReminders(tx, subscriptionId)
}

// Someone who stopped their own reminders: the site's team cannot switch them
// back on, only email a restart link. Rows with no `unsubscribed_by` count.
export function unsubscribedByPerson(sub: Pick<SubscriptionRow, 'status' | 'unsubscribed_by'>): boolean {
  return sub.status === 'unsubscribed' && sub.unsubscribed_by !== 'staff'
}

// A status set by the site's team. False, with nothing changed, for someone
// who unsubscribed themselves: any other status would let the team switch
// their reminders back on.
export async function setStatusAsStaff(tx: Tx, subscriptionId: string, status: SubscriptionRow['status']): Promise<boolean> {
  const sub = await tx.selectFrom('pt_subscription').select(['status', 'unsubscribed_by']).where('id', '=', subscriptionId).forUpdate().executeTakeFirst()
  if (!sub) return false
  // Saving "unsubscribed" again keeps who unsubscribed.
  if (sub.status === 'unsubscribed' && status === 'unsubscribed') return true
  if (unsubscribedByPerson(sub)) return false
  await setSubscriptionStatus(tx, subscriptionId, status, 'staff')
  return true
}

// The token for a restart link emailed to someone who unsubscribed
// themselves. Null when one was issued in the last RESTART_LINK_DAYS days, or
// the subscription is not one a restart link restarts.
export async function issueRestartToken(tx: Tx, subscriptionId: string, now: Date = new Date()): Promise<string | null> {
  const token = randomToken(24)
  const row = await tx
    .updateTable('pt_subscription')
    .set({ restart_token_hash: hashToken(token), restart_sent_at: now, updated_at: now })
    .where('id', '=', subscriptionId)
    .where('status', '=', 'unsubscribed')
    .where(eb => eb.or([eb('unsubscribed_by', 'is', null), eb('unsubscribed_by', '=', 'person')]))
    .where('anonymized_at', 'is', null)
    .where(eb => eb.or([eb('restart_sent_at', 'is', null), eb('restart_sent_at', '<=', new Date(now.getTime() - RESTART_LINK_DAYS * 86_400_000))]))
    .returning('id')
    .executeTakeFirst()
  return row ? token : null
}

function restartable(tx: Tx, token: string, now: Date) {
  return tx
    .selectFrom('pt_subscription')
    .where('restart_token_hash', '=', hashToken(token))
    .where('status', '=', 'unsubscribed')
    .where(eb => eb.or([eb('unsubscribed_by', 'is', null), eb('unsubscribed_by', '=', 'person')]))
    .where('anonymized_at', 'is', null)
    .where('restart_sent_at', '>', new Date(now.getTime() - RESTART_LINK_DAYS * 86_400_000))
}

// Whether a restart link still works. Reading it changes nothing.
export async function restartLinkValid(tx: Tx, token: string, now: Date = new Date()): Promise<boolean> {
  if (!token || token.length > 200) return false
  return !!await restartable(tx, token, now).select('id').executeTakeFirst()
}

// Uses up a restart link: the subscription is active again and its reminders
// resume. Null for a link that is unknown, used or older than RESTART_LINK_DAYS days.
export async function restartSubscription(tx: Tx, token: string, now: Date = new Date()): Promise<SubscriptionRow | null> {
  if (!token || token.length > 200) return null
  const sub = await restartable(tx, token, now).select('id').forUpdate().executeTakeFirst()
  if (!sub) return null
  await setSubscriptionStatus(tx, sub.id, 'active')
  return await tx.selectFrom('pt_subscription').selectAll().where('id', '=', sub.id).executeTakeFirstOrThrow()
}

// A fresh confirmation link for a subscription that is not confirmed, bound to
// the contact's current primary address as a signup's is. Null when the
// subscription is confirmed or has no address to confirm.
export async function reissueVerifyToken(tx: Tx, subscriptionId: string, now: Date = new Date()): Promise<{ token: string, email: string, subscription: SubscriptionRow } | null> {
  const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub || sub.verified_at || sub.anonymized_at || !sub.email || !sub.contact_id) return null
  const email = await primaryEmailOf(tx, sub.contact_id)
  if (!email) return null
  const token = randomToken(24)
  const subscription = await tx
    .updateTable('pt_subscription')
    .set({ verify_token_hash: hashToken(token), verify_expires_at: new Date(now.getTime() + VERIFY_TOKEN_DAYS * 86_400_000), verify_email: email.email, updated_at: now })
    .where('id', '=', sub.id)
    .where('verified_at', 'is', null)
    .returningAll()
    .executeTakeFirst()
  return subscription ? { token, email: email.email, subscription } : null
}

// Activity (a prayer session, an Amen, a check-in answer) keeps a subscription
// alive and reactivates an inactive one; `unsubscribed` is sticky.
export async function recordActivity(tx: Tx, subscriptionId: string): Promise<void> {
  const sub = await tx.selectFrom('pt_subscription').select(['status']).where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub) return
  await tx.updateTable('pt_subscription').set({ last_activity_at: new Date() }).where('id', '=', subscriptionId).execute()
  if (sub.status === 'inactive') await setSubscriptionStatus(tx, subscriptionId, 'active')
}

// ── Self-service data ──────────────────────────────────────────────────────

export async function personData(tx: Tx, subscriptionId: string) {
  const sub = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub) return null
  const contact = sub.contact_id ? await tx.selectFrom('records_entries').select(['name', 'data', 'created_at']).where('id', '=', sub.contact_id).executeTakeFirst() : null
  const email = sub.contact_id ? await primaryEmailOf(tx, sub.contact_id) : null
  const commitments = await tx
    .selectFrom('pt_commitment as c')
    .innerJoin('pt_campaign as k', 'k.id', 'c.campaign_id')
    .select(['k.name as campaign', 'c.kind', 'c.frequency', 'c.days_of_week', 'c.day_of_month', 'c.time', 'c.timezone', 'c.duration_min', 'c.dates', 'c.starts_on', 'c.ends_on', 'c.paused'])
    .where('c.subscription_id', '=', subscriptionId)
    .execute()
  return {
    profile: {
      name: contact?.name ?? null,
      email: email?.email ?? null,
      language: sub.language,
      timezone: sub.timezone,
      status: sub.status,
      signed_up: sub.created_at,
      verified: sub.verified_at
    },
    custom_answers: Object.fromEntries(Object.entries((contact?.data ?? {}) as Record<string, unknown>).filter(([k]) => k.startsWith('pt_') && k !== 'pt_language')),
    reminder_times: commitments,
    consent: email ? await consentState(tx, email.channelId) : {},
    consent_history: email ? await consentHistory(tx, email.channelId) : []
  }
}

// Deletes a CRM contact with its address. Consent proof events stay (the CRM
// keeps them past erasure).
async function deleteContact(tx: Tx, contactId: string): Promise<void> {
  const channels = await tx.selectFrom('crm_contact_channels').select('channel_id').where('record_id', '=', contactId).execute()
  await tx.deleteFrom('records_entries').where('id', '=', contactId).execute()
  for (const ch of channels) await deleteChannelIfUnused(tx, ch.channel_id)
}

// Deletes a subscription outright, with its commitments, prayer totals and
// contact. Only for signups nobody confirmed, which no campaign counts; a
// person who asks for their data to go is detached instead.
export async function deleteSubscriptionData(tx: Tx, subscriptionId: string): Promise<void> {
  const sub = await tx.selectFrom('pt_subscription').select(['contact_id']).where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub) return
  await tx.deleteFrom('pt_subscription').where('id', '=', subscriptionId).execute()
  if (sub.contact_id) await deleteContact(tx, sub.contact_id)
}

// "Delete my data" on this site: deletes what says who the person is and
// keeps the prayer that happened. Their contact, emails, email series, check-ins and link
// to the account go; prayer sessions, prayer totals and prayer times stay on
// a subscription that belongs to nobody, so the campaign's history doesn't
// change. Their prayer times in running campaigns end today. An account left
// with nothing is removed by the worker's retention sweep, which can see
// every site.
export async function detachSubscription(tx: Tx, subscriptionId: string, now: Date = new Date()): Promise<void> {
  const sub = await tx.selectFrom('pt_subscription').select(['contact_id', 'user_id', 'email', 'app_synced_at', 'verified_at', 'anonymized_at']).where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub || sub.anonymized_at) return
  if (sub.email && !sub.verified_at && !sub.app_synced_at) return await deleteSubscriptionData(tx, subscriptionId)
  const running = await tx
    .selectFrom('pt_commitment as c')
    .innerJoin('pt_campaign as k', 'k.id', 'c.campaign_id')
    .select('c.campaign_id')
    .distinct()
    .where('c.subscription_id', '=', subscriptionId)
    .where('k.ended_at', 'is', null)
    .execute()
  for (const c of running) await leaveCampaign(tx, subscriptionId, c.campaign_id, now)
  await tx.updateTable('pt_prayer_session').set({ user_id: null })
    .where(eb => eb.or([eb('subscription_id', '=', subscriptionId), ...(sub.user_id ? [eb('user_id', '=', sub.user_id)] : [])])).execute()
  await tx.deleteFrom('pt_email_log').where('subscription_id', '=', subscriptionId).execute()
  await tx.deleteFrom('pt_signup_request').where('subscription_id', '=', subscriptionId).execute()
  await tx.deleteFrom('pt_checkin').where('subscription_id', '=', subscriptionId).execute()
  // The site's email series for the person: what they got goes, and signing
  // up again starts the series afresh.
  // Only this site's: the staff org's series for champions stay.
  await tx.deleteFrom('pt_series_enrollment').where('org_id', '=', sql<string>`current_org_id()`)
    .where(eb => eb.or([eb('subscription_id', '=', subscriptionId), ...(sub.user_id ? [eb('user_id', '=', sub.user_id)] : [])])).execute()
  if (sub.user_id) await tx.deleteFrom('pt_series_sent').where('org_id', '=', sql<string>`current_org_id()`).where('user_id', '=', sub.user_id).execute()
  await tx.updateTable('pt_subscription').set({ ...NO_PERSON, contact_id: null, platform_news_requested_at: null, anonymized_at: now, updated_at: now }).where('id', '=', subscriptionId).execute()
  if (sub.contact_id) await deleteContact(tx, sub.contact_id)
}

// The subscription's own fields that lead back to the person.
const NO_PERSON = {
  user_id: null,
  verify_token_hash: null,
  verify_expires_at: null,
  verify_email: null,
  restart_token_hash: null,
  joined_from: null
}

export const ANONYMIZED_NAME = 'Anonymized'

// Retention: removes the person's data on this site, keeping the subscription row for counts.
// Consent proof events keep their address fingerprint but lose the address itself.
export async function anonymizeSubscription(tx: Tx, subscriptionId: string, now: Date = new Date()): Promise<boolean> {
  const sub = await tx.selectFrom('pt_subscription').select(['contact_id', 'anonymized_at']).where('id', '=', subscriptionId).executeTakeFirst()
  if (!sub || sub.anonymized_at) return false
  await tx.deleteFrom('pt_commitment').where('subscription_id', '=', subscriptionId).execute()
  await tx.deleteFrom('pt_email_log').where('subscription_id', '=', subscriptionId).execute()
  await tx.deleteFrom('pt_signup_request').where('subscription_id', '=', subscriptionId).execute()
  if (sub.contact_id) {
    const channels = await tx.selectFrom('crm_contact_channels').select('channel_id').where('record_id', '=', sub.contact_id).execute()
    await tx.deleteFrom('crm_contact_channels').where('record_id', '=', sub.contact_id).execute()
    for (const ch of channels) {
      await tx.updateTable('crm_consent_events').set({ channel_value: ANONYMIZED_NAME, ip: null, user_agent: null }).where('channel_id', '=', ch.channel_id).execute()
      await deleteChannelIfUnused(tx, ch.channel_id)
    }
    await sql`DELETE FROM records_field_entries WHERE record_id = ${sub.contact_id}`.execute(tx)
    await tx.updateTable('records_activity').set({ old_value: null, new_value: null }).where('record_id', '=', sub.contact_id).execute()
    await tx
      .updateTable('records_entries')
      .set({ name: ANONYMIZED_NAME, data: sql`'{}'::jsonb`, user_id: null, updated_at: now })
      .where('id', '=', sub.contact_id)
      .execute()
  }
  await tx
    .updateTable('pt_subscription')
    .set({
      ...NO_PERSON,
      anonymized_at: now,
      updated_at: now
    })
    .where('id', '=', subscriptionId)
    .execute()
  return true
}
