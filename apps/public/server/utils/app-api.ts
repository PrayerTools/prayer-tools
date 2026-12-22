// Helpers for the mobile app API: device credentials (Bearer, stored hashed),
// sites by slug, and the account's subscription on a site.
import type { H3Event } from 'h3'
import { sql } from 'kysely'
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { hashToken, shortCode } from '@prayertools/shared/tokens'
import type { CampaignRow, CommitmentRow, SubscriptionRow } from '@prayertools/shared/subscriptions'
import { campaignStatus, defaultDuration, durationOptions, durationRule, goalTarget, isSideCampaign, slotMinutes } from '@prayertools/shared/setup'
import { toIsoDate } from '@prayertools/shared/dates'
import { nameAppSubscription } from '@prayertools/shared/app-sign-in'
import { accountById, isOperator, removedByDeletion, type Account } from '@prayertools/shared/accounts'
import { campaignEntries } from '@prayertools/shared/content'
import { subdomainUrl } from '@prayertools/shared/site'
import { useDb } from './db'

export interface Device {
  deviceId: string
  userId: string
}

export async function requireDevice(event: H3Event): Promise<Device> {
  const auth = getRequestHeader(event, 'authorization') ?? ''
  const token = auth.startsWith('Bearer ') ? auth.slice(7).trim() : ''
  if (!token || token.length > 200) throw createError({ statusCode: 401, statusMessage: 'Missing credential' })
  const row = await useDb().selectFrom('pt_user_device').select(['id', 'user_id', 'last_seen_at']).where('credential_hash', '=', hashToken(token)).executeTakeFirst()
  if (!row) {
    // A phone whose account was deleted clears itself; any other registers again.
    const deleted = await removedByDeletion(useDb(), hashToken(token))
    throw createError({ statusCode: 401, statusMessage: deleted ? 'Account deleted' : 'Unknown credential' })
  }
  if (Date.now() - new Date(row.last_seen_at).getTime() > 3_600_000) {
    await useDb().updateTable('pt_user_device').set({ last_seen_at: new Date() }).where('id', '=', row.id).execute()
  }
  return { deviceId: row.id, userId: row.user_id }
}

// The device when the request carries a credential, else null.
export async function optionalDevice(event: H3Event): Promise<Device | null> {
  return getRequestHeader(event, 'authorization') ? await requireDevice(event) : null
}

// Records that the phone just proved who the person is.
export async function markDeviceSignedIn(deviceId: string): Promise<void> {
  await useDb().updateTable('pt_user_device').set({ signed_in_at: new Date() }).where('id', '=', deviceId).execute()
}

// The account a phone is signed in to, as the app is told it. `can_edit`: the
// address can be changed in the app. As on My prayer, an operator's changes
// only in the admin app. A name can always be changed.
export async function appAccountJson(account: Account) {
  return {
    intercessor_id: account.id,
    name: account.display_name || null,
    email: account.email,
    can_edit: !!account.email && !(await isOperator(useDb(), account.id))
  }
}

// The account the phone is signed in to. 403 `signed_out` while it is anonymous.
export async function requireSignedInAccount(event: H3Event): Promise<{ device: Device, account: Account }> {
  const device = await requireDevice(event)
  const account = await accountById(useDb(), device.userId)
  if (!account?.email) throw createError({ statusCode: 403, statusMessage: 'signed_out' })
  return { device, account }
}

// The signed-in account, when its address may change in the app. 403
// `operator` when it may not.
export async function requireMovableAccount(event: H3Event): Promise<{ device: Device, account: Account }> {
  const signedIn = await requireSignedInAccount(event)
  if (!(await appAccountJson(signedIn.account)).can_edit) throw createError({ statusCode: 403, statusMessage: 'operator' })
  return signedIn
}

// As on My prayer, a stolen long-lived credential can't move the account to
// another address: the phone must have signed in within the last minutes.
export const APP_EMAIL_CHANGE_SIGN_IN_MINUTES = 30

export async function requireRecentSignIn(device: Device): Promise<void> {
  const row = await useDb().selectFrom('pt_user_device').select('signed_in_at').where('id', '=', device.deviceId).executeTakeFirst()
  if (!row?.signed_in_at || Date.now() - new Date(row.signed_in_at).getTime() > APP_EMAIL_CHANGE_SIGN_IN_MINUTES * 60_000) {
    throw createError({ statusCode: 403, statusMessage: 'reauth' })
  }
}

export interface ApiSite {
  orgId: string
  slug: string
  name: string
}

const siteCache = new Map<string, { value: ApiSite | null, expires: number }>()

// Published (or archived) sites by slug; drafts never show in the API.
export async function apiSite(slug: string | undefined): Promise<ApiSite> {
  const key = (slug ?? '').toLowerCase()
  const hit = siteCache.get(key)
  let value: ApiSite | null
  if (hit && hit.expires > Date.now()) {
    value = hit.value
  } else {
    value = null
    const org = /^[a-z0-9-]{1,40}$/.test(key) ? await useDb().selectFrom('orgs').select(['id', 'slug', 'name', 'suspended_at']).where('slug', '=', key).executeTakeFirst() : null
    if (org && !org.suspended_at) {
      const status = await withOrg(useDb(), org.id, async tx => (await tx.selectFrom('pt_site').select('status').executeTakeFirst())?.status)
      if (status && status !== 'draft') value = { orgId: org.id, slug: org.slug, name: org.name }
    }
    siteCache.set(key, { value, expires: Date.now() + 15_000 })
  }
  if (!value) throw createError({ statusCode: 404, statusMessage: 'Site not found' })
  return value
}

