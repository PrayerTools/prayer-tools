// "Notify me when this campaign runs again". A request counts once its owner
// confirms it from the emailed link, or at once when made from a signed-in
// account, and only for the address that confirmed it, while that is still
// the contact's primary email; the worker then tells them once, when the next
// run in the campaign's series is published. Runs inside the site's org.
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import type { CampaignRow } from './subscriptions'
import { linkContactToAccount, type Account } from './accounts'
import { campaignSeries } from './campaigns'
import { markChannelVerified, normalizeEmail, primaryEmailAddress, primaryEmailOf, PURPOSE_SITE_UPDATES, setConsent, upsertContact, type ConsentCapture } from './crm'
import { campaignStatus } from './setup'
import { hashToken, randomToken } from './tokens'

export const NOTIFY_CONFIRM_DAYS = 7

// The wording a request's site-updates consent is recorded with.
export const NOTIFY_WORDING_KEY = 'between.notify_title'

// Requests that count: confirmed, not yet answered, and confirmed by the
// address that is still the contact's primary email.
export function countedRequests(tx: Tx) {
  return tx
    .selectFrom('pt_notify_request as n')
    .where('n.confirmed_at', 'is not', null)
    .where('n.notified_at', 'is', null)
    .where('n.confirmed_email', '=', primaryEmailAddress('n.contact_id'))
}

// Saves an unconfirmed request for `email`, the contact's address the confirm
// link is mailed to, replacing an earlier one for the same campaign that this
// address has not confirmed, and returns the token for the link. Null when
// the address already waits, confirmed, for this campaign.
export async function requestNotify(tx: Tx, input: { contactId: string, campaignId: string, language: string, email: string }, now = new Date()): Promise<string | null> {
  const email = normalizeEmail(input.email).normalized
  const waiting = await tx
    .selectFrom('pt_notify_request')
    .select(['id', 'confirmed_at', 'confirmed_email'])
    .where('contact_id', '=', input.contactId)
    .where('campaign_id', '=', input.campaignId)
    .where('notified_at', 'is', null)
    .executeTakeFirst()
  if (waiting?.confirmed_at && waiting.confirmed_email === email) return null
  const token = randomToken(24)
  if (waiting) {
    await tx.updateTable('pt_notify_request')
      .set({ token_hash: hashToken(token), mailed_email: email, confirmed_at: null, confirmed_email: null, language: input.language, created_at: now })
      .where('id', '=', waiting.id)
      .execute()
  } else {
    await tx.insertInto('pt_notify_request').values({
      contact_id: input.contactId,
      campaign_id: input.campaignId,
      language: input.language,
      token_hash: hashToken(token),
      mailed_email: email
    }).execute()
  }
  return token
}

// The contact's waiting requests that do not count for `email`, its primary
// address: never confirmed, or confirmed by an address it no longer has.
async function uncountedRequests(tx: Tx, contactId: string, email: string) {
  return await tx
    .selectFrom('pt_notify_request')
    .select(['campaign_id', 'language'])
    .where('contact_id', '=', contactId)
    .where('notified_at', 'is', null)
    .where(eb => eb.or([eb('confirmed_at', 'is', null), eb('confirmed_email', 'is', null), eb('confirmed_email', '<>', email)]))
    .execute()
}

// How many of the contact's waiting requests its current address has yet to confirm.
export async function unconfirmedRequestCount(tx: Tx, contactId: string): Promise<number> {
  const email = await primaryEmailOf(tx, contactId)
  return email ? (await uncountedRequests(tx, contactId, email.email)).length : 0
}

// Fresh confirm links, each bound to the contact's current primary address,
// for its waiting requests that address has yet to confirm.
export async function reissueNotifyTokens(tx: Tx, contactId: string, now = new Date()): Promise<{ token: string, email: string, campaignId: string, language: string }[]> {
  const email = await primaryEmailOf(tx, contactId)
  if (!email) return []
  const waiting = await uncountedRequests(tx, contactId, email.email)
  const out: { token: string, email: string, campaignId: string, language: string }[] = []
  for (const r of waiting) {
    const token = await requestNotify(tx, { contactId, campaignId: r.campaign_id, language: r.language, email: email.email }, now)
    if (token) out.push({ token, email: email.email, campaignId: r.campaign_id, language: r.language })
  }
  return out
}

