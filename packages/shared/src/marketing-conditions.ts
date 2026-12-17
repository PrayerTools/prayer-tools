// prayer.tools' list conditions for the marketing layer: a campaign site's
// own (its campaigns, prayer and prayer times) and the staff org's, which read
// across every site and return account ids only.
import { sql } from 'kysely'
import type { Tx } from './db/scope'
import { readAcrossSites } from './db/cross-site'
import { loadCampaigns } from './campaigns'
import { toIsoDate } from './dates'
import { ramadanOf } from './go-crm'
import { campaignStatus, TEMPLATES } from './setup'

// The shape the marketing layer's MarketingCondition takes.
export interface PtCondition {
  key: string
  label: string
  group?: string
  params: { key: string, label: string, type: 'number' | 'text' | 'date' | 'choice' | 'choices', options?: { label: string, value: string }[], min?: number, max?: number, default?: string | number }[]
  returns: 'contacts' | 'accounts'
  resolve(tx: Tx, orgId: string, params: Record<string, unknown>): Promise<string[]>
}

const TEMPLATE_LABELS: Record<string, string> = {
  generic: 'General',
  ramadan: 'Ramadan',
  disaster_4: 'Disaster response',
  anytime: 'Start anytime'
}

export const PT_STAFF_SLUG = 'staff'

function ids(params: Record<string, unknown>, key: string): string[] {
  const v = params[key]
  return (Array.isArray(v) ? v : v ? [v] : []).map(String).filter(id => /^[0-9a-f-]{36}$/i.test(id))
}

function days(params: Record<string, unknown>): number {
  const n = Number(params.days)
  return Number.isFinite(n) && n > 0 ? Math.min(Math.floor(n), 3650) : 30
}

// ── A campaign site's conditions ────────────────────────────────────────────

export async function siteConditions(tx: Tx, orgId: string): Promise<PtCondition[]> {
  const campaigns = await loadCampaigns(tx, { orgId })
  const options = campaigns.map(c => ({ value: c.id, label: c.name }))
  return [
    {
      key: 'pt.campaigns',
      label: 'have prayer times in {campaigns}',
      group: 'Campaigns',
      params: [{ key: 'campaigns', label: 'Campaigns', type: 'choices', options }],
      returns: 'contacts',
      async resolve(tx, _orgId, params) {
        const chosen = ids(params, 'campaigns')
        if (!chosen.length) return []
        const rows = await tx.selectFrom('pt_commitment as c').innerJoin('pt_subscription as s', 's.id', 'c.subscription_id')
          .select('s.contact_id as id').distinct()
          .where('c.campaign_id', 'in', chosen).where('c.left_at', 'is', null).where('s.contact_id', 'is not', null)
          .execute()
        return rows.map(r => r.id!)
      }
    },
    {
      key: 'pt.prayed_recently',
      label: 'prayed in the last {days} days',
      group: 'Prayer',
      params: [{ key: 'days', label: 'Days', type: 'number', min: 1, max: 3650, default: 30 }],
      returns: 'contacts',
      async resolve(tx, _orgId, params) {
        const since = new Date(Date.now() - days(params) * 86_400_000)
        const rows = await tx.selectFrom('pt_person_total as t').innerJoin('pt_subscription as s', 's.id', 't.subscription_id')
          .select('s.contact_id as id').distinct()
          .where('t.last_prayed_at', '>=', since).where('s.contact_id', 'is not', null)
          .execute()
        return rows.map(r => r.id!)
      }
    },
    {
      key: 'pt.never_prayed',
      label: 'have never prayed',
      group: 'Prayer',
      params: [],
      returns: 'contacts',
      async resolve(tx) {
        const rows = await tx.selectFrom('pt_subscription as s')
          .select('s.contact_id as id')
          .where('s.contact_id', 'is not', null)
          .where(eb => eb.not(eb.exists(eb.selectFrom('pt_person_total as t').select('t.subscription_id').whereRef('t.subscription_id', '=', 's.id').where('t.prayers', '>', 0))))
          .execute()
        return rows.map(r => r.id!)
      }
    },
    {
      key: 'pt.active_commitment',
      label: 'have prayer times now',
      group: 'Prayer',
      params: [],
      returns: 'contacts',
      async resolve(tx) {
        const rows = await tx.selectFrom('pt_commitment as c').innerJoin('pt_subscription as s', 's.id', 'c.subscription_id')
          .select('s.contact_id as id').distinct()
          .where('c.left_at', 'is', null).where('c.paused', '=', false).where('s.contact_id', 'is not', null)
          .where(eb => eb.or([eb('c.ends_on', 'is', null), eb('c.ends_on', '>=', sql<string>`current_date`)]))
          .execute()
        return rows.map(r => r.id!)
      }
    }
  ]
}

// ── The staff org's cross-site conditions ───────────────────────────────────

interface CampaignRule { template: string, year: number | null }

function campaignRuleParams() {
  return [
    { key: 'template', label: 'Kind of campaign', type: 'choice' as const, options: TEMPLATES.map(t => ({ value: t.key, label: TEMPLATE_LABELS[t.key] ?? t.key })) },
    { key: 'year', label: 'Year', type: 'number' as const, min: 2020, max: 2100, default: new Date().getUTCFullYear() }
  ]
}

function campaignRule(params: Record<string, unknown>): CampaignRule | null {
  const template = String(params.template ?? '')
  if (!TEMPLATES.some(t => t.key === template)) return null
  const year = Number(params.year)
  return { template, year: Number.isFinite(year) ? year : null }
}

