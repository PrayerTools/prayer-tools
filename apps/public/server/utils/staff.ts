// News from Prayer.Tools, Gospel Ambition News and updates for champions are platform consent,
// held on contacts in the staff org's CRM. The staff org has no pt_site, so it
// never resolves as a site.
import { sql } from 'kysely'
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { championSeriesState, setChampionSeries } from '@prayertools/shared/email/series-enroll'
import { CHAMPION_TAG, normalizeEmail, PLATFORM_NEWS_WORDING_VERSION, PURPOSE_CHAMPION_UPDATES, PURPOSE_GO_NEWS, PURPOSE_PLATFORM_NEWS, setConsent, upsertContact, withdrawNewsForRemoval, type ConsentCapture } from '@prayertools/shared/crm'
import { accountByEmail, linkContactToAccount, type Account } from '@prayertools/shared/accounts'
import { GO_CRM_PURPOSE_LISTS, queueGoCrm } from '@prayertools/shared/go-crm'
import type { CampaignRow } from '@prayertools/shared/subscriptions'
import { useDb } from './db'

export const STAFF_ORG_SLUG = 'staff'
let staffId: string | null = null

export async function staffOrgId(): Promise<string> {
  if (staffId) return staffId
  const db = useDb()
  await db
    .insertInto('orgs')
    .values({ slug: STAFF_ORG_SLUG, name: 'Prayer.Tools', created_at: new Date(), updated_at: new Date() })
    .onConflict(oc => oc.column('slug').doNothing())
    .execute()
  const row = await db.selectFrom('orgs').select('id').where('slug', '=', STAFF_ORG_SLUG).executeTakeFirstOrThrow()
  staffId = row.id
  return row.id
}

export const NEWS_PURPOSES = [PURPOSE_PLATFORM_NEWS, PURPOSE_GO_NEWS] as const
export type NewsPurpose = typeof NEWS_PURPOSES[number]

// My prayer's switch for each list.
const newsWording = (purpose: NewsPurpose) => ({ key: purpose === PURPOSE_PLATFORM_NEWS ? 'consent.prayer_tools_news' : 'consent.go_news', version: PLATFORM_NEWS_WORDING_VERSION })

// The signup box: News from Prayer.Tools and Gospel Ambition News. Called once
// the address is verified, so the contact joins the account. Also sends the
// address to the Gospel Ambition CRM, with the campaign it was asked for in.
export async function grantPlatformNews(email: string, name: string | null, capture: Omit<ConsentCapture, 'wording'>, campaign: CampaignRow | null = null): Promise<void> {
  const orgId = await staffOrgId()
  const account = await accountByEmail(useDb(), email)
  await withOrg(useDb(), orgId, async (tx) => {
    const contact = await upsertContact(tx, { email, name, source: 'site signup' })
    for (const purpose of NEWS_PURPOSES) await setConsent(tx, contact.channelId, purpose, true, { ...capture, wording: { key: 'consent.platform_news', version: PLATFORM_NEWS_WORDING_VERSION } })
    if (account?.verified) await linkContactToAccount(tx, contact.contactId, account)
    await queueGoCrm(tx, { kind: 'news', contactId: contact.contactId, channelId: contact.channelId, campaignId: campaign?.id ?? null, campaignOrgId: campaign?.org_id ?? null }, { orgId })
  })
}

// Staff-org channels with the purpose granted: those of contacts linked to the
// account, and the account's own address.
async function newsChannels(tx: Tx, userId: string, email: string | null, purpose: NewsPurpose): Promise<string[]> {
  const rows = await tx
    .selectFrom('crm_channel_consents as c')
    .innerJoin('crm_channels as ch', 'ch.id', 'c.channel_id')
    .select('c.channel_id')
    .distinct()
    .where('c.purpose', '=', purpose)
    .where('c.status', '=', 'opt_in')
    .where(eb => eb.or([
      eb('c.channel_id', 'in', eb.selectFrom('crm_contact_channels as cc')
        .innerJoin('records_entries as r', 'r.id', 'cc.record_id')
        .select('cc.channel_id')
        .where('r.user_id', '=', userId)),
      ...(email ? [eb('ch.normalized_value', '=', normalizeEmail(email).normalized)] : [])
    ]))
    .execute()
  return rows.map(r => r.channel_id)
}

export async function newsGranted(userId: string, email: string | null): Promise<Record<NewsPurpose, boolean>> {
  return await withOrg(useDb(), await staffOrgId(), async tx => ({
    platform_news: (await newsChannels(tx, userId, email, PURPOSE_PLATFORM_NEWS)).length > 0,
    go_news: (await newsChannels(tx, userId, email, PURPOSE_GO_NEWS)).length > 0
  }))
}