// Saves a request confirmed now by `email`, the contact's address, taking
// over one for the same campaign that this address has not confirmed.
// 'already' when the address already waits, confirmed, for it.
export async function requestNotifyConfirmed(tx: Tx, input: { contactId: string, campaignId: string, language: string, email: string }, now = new Date()): Promise<'confirmed' | 'already'> {
  const email = normalizeEmail(input.email).normalized
  const waiting = await tx
    .selectFrom('pt_notify_request')
    .select(['id', 'confirmed_at', 'confirmed_email'])
    .where('contact_id', '=', input.contactId)
    .where('campaign_id', '=', input.campaignId)
    .where('notified_at', 'is', null)
    .executeTakeFirst()
  if (waiting?.confirmed_at && waiting.confirmed_email === email) return 'already'
  if (waiting) {
    await tx.updateTable('pt_notify_request')
      .set({ confirmed_at: now, confirmed_email: email, token_hash: null, mailed_email: null, language: input.language })
      .where('id', '=', waiting.id)
      .execute()
    return 'confirmed'
  }
  const added = await tx.insertInto('pt_notify_request').values({
    contact_id: input.contactId,
    campaign_id: input.campaignId,
    language: input.language,
    confirmed_at: now,
    confirmed_email: email
  })
    .onConflict(oc => oc.columns(['contact_id', 'campaign_id']).where('notified_at', 'is', null).doNothing())
    .returning('id')
    .executeTakeFirst()
  return added ? 'confirmed' : 'already'
}

// A request from a signed-in account with a verified address: the site's
// contact for that address, linked to the account, gets the site-updates
// consent and a request confirmed now. 'closed' when the campaign's page
// offers no request form.
export async function requestNotifyAsAccount(tx: Tx, input: {
  site: { status: string }
  campaign: CampaignRow
  account: Account
  language: string
  consent: ConsentCapture
}, now = new Date()): Promise<'closed' | 'confirmed' | 'already'> {
  const { account } = input
  if (!account.verified || !account.email) throw new Error('requestNotifyAsAccount needs a verified address')
  if (!(await notifyOffer(tx, input.site, input.campaign, now)).form) return 'closed'
  const contact = await upsertContact(tx, { email: account.email, name: account.display_name || null, data: { pt_language: input.language }, source: 'notify form' })
  await markChannelVerified(tx, contact.channelId)
  await linkContactToAccount(tx, contact.contactId, account)
  await setConsent(tx, contact.channelId, PURPOSE_SITE_UPDATES, true, input.consent)
  return await requestNotifyConfirmed(tx, { contactId: contact.contactId, campaignId: input.campaign.id, language: input.language, email: account.email }, now)
}

// The app's "Notify me": the phone's account `userId` hears by push once the
// next run is published, with no address needed. 'closed' when the campaign's
// page offers no request form.
export async function requestNotifyInApp(tx: Tx, input: {
  site: { status: string }
  campaign: CampaignRow
  userId: string
  language: string
}, now = new Date()): Promise<'closed' | 'confirmed' | 'already'> {
  if (!(await notifyOffer(tx, input.site, input.campaign, now)).form) return 'closed'
  const added = await tx.insertInto('pt_app_notify_request')
    .values({ user_id: input.userId, campaign_id: input.campaign.id, language: input.language })
    .onConflict(oc => oc.columns(['user_id', 'campaign_id']).where('notified_at', 'is', null).doNothing())
    .returning('id')
    .executeTakeFirst()
  return added ? 'confirmed' : 'already'
}

// The sites the account has app requests on, answered or not. Runs in person scope.
export async function appNotifySites(tx: Tx, userId: string): Promise<string[]> {
  const rows = await tx.selectFrom('pt_app_notify_request').select('org_id').distinct().where('user_id', '=', userId).execute()
  return rows.map(r => r.org_id)
}

// The app requests still waiting on this site, and whether the account hears
// by email too.
export async function appNotifyWaiting(tx: Tx, userId: string): Promise<{ campaign: string, email: boolean }[]> {
  const rows = await tx
    .selectFrom('pt_app_notify_request as a')
    .innerJoin('pt_campaign as k', 'k.id', 'a.campaign_id')
    .select(['k.slug', appAlsoByEmail(tx).as('email')])
    .where('a.user_id', '=', userId)
    .where('a.notified_at', 'is', null)
    .execute()
  return rows.map(r => ({ campaign: r.slug, email: !!r.email }))
}

