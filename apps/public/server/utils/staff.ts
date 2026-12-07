// "News from Prayer.Tools" and updates for champions are platform consent,
// held on contacts in the staff org's CRM. The staff org has no pt_site, so it
// never resolves as a site.
import { sql } from 'kysely'
import { withOrg, type Tx } from '@prayertools/shared/db/scope'
import { CHAMPION_TAG, normalizeEmail, PLATFORM_NEWS_WORDING_VERSION, PURPOSE_CHAMPION_UPDATES, PURPOSE_PLATFORM_NEWS, setConsent, upsertContact, type ConsentCapture } from '@prayertools/shared/crm'
import { accountByEmail, linkContactToAccount } from '@prayertools/shared/accounts'
import { queueGoCrm, ramadanOf } from '@prayertools/shared/go-crm'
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

// Called once the address is verified, so the contact joins the account.
// Also sends the address to the Gospel Ambition CRM's Prayer.Tools News, with
// the campaign it was asked for in.
export async function grantPlatformNews(email: string, name: string | null, capture: Omit<ConsentCapture, 'wording'>, campaign: CampaignRow | null = null): Promise<void> {
  const orgId = await staffOrgId()
  const account = await accountByEmail(useDb(), email)
  await withOrg(useDb(), orgId, async (tx) => {
    const contact = await upsertContact(tx, { email, name, source: 'site signup' })
    await setConsent(tx, contact.channelId, PURPOSE_PLATFORM_NEWS, true, { ...capture, wording: { key: 'consent.platform_news', version: PLATFORM_NEWS_WORDING_VERSION } })
    if (account?.verified) await linkContactToAccount(tx, contact.contactId, account)
    const ramadan = campaign ? ramadanOf(campaign) : null
    await queueGoCrm(tx, {
      kind: 'news',
      email,
      name,
      source: 'p4m_campaign_signup',
      campaignName: campaign?.name ?? null,
      ramadan: !!ramadan,
      ramadanYear: ramadan?.year ?? null
    }, { orgId })
  })
}

// Staff-org channels with News granted: those of contacts linked to the
// account, and the account's own address.
async function newsChannels(tx: Tx, userId: string, email: string | null): Promise<string[]> {
  const rows = await tx
    .selectFrom('crm_channel_consents as c')
    .innerJoin('crm_channels as ch', 'ch.id', 'c.channel_id')
    .select('c.channel_id')
    .distinct()
    .where('c.purpose', '=', PURPOSE_PLATFORM_NEWS)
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

export async function platformNewsGranted(userId: string, email: string | null): Promise<boolean> {
  return (await withOrg(useDb(), await staffOrgId(), tx => newsChannels(tx, userId, email))).length > 0
}

export async function withdrawPlatformNews(userId: string, email: string | null, capture: Omit<ConsentCapture, 'wording'>): Promise<void> {
  await withOrg(useDb(), await staffOrgId(), async (tx) => {
    for (const id of await newsChannels(tx, userId, email)) await setConsent(tx, id, PURPOSE_PLATFORM_NEWS, false, { ...capture, wording: { key: 'consent.platform_news', version: PLATFORM_NEWS_WORDING_VERSION } })
  })
}

// Staff-org email channels of the account's champion contacts (tagged when
// they create a site): contacts linked to the account or holding its address.
async function championChannels(tx: Tx, userId: string, email: string | null): Promise<{ id: string, optedOut: boolean }[]> {
  const normalized = email ? normalizeEmail(email).normalized : null
  const rows = await sql<{ id: string, opted_out: boolean }>`
    SELECT DISTINCT ch.id, EXISTS (
      SELECT 1 FROM crm_channel_consents k
      WHERE k.channel_id = ch.id AND k.purpose = ${PURPOSE_CHAMPION_UPDATES} AND k.status = 'opt_out'
    ) AS opted_out
    FROM records_field_entries t
    JOIN records_entries r ON r.id = t.record_id
    JOIN crm_contact_channels cc ON cc.record_id = r.id
    JOIN crm_channels ch ON ch.id = cc.channel_id
    WHERE t.field_key = 'tags' AND t.normalized_value = ${CHAMPION_TAG}
      AND ch.channel_type = 'email' AND r.closed_at IS NULL
      AND (r.user_id = ${userId} OR ch.normalized_value = ${normalized})
  `.execute(tx)
  return rows.rows.map(r => ({ id: r.id, optedOut: r.opted_out }))
}

// Whether the account gets updates for champions; null when it isn't a champion.
export async function championUpdatesGranted(userId: string, email: string | null): Promise<boolean | null> {
  const channels = await withOrg(useDb(), await staffOrgId(), tx => championChannels(tx, userId, email))
  return channels.length ? channels.some(c => !c.optedOut) : null
}

export async function setChampionUpdates(userId: string, email: string | null, grant: boolean, capture: Omit<ConsentCapture, 'wording'>): Promise<boolean> {
  return await withOrg(useDb(), await staffOrgId(), async (tx) => {
    const channels = await championChannels(tx, userId, email)
    for (const c of channels) await setConsent(tx, c.id, PURPOSE_CHAMPION_UPDATES, grant, { ...capture, wording: { key: 'consent.champion_updates' } })
    return channels.length > 0
  })
}
