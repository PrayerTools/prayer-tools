// The public directory: what a listing shows, and what operators review it by.
import { sql } from 'kysely'
import type { CampaignBranding, DirectoryStatus, EndMode, Goal, StartMode } from './db/schema'
import type { Db, Tx } from './db/scope'
import type { SitePlaceWording } from './place'
import type { CampaignRow } from './subscriptions'
import { loadCampaigns, normalizeCampaign } from './campaigns'
import { campaignDescription } from './i18n/landing'
import { contentLengthSql, placeholderVars } from './content'
import { jsonb } from './db/json'
import { ramadanListing } from './ramadan'
import { entryDate } from './schedule'
import { campaignEndDate, campaignLength, campaignStatus, campaignType, goalTarget, pickCurrentCampaign, type CampaignStatus, type CampaignType } from './setup'
import { siteSettings, siteUrlFor } from './site'
import { peopleCount } from './stats'

// The entry's description and image, from the site's current campaign.
export function directoryCampaignFields(
  campaign: { name: string, description?: unknown, landing?: unknown, template_key?: string | null, branding?: unknown, place_name?: string | null, place_wording?: unknown, people_group?: string | null } | null | undefined,
  language: string,
  siteName: string
): { description: string | null, image_url: string | null } {
  const vars = campaign ? placeholderVars({ siteName, campaignName: campaign.name, lang: language, place: campaign.place_name, placeWording: campaign.place_wording as SitePlaceWording | null, peopleGroup: campaign.people_group }) : undefined
  return {
    description: campaign ? campaignDescription(campaign as Parameters<typeof campaignDescription>[0], language, language, vars).slice(0, 500) || null : null,
    image_url: (campaign?.branding as CampaignBranding | null | undefined)?.image_url ?? null
  }
}

// Copies the site's campaign details onto its directory entry, which the public
// directory and the Ramadan page read. Runs inside the site's org; false when
// the site has no listed or requested entry.
export async function refreshDirectoryEntry(tx: Tx, orgId: string, now: Date = new Date()): Promise<boolean> {
  const entry = await tx.selectFrom('pt_directory_entry').select(['status', 'name', 'slug']).where('org_id', '=', orgId).where('status', 'in', ['listed', 'requested']).executeTakeFirst()
  if (!entry) return false
  const campaigns = await loadCampaigns(tx)
  const current = pickCurrentCampaign(campaigns, now)
  const people = current ? await peopleCount(tx, current.campaign, now) : 0
  const site = await tx.selectFrom('pt_site').select(['default_language', 'settings']).executeTakeFirst()
  const minutes = siteSettings(site?.settings as Record<string, unknown> | undefined).default_duration_min
  const ramadan = await ramadanListing(tx, campaigns, await siteUrlFor(tx, orgId, entry.slug), minutes, now)
  await tx
    .updateTable('pt_directory_entry')
    .set({
      people_count: people,
      campaign_name: current?.campaign.name ?? null,
      campaign_starts_on: current?.campaign.start_date ?? null,
      ramadan: ramadan ? jsonb(ramadan) : null,
      ...directoryCampaignFields(current?.campaign, site?.default_language ?? 'en', entry.name),
      updated_at: now
    })
    .where('org_id', '=', orgId)
    .execute()
  return true
}

export interface DirectoryReviewCampaign {
  name: string
  status: CampaignStatus
  start_mode: StartMode
  start_date: string | null
  end_mode: EndMode
  end_date: string | null
  template_key: string | null
  type: CampaignType
  goal: Goal
  goal_target: number | null
  people: number
  // Published prayer content: how many entries, and the date of the last one the
  // campaign shows. Null when each person starts on their own.
  content_entries: number
  content_until: string | null
}

export interface DirectoryReviewEntry {
  org_id: string
  slug: string
  name: string
  description: string | null
  status: DirectoryStatus
  requested_at: Date | null
  // When the site's team last changed the site, a campaign or its prayer content.
  last_edited_at: Date | null
  // Hidden by an operator until the team's next edit or a new request.
  hidden: boolean
  // Was hidden, and the team has edited since.
  edited_since_hidden: boolean
  languages: string[]
  // The site's current campaign, or null when none is published.
  campaign: DirectoryReviewCampaign | null
  // Waiting for review and not hidden, on a published site whose campaign has
  // prayer content and is either upcoming or active with people signed up.
  ready: boolean
}