// One news list from My prayer. Granting records it on the account's address
// and subscribes that address in the Gospel Ambition CRM; withdrawing covers
// every address it was granted on, and setConsent tells the CRM.
export async function setNews(account: Account & { email: string }, purpose: NewsPurpose, grant: boolean, capture: Omit<ConsentCapture, 'wording'>): Promise<void> {
  const orgId = await staffOrgId()
  await withOrg(useDb(), orgId, async (tx) => {
    const full = { ...capture, wording: newsWording(purpose) }
    if (!grant) {
      for (const id of await newsChannels(tx, account.id, account.email, purpose)) await setConsent(tx, id, purpose, false, full)
      return
    }
    const contact = await upsertContact(tx, { email: account.email, name: account.display_name, source: 'my prayer' })
    if (account.verified) await linkContactToAccount(tx, contact.contactId, account)
    if (await setConsent(tx, contact.channelId, purpose, true, full)) {
      await queueGoCrm(tx, { kind: 'subscribe', channelId: contact.channelId, contactId: contact.contactId, lists: [GO_CRM_PURPOSE_LISTS[purpose]!] }, { orgId })
    }
  })
}

// Before an account is deleted: withdraws both news lists on every staff-org
// address that holds them for the account, linked to it or not, so the Gospel
// Ambition CRM unsubscribes each one.
export async function withdrawNewsForAccountRemoval(userId: string, email: string | null, capture: Omit<ConsentCapture, 'wording'>): Promise<void> {
  await withOrg(useDb(), await staffOrgId(), async (tx) => {
    const ids = new Set<string>()
    for (const purpose of NEWS_PURPOSES) for (const id of await newsChannels(tx, userId, email, purpose)) ids.add(id)
    for (const id of ids) await withdrawNewsForRemoval(tx, id, capture)
  })
}

// Staff-org email channels of the account's champion contacts (tagged when
// they create a site): contacts linked to the account or holding its address.
async function championChannels(tx: Tx, userId: string, email: string | null): Promise<{ id: string, optedIn: boolean }[]> {
  const normalized = email ? normalizeEmail(email).normalized : null
  const rows = await sql<{ id: string, opted_in: boolean }>`
    SELECT DISTINCT ch.id, EXISTS (
      SELECT 1 FROM crm_channel_consents k
      WHERE k.channel_id = ch.id AND k.purpose = ${PURPOSE_CHAMPION_UPDATES} AND k.status = 'opt_in'
    ) AS opted_in
    FROM records_field_entries t
    JOIN records_entries r ON r.id = t.record_id
    JOIN crm_contact_channels cc ON cc.record_id = r.id
    JOIN crm_channels ch ON ch.id = cc.channel_id
    WHERE t.field_key = 'tags' AND t.normalized_value = ${CHAMPION_TAG}
      AND ch.channel_type = 'email' AND r.closed_at IS NULL
      AND (r.user_id = ${userId} OR ch.normalized_value = ${normalized})
  `.execute(tx)
  return rows.rows.map(r => ({ id: r.id, optedIn: r.opted_in }))
}

// Whether the account gets updates for champions; null when it isn't a champion.
export async function championUpdatesGranted(userId: string, email: string | null): Promise<boolean | null> {
  const channels = await withOrg(useDb(), await staffOrgId(), tx => championChannels(tx, userId, email))
  return channels.length ? channels.some(c => c.optedIn) : null
}

export async function setChampionUpdates(userId: string, email: string | null, grant: boolean, capture: Omit<ConsentCapture, 'wording'>): Promise<boolean> {
  return await withOrg(useDb(), await staffOrgId(), async (tx) => {
    const channels = await championChannels(tx, userId, email)
    for (const c of channels) await setConsent(tx, c.id, PURPOSE_CHAMPION_UPDATES, grant, { ...capture, wording: { key: 'consent.champion_updates' } })
    return channels.length > 0
  })
}

// Whether the account gets the champion email series; null when it never started one.
export async function championSeriesGranted(userId: string, email: string | null): Promise<boolean | null> {
  return await withOrg(useDb(), await staffOrgId(), tx => championSeriesState(tx, userId, email))
}

export async function setChampionSeriesFor(userId: string, email: string | null, grant: boolean, capture: Omit<ConsentCapture, 'wording'>): Promise<boolean> {
  return await withOrg(useDb(), await staffOrgId(), tx => setChampionSeries(tx, userId, email, grant, capture))
}
