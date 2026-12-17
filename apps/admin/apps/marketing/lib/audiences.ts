// Who an email goes to on one site: the chosen audiences narrow who is
// considered, then consent to the audience's purpose and global suppression
// decide. One recipient per email channel.
import { sql } from 'kysely'
import type { AudienceMember, ListDefinition, MarketingAudience, MarketingHost, MarketingTx } from './types'
import { uuidArray } from './db'
import { listMembers, resolveLists } from './lists'

export interface Candidate extends AudienceMember {
  purpose: string
}

export interface Recipients {
  eligible: Candidate[]
  noConsent: Candidate[]
  suppressed: Candidate[]
}

async function toArray<T>(items: Promise<T[]> | AsyncIterable<T>): Promise<T[]> {
  if (Symbol.asyncIterator in (items as object)) {
    const out: T[] = []
    for await (const item of items as AsyncIterable<T>) out.push(item)
    return out
  }
  return await (items as Promise<T[]>)
}

export async function defaultConsentedAmong(tx: MarketingTx, channelIds: string[], purpose: string): Promise<Set<string>> {
  const out = new Set<string>()
  for (let i = 0; i < channelIds.length; i += 5000) {
    const rows = await tx
      .selectFrom('crm_channel_consents')
      .select('channel_id')
      .where('purpose', '=', purpose)
      .where('status', '=', 'opt_in')
      .where(sql<boolean>`channel_id = any(${uuidArray(channelIds.slice(i, i + 5000))})`)
      .execute()
    for (const r of rows) out.add(r.channel_id)
  }
  return out
}

// Channel ids without an opt-out from `purpose`.
async function defaultNotOptedOut(tx: MarketingTx, channelIds: string[], purpose: string): Promise<Set<string>> {
  const out = new Set(channelIds)
  for (let i = 0; i < channelIds.length; i += 5000) {
    const rows = await tx
      .selectFrom('crm_channel_consents')
      .select('channel_id')
      .where('purpose', '=', purpose)
      .where('status', '=', 'opt_out')
      .where(sql<boolean>`channel_id = any(${uuidArray(channelIds.slice(i, i + 5000))})`)
      .execute()
    for (const r of rows) out.delete(r.channel_id)
  }
  return out
}

// Channel ids that may be emailed for `purpose`.
export async function consentedFor(host: MarketingHost, tx: MarketingTx, channelIds: string[], purpose: string): Promise<Set<string>> {
  if (host.consentedAmong) return await host.consentedAmong(tx, channelIds, purpose)
  if (host.optOutPurposes?.includes(purpose)) return await defaultNotOptedOut(tx, channelIds, purpose)
  return await defaultConsentedAmong(tx, channelIds, purpose)
}

export async function defaultFindChannel(tx: MarketingTx, orgId: string, address: string): Promise<string | null> {
  const row = await tx
    .selectFrom('crm_channels')
    .select('id')
    .where('org_id', '=', orgId)
    .where('channel_type', '=', 'email')
    .where('normalized_value', '=', address.trim().toLowerCase())
    .executeTakeFirst()
  return row?.id ?? null
}

export async function audiencesByKey(host: MarketingHost, tx: MarketingTx, orgId: string): Promise<Map<string, MarketingAudience>> {
  return new Map((await host.listAudiences(tx, orgId)).map(a => [a.key, a]))
}

// Audience keys may name saved lists (`list:<id>`); `lists` are the email's own.
export async function collectRecipients(host: MarketingHost, tx: MarketingTx, orgId: string, audienceKeys: string[], lists: ListDefinition[] = []): Promise<Recipients> {
  const known = await audiencesByKey(host, tx, orgId)
  const byChannel = new Map<string, AudienceMember & { purposes: string[] }>()
  const add = (members: AudienceMember[], purpose: string) => {
    for (const m of members) {
      if (!m.channelId || !m.address) continue
      const seen = byChannel.get(m.channelId)
      if (!seen) {
        byChannel.set(m.channelId, { ...m, purposes: [purpose] })
        continue
      }
      if (!seen.purposes.includes(purpose)) seen.purposes.push(purpose)
      if (m.joinedAt > seen.joinedAt) seen.joinedAt = m.joinedAt
    }
  }
  for (const key of new Set(audienceKeys)) {
    const audience = known.get(key)
    if (audience) add(await toArray(host.resolveAudience(tx, orgId, key)), audience.purpose)
  }
  for (const list of await resolveLists(tx, audienceKeys, lists)) {
    add(await listMembers(host, tx, orgId, list.rules), list.purpose)
  }

  const consented = new Map<string, Set<string>>()
  const purposes = new Set([...byChannel.values()].flatMap(c => c.purposes))
  for (const purpose of purposes) {
    const ids = [...byChannel.values()].filter(c => c.purposes.includes(purpose)).map(c => c.channelId)
    consented.set(purpose, await consentedFor(host, tx, ids, purpose))
  }

  const out: Recipients = { eligible: [], noConsent: [], suppressed: [] }
  for (const { purposes: ps, ...m } of byChannel.values()) {
    const purpose = ps.find(p => consented.get(p)?.has(m.channelId))
    if (purpose) out.eligible.push({ ...m, purpose })
    else out.noConsent.push({ ...m, purpose: ps[0]! })
  }
  const suppressed = await host.suppressedAmong(tx, orgId, out.eligible.map(c => c.address.trim().toLowerCase()))
  if (suppressed.size) {
    out.suppressed = out.eligible.filter(c => suppressed.has(c.address.trim().toLowerCase()))
    out.eligible = out.eligible.filter(c => !suppressed.has(c.address.trim().toLowerCase()))
  }
  return out
}

// Recipients per language code.
function languageCounts(recipients: { language: string }[]): Record<string, number> {
  const out: Record<string, number> = {}
  for (const r of recipients) out[r.language] = (out[r.language] ?? 0) + 1
  return out
}

// Eligible recipient counts per audience of the site, plus the combined count
// and its languages for a selection (people in several audiences count once).
// The selection may name saved lists and add the email's own `lists`.
export async function audienceCounts(host: MarketingHost, tx: MarketingTx, orgId: string, selected: string[] = [], lists: ListDefinition[] = []) {
  const audiences = await host.listAudiences(tx, orgId)
  const rows = []
  for (const a of audiences) {
    const r = await collectRecipients(host, tx, orgId, [a.key])
    rows.push({ ...a, count: r.eligible.length, notConsented: r.noConsent.length })
  }
  const eligible = selected.length || lists.length ? (await collectRecipients(host, tx, orgId, selected, lists)).eligible : []
  return { audiences: rows, combined: eligible.length, languages: languageCounts(eligible) }
}

// The org's saved lists, each with its count of eligible recipients.
export async function savedListCounts(host: MarketingHost, tx: MarketingTx, orgId: string) {
  const lists = await tx.selectFrom('marketing_list').select(['id', 'name', 'purpose', 'rules']).orderBy('name').execute()
  const out = []
  for (const l of lists) {
    const r = await collectRecipients(host, tx, orgId, [`list:${l.id}`])
    out.push({ key: `list:${l.id}`, id: l.id, name: l.name, purpose: l.purpose, rules: l.rules, count: r.eligible.length, notConsented: r.noConsent.length })
  }
  return out
}