// When each site's team last edited it. Leaves out changes nobody on the team
// made: sign-ups, campaigns reaching their end date, and new versions of
// platform libraries.
async function lastEdits(db: Db): Promise<Map<string, Date>> {
  const res = await sql<{ org_id: string, at: Date | string }>`
    SELECT org_id::text AS org_id, max(at) AS at FROM (
      SELECT org_id, updated_at AS at FROM pt_site
      UNION ALL SELECT org_id, updated_at FROM pt_campaign WHERE ended_at IS NULL OR updated_at > ended_at
      UNION ALL SELECT org_id, max(updated_at) FROM pt_site_entry GROUP BY org_id
      UNION ALL SELECT org_id, created_at FROM pt_site_library
      UNION ALL SELECT sl.org_id, l.published_at FROM pt_site_library sl JOIN pt_library l ON l.id = sl.library_id
        WHERE l.owner_user_id IS NOT NULL AND sl.frozen_version IS NULL
    ) edits WHERE org_id IN (SELECT org_id FROM pt_directory_entry) GROUP BY org_id
  `.execute(db)
  return new Map(res.rows.filter(r => r.at).map(r => [r.org_id, new Date(r.at)]))
}

// Hides a site from review, unlisted, until its team edits it or asks again.
export async function hideDirectoryEntry(tx: Tx, orgId: string, userId: string | null, now: Date = new Date()): Promise<void> {
  await tx.updateTable('pt_directory_entry').set({ status: 'requested', reviewed_by: userId, reviewed_at: now, updated_at: now }).where('org_id', '=', orgId).execute()
}

// Every directory entry with its site's current campaign, newest request
// first. Reads across sites, so `db` must bypass RLS.
export async function directoryReview(db: Db, now: Date = new Date()): Promise<DirectoryReviewEntry[]> {
  const entries = await db.selectFrom('pt_directory_entry as e').innerJoin('pt_site as s', 's.org_id', 'e.org_id')
    .select(['e.org_id', 'e.slug', 'e.name', 'e.description', 'e.status', 'e.requested_at', 'e.reviewed_at', 's.languages', 's.status as site_status'])
    .orderBy('e.requested_at', 'desc').orderBy('e.name').execute()
  if (!entries.length) return []
  const rows = await db.selectFrom('pt_campaign').selectAll()
    .where('org_id', 'in', entries.map(e => e.org_id)).where('published_at', 'is not', null).execute()
  const campaigns = rows.map(normalizeCampaign) as CampaignRow[]
  const current = new Map(entries.map(e => [e.org_id, pickCurrentCampaign(campaigns.filter(c => c.org_id === e.org_id), now)?.campaign ?? null]))
  const ids = [...current.values()].flatMap(c => c ? [c.id] : [])
  const content = ids.length
    ? await db.selectFrom('pt_campaign as k').select(['k.id', contentLengthSql(sql.ref('k.id'), { drafts: false }).as('entries')]).where('k.id', 'in', ids).execute()
    : []
  const edits = await lastEdits(db)
  const contentEntries = new Map(content.map(r => [r.id, Number(r.entries)]))

  return await Promise.all(entries.map(async ({ site_status, reviewed_at, ...entry }) => {
    const edited = edits.get(entry.org_id) ?? null
    const wasHidden = entry.status === 'requested' && !!reviewed_at && !(entry.requested_at && entry.requested_at > reviewed_at)
    const editedSince = wasHidden && !!edited && edited > reviewed_at
    const e = { ...entry, last_edited_at: edited, hidden: wasHidden && !editedSince, edited_since_hidden: editedSince }
    const c = current.get(e.org_id)
    if (!c) return { ...e, campaign: null, ready: false }
    const n = contentEntries.get(c.id) ?? 0
    const last = Math.min(n, campaignLength(c) ?? n)
    const campaign: DirectoryReviewCampaign = {
      name: c.name,
      status: campaignStatus(c, now),
      start_mode: c.start_mode,
      start_date: c.start_date,
      end_mode: c.end_mode,
      end_date: campaignEndDate(c),
      template_key: c.template_key,
      type: campaignType(c),
      goal: c.goal,
      goal_target: goalTarget(c),
      people: await peopleCount(db as Tx, c, now),
      content_entries: n,
      content_until: last > 0 && c.start_mode === 'date' && c.start_date ? entryDate(c.start_date, c.cadence, last) : null
    }
    return {
      ...e,
      campaign,
      ready: e.status === 'requested' && !e.hidden && site_status === 'published' && n > 0 && (campaign.status === 'upcoming' || (campaign.status === 'active' && campaign.people > 0))
    }
  }))
}