// Ids of every site's campaigns made from the rule's template in its year
// (a Ramadan campaign's year is its Ramadan's).
async function matchingCampaigns(trx: Tx, rule: CampaignRule): Promise<string[]> {
  const rows = await trx.selectFrom('pt_campaign').select(['id', 'template_key', 'start_date', 'end_date']).where('template_key', '=', rule.template).execute()
  return rows.filter((c) => {
    if (rule.year === null) return true
    const start = toIsoDate(c.start_date)
    const year = rule.template === 'ramadan'
      ? ramadanOf({ template_key: c.template_key, start_date: start, end_date: toIsoDate(c.end_date) })?.year ?? null
      : start ? Number(start.slice(0, 4)) : null
    return year === rule.year
  }).map(c => c.id)
}

export async function staffConditions(tx: Tx, orgId: string): Promise<PtCondition[]> {
  const org = await tx.selectFrom('orgs').select('slug').where('id', '=', orgId).executeTakeFirst()
  if (org?.slug !== PT_STAFF_SLUG) return []
  return [
    {
      key: 'pt.champion_running',
      label: 'run a site with an active or upcoming campaign',
      group: 'Across all sites',
      params: [],
      returns: 'accounts',
      async resolve() {
        return await readAcrossSites(async (trx) => {
          const campaigns = await trx.selectFrom('pt_campaign').select(['org_id', 'start_date', 'end_date', 'end_mode', 'start_mode', 'length_days', 'cadence', 'timezone', 'ended_at']).where('published_at', 'is not', null).where('ended_at', 'is', null).execute()
          const now = new Date()
          const orgIds = [...new Set(campaigns.filter(c => campaignStatus({ ...c, start_date: toIsoDate(c.start_date), end_date: toIsoDate(c.end_date) }, now) !== 'ended').map(c => c.org_id))]
          if (!orgIds.length) return []
          const rows = await sql<{ id: string }>`
            SELECT DISTINCT user_id AS id FROM memberships m JOIN pt_site s ON s.org_id = m.org_id
            WHERE m.org_id = ANY(${`{${orgIds.join(',')}}`}::uuid[]) AND 'admin' = ANY(m.roles) AND s.archived_at IS NULL
          `.execute(trx)
          return rows.rows.map(r => r.id)
        })
      }
    },
    {
      key: 'pt.prayed_in',
      label: 'prayed in {template} campaigns in {year}',
      group: 'Across all sites',
      params: campaignRuleParams(),
      returns: 'accounts',
      async resolve(_tx, _orgId, params) {
        const rule = campaignRule(params)
        if (!rule) return []
        return await readAcrossSites(async (trx) => {
          const campaignIds = await matchingCampaigns(trx as never, rule)
          if (!campaignIds.length) return []
          const rows = await trx.selectFrom('pt_person_total as t').innerJoin('pt_subscription as s', 's.id', 't.subscription_id')
            .select('s.user_id as id').distinct()
            .where('t.campaign_id', 'in', campaignIds).where('t.prayers', '>', 0).where('s.user_id', 'is not', null)
            .execute()
          return rows.map(r => r.id!)
        })
      }
    },
    {
      key: 'pt.signed_up_in',
      label: 'signed up to pray in {template} campaigns in {year}',
      group: 'Across all sites',
      params: campaignRuleParams(),
      returns: 'accounts',
      async resolve(_tx, _orgId, params) {
        const rule = campaignRule(params)
        if (!rule) return []
        return await readAcrossSites(async (trx) => {
          const campaignIds = await matchingCampaigns(trx as never, rule)
          if (!campaignIds.length) return []
          const rows = await trx.selectFrom('pt_commitment as c').innerJoin('pt_subscription as s', 's.id', 'c.subscription_id')
            .select('s.user_id as id').distinct()
            .where('c.campaign_id', 'in', campaignIds).where('s.user_id', 'is not', null)
            .execute()
          return rows.map(r => r.id!)
        })
      }
    }
  ]
}

// ── Recipients for a site's matched contacts ────────────────────────────────

function firstNameOf(name: string | null, address: string): string | null {
  const n = (name ?? '').trim()
  if (!n || n === address.split('@')[0] || n === 'Anonymized') return null
  return n.split(/\s+/)[0]!.slice(0, 60)
}

// Each contact's verified addresses, in the language of their subscription on
// the site, else the site's default language.
export async function siteContactMembers(tx: Tx, contactIds: string[], defaultLanguage: string) {
  const out: { contactId: string, channelId: string, address: string, language: string, joinedAt: Date, firstName: string | null }[] = []
  for (let i = 0; i < contactIds.length; i += 5000) {
    const rows = await tx.selectFrom('records_entries as r')
      .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'r.id')
      .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
      .leftJoin('pt_subscription as s', join => join.onRef('s.contact_id', '=', 'r.id').on('s.anonymized_at', 'is', null))
      .select(['r.id as contactId', 'ch.id as channelId', 'ch.normalized_value as address', 's.language as language', 's.created_at as subCreated', 'r.created_at as created', 'r.name as name'])
      .where('ch.channel_type', '=', 'email').where('ch.verified', '=', true)
      .where(sql<boolean>`r.id = ANY(${`{${contactIds.slice(i, i + 5000).join(',')}}`}::uuid[])`)
      .execute()
    const seen = new Set<string>()
    for (const r of rows) {
      if (seen.has(r.channelId)) continue
      seen.add(r.channelId)
      out.push({ contactId: r.contactId, channelId: r.channelId, address: r.address, language: r.language ?? defaultLanguage, joinedAt: new Date(r.subCreated ?? r.created), firstName: firstNameOf(r.name, r.address) })
    }
  }
  return out
}