// A site for a form sent from the app, with the host its analytics name.
export async function appFormSite(slug: string | undefined): Promise<{ orgId: string, slug: string, host: string }> {
  const site = await apiSite(slug)
  return { orgId: site.orgId, slug: site.slug, host: new URL(subdomainUrl(site.slug)).host }
}

// The account's subscription on the site, made on the web or in the app.
export async function appSubscription(tx: Tx, userId: string): Promise<SubscriptionRow | null> {
  return await tx.selectFrom('pt_subscription').selectAll().where('user_id', '=', userId).executeTakeFirst() ?? null
}

// The account's subscription on the site, made on first use in the app. A
// new one has email off: the app reminds on the phone, and the person turns
// email on themselves. Marked as synced to the app either way.
export async function ensureAppSubscription(tx: Tx, userId: string, opts: { language?: string | null, timezone?: string | null, referral?: string | null }): Promise<SubscriptionRow> {
  let sub = await appSubscription(tx, userId)
  if (!sub) {
    const site = await tx.selectFrom('pt_site').select(['languages', 'default_language', 'timezone']).executeTakeFirstOrThrow()
    let referredBy: string | null = null
    if (opts.referral) {
      const ref = await tx.selectFrom('pt_subscription').select('referral_code').where('referral_code', '=', opts.referral).executeTakeFirst()
      referredBy = ref?.referral_code ?? null
    }
    await sql`
      INSERT INTO pt_subscription (user_id, email, app_synced_at, language, timezone, referral_code, referred_by, last_activity_at, checkin_cycle_started_at)
      VALUES (${userId}, false, now(), ${opts.language && site.languages.includes(opts.language) ? opts.language : site.default_language},
              ${opts.timezone || site.timezone}, ${shortCode(6)}, ${referredBy}, now(), now())
      ON CONFLICT (org_id, user_id) WHERE user_id IS NOT NULL DO NOTHING
    `.execute(tx)
    sub = (await appSubscription(tx, userId))!
  }
  if (!sub.app_synced_at) {
    sub = await tx.updateTable('pt_subscription').set({ app_synced_at: new Date() }).where('id', '=', sub.id).returningAll().executeTakeFirstOrThrow()
  }
  // A signed-in account joining a site gets its contact there, as signing in
  // gives one to the sites the phone joined before (also mends subscriptions
  // made before this did).
  if (!sub.contact_id && await nameAppSubscription(tx, sub.id, userId)) sub = (await appSubscription(tx, userId))!
  return sub
}

// A subscription as the app sees it. `email`: whether its emails are on
// (they go out once the address is confirmed, `email_confirmed`).
export function subscriptionJson(sub: SubscriptionRow) {
  return {
    id: sub.id,
    status: sub.status,
    language: sub.language,
    timezone: sub.timezone,
    referral_code: sub.referral_code,
    email: sub.email,
    email_confirmed: !!sub.verified_at
  }
}

export function commitmentJson(c: CommitmentRow) {
  return {
    id: c.id,
    campaign_id: c.campaign_id,
    kind: c.kind,
    frequency: c.frequency,
    days_of_week: (c.days_of_week ?? []).map(Number),
    day_of_month: c.day_of_month,
    time: c.time,
    timezone: c.timezone,
    duration_min: c.duration_min,
    dates: (c.dates ?? []).map(d => new Date(d).toISOString()),
    starts_on: toIsoDate(c.starts_on as unknown as string),
    ends_on: toIsoDate(c.ends_on as unknown as string | null),
    paused: c.paused,
    // Personal-start campaigns: the entry the person is on, and the day they
    // last moved forward (the next entry opens the day after it).
    current_entry: c.entries_done + 1,
    advanced_on: toIsoDate(c.advanced_on as unknown as string | null)
  }
}

// How many entries a personal-start campaign has, for `campaignJson`. Other
// campaigns don't use it, so they skip the content lookup it can take.
export async function joinEntries(tx: Tx, c: CampaignRow): Promise<number | null> {
  return c.start_mode === 'join' ? await campaignEntries(tx, c) : null
}

// `entries`: how many entries a personal-start campaign has, from
// `joinEntries`.
export function campaignJson(c: CampaignRow, siteDefaultDuration: number, entries: number | null) {
  return {
    id: c.id,
    slug: c.slug,
    name: c.name,
    kind: isSideCampaign(c) ? 'side' : 'main',
    status: campaignStatus(c),
    goal: c.goal,
    goal_target: goalTarget(c),
    cadence: c.cadence,
    start_mode: c.start_mode,
    start_date: c.start_date,
    end_date: c.end_date,
    length_days: c.length_days,
    entries: c.start_mode === 'join' && entries ? entries : null,
    timezone: c.timezone,
    duration: durationRule(c.goal, c.track_time),
    duration_options: durationOptions(c),
    default_duration_min: defaultDuration(c, siteDefaultDuration),
    slot_minutes: c.goal === 'coverage' ? slotMinutes(c) : null
  }
}