// Whether the account of app request `a` also waits, confirmed, by email.
function appAlsoByEmail(tx: Tx) {
  return sql<boolean>`EXISTS (${countedRequests(tx)
    .innerJoin('records_entries as r', 'r.id', 'n.contact_id')
    .select('n.id')
    .where('r.user_id', '=', sql<string>`a.user_id`)
    .where('n.campaign_id', '=', sql<string>`a.campaign_id`)})`
}

// Uses up a confirm link: the request counts for the address the link was
// mailed to, that address is verified and gets the site-updates consent,
// recorded with `capture`. Returns the campaign asked on, or null for an
// unknown, used or expired link, or once the contact's primary address is no
// longer the one the link was mailed to.
export async function confirmNotify(tx: Tx, token: string, capture: Omit<ConsentCapture, 'wording' | 'language'>, now = new Date()): Promise<{ campaignId: string } | null> {
  if (!token || token.length > 200) return null
  const pending = await tx
    .selectFrom('pt_notify_request')
    .select(['id', 'contact_id', 'mailed_email'])
    .where('token_hash', '=', hashToken(token))
    .where('confirmed_at', 'is', null)
    .where('created_at', '>', new Date(now.getTime() - NOTIFY_CONFIRM_DAYS * 86_400_000))
    .executeTakeFirst()
  if (!pending) return null
  const email = await primaryEmailOf(tx, pending.contact_id)
  if (!email || !pending.mailed_email || email.email !== pending.mailed_email) return null
  const row = await tx
    .updateTable('pt_notify_request')
    .set({ confirmed_at: now, confirmed_email: pending.mailed_email, token_hash: null })
    .where('id', '=', pending.id)
    .where('token_hash', '=', hashToken(token))
    .where('confirmed_at', 'is', null)
    .returning(['campaign_id', 'language'])
    .executeTakeFirst()
  if (!row) return null
  await markChannelVerified(tx, email.channelId)
  await setConsent(tx, email.channelId, PURPOSE_SITE_UPDATES, true, { ...capture, wording: { key: NOTIFY_WORDING_KEY }, language: row.language })
  return { campaignId: row.campaign_id }
}

// The run that answers a request made on `campaignId`, and the run its ended
// page sends people to: the oldest other published campaign of its series
// that is upcoming or running.
export async function nextRun(tx: Tx, campaignId: string, now = new Date()): Promise<CampaignRow | null> {
  const series = await campaignSeries(tx, campaignId)
  if (!series.some(c => c.id === campaignId)) return null
  return series.find(c => c.id !== campaignId && campaignStatus(c, now) !== 'ended') ?? null
}

// What a campaign's page offers once it has ended: the request form while no
// run of its series is open, else that run. Neither on an archived site, nor
// for a draft or a campaign that has not ended.
export async function notifyOffer(tx: Tx, site: { status: string }, campaign: CampaignRow, now = new Date()): Promise<{ form: boolean, running: CampaignRow | null }> {
  if (site.status === 'archived' || !campaign.published_at || campaignStatus(campaign, now) !== 'ended') return { form: false, running: null }
  const running = await nextRun(tx, campaign.id, now)
  return { form: !running, running }
}

// People waiting to hear, counted by the campaign asked on: email requests
// that count and app requests, once for someone who made both.
export async function waitingCounts(tx: Tx): Promise<Map<string, number>> {
  const emails = await countedRequests(tx)
    .select(['n.campaign_id', eb => eb.fn.countAll<string>().as('n')])
    .groupBy('n.campaign_id')
    .execute()
  const apps = await tx
    .selectFrom('pt_app_notify_request as a')
    .select(['a.campaign_id', eb => eb.fn.countAll<string>().as('n')])
    .where('a.notified_at', 'is', null)
    .where(eb => eb.not(appAlsoByEmail(tx)))
    .groupBy('a.campaign_id')
    .execute()
  const out = new Map<string, number>()
  for (const r of [...emails, ...apps]) out.set(r.campaign_id, (out.get(r.campaign_id) ?? 0) + Number(r.n))
  return out
}
