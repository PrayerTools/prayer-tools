// Lists: rules over conditions (the layer's and the host's), combined with
// all/any/not, matching an org's contacts. A list is emailed under one consent
// purpose; consent and suppression are checked on top, as for audiences.
import { sql } from 'kysely'
import type { AudienceMember, HostTx, ListDefinition, ListGroup, ListRule, ListSnapshot, MarketingCondition, MarketingHost, MarketingTx } from './types'
import { uuidArray } from './db'

export const LIST_KEY_PREFIX = 'list:'
export const MAX_LIST_CONDITIONS = 30
export const MAX_LIST_DEPTH = 4

// ── Conditions ──────────────────────────────────────────────────────────────

async function purposeOptions(host: MarketingHost, tx: HostTx, orgId: string) {
  const seen = new Map<string, string>()
  for (const a of await host.listAudiences(tx, orgId)) {
    if (seen.has(a.purpose)) continue
    const name = (host.listName ? await host.listName(tx, orgId, a.purpose) : null) ?? a.purpose
    seen.set(a.purpose, name.charAt(0).toUpperCase() + name.slice(1))
  }
  return [...seen].map(([value, label]) => ({ value, label }))
}

// The consent purposes a list can be sent under: those of the org's audiences.
export async function listPurposes(host: MarketingHost, tx: MarketingTx, orgId: string): Promise<{ value: string, label: string }[]> {
  return await purposeOptions(host, tx, orgId)
}

function text(params: Record<string, unknown>, key: string): string {
  return String(params[key] ?? '').trim()
}

async function layerConditions(host: MarketingHost, tx: HostTx, orgId: string): Promise<MarketingCondition[]> {
  const audiences = await host.listAudiences(tx, orgId)
  const tags: { tag: string }[] = await tx
    .selectFrom('records_field_entries')
    .select('normalized_value as tag')
    .distinct()
    .where('field_key', '=', 'tags')
    .orderBy('normalized_value')
    .limit(500)
    .execute()
  const sentEmails: { id: string, subject: string | null }[] = await tx
    .selectFrom('marketing_email')
    .select(['id', sql<string>`versions -> source_language ->> 'subject'`.as('subject')])
    .where('status', 'in', ['sending', 'paused', 'sent'])
    .orderBy('started_at', 'desc')
    .limit(50)
    .execute()
  const roles: { role: string }[] = (await sql<{ role: string }>`
    SELECT DISTINCT unnest(roles) AS role FROM memberships WHERE org_id = ${orgId} ORDER BY 1
  `.execute(tx)).rows
  return [
    {
      key: 'audience',
      label: 'are in {audience}',
      params: [{ key: 'audience', label: 'Audience', type: 'choice', options: audiences.map(a => ({ value: a.key, label: a.label })) }],
      returns: 'contacts',
      async resolve(tx, orgId, params) {
        const key = text(params, 'audience')
        if (!audiences.some(a => a.key === key)) return []
        const out: string[] = []
        const members = host.resolveAudience(tx, orgId, key)
        if (Symbol.asyncIterator in (members as object)) {
          for await (const m of members as AsyncIterable<AudienceMember>) if (m.contactId) out.push(m.contactId)
        } else {
          for (const m of await (members as Promise<AudienceMember[]>)) if (m.contactId) out.push(m.contactId)
        }
        return out
      }
    },
    {
      key: 'tag',
      label: 'have the tag {tag}',
      params: [{ key: 'tag', label: 'Tag', type: 'choice', options: tags.map(t => ({ value: t.tag, label: t.tag })) }],
      returns: 'contacts',
      async resolve(tx, _orgId, params) {
        const tag = text(params, 'tag').toLowerCase()
        if (!tag) return []
        const rows: { id: string }[] = await tx.selectFrom('records_field_entries').select('record_id as id').where('field_key', '=', 'tags').where('normalized_value', '=', tag).execute()
        return rows.map(r => r.id)
      }
    },
    {
      key: 'purpose',
      label: 'opted in to {purpose}',
      params: [{ key: 'purpose', label: 'Consent', type: 'choice', options: await purposeOptions(host, tx, orgId) }],
      returns: 'contacts',
      async resolve(tx, _orgId, params) {
        const purpose = text(params, 'purpose')
        if (!purpose) return []
        const rows: { id: string }[] = await tx
          .selectFrom('crm_channel_consents as k')
          .innerJoin('crm_contact_channels as cc', 'cc.channel_id', 'k.channel_id')
          .select('cc.record_id as id')
          .where('k.purpose', '=', purpose)
          .where('k.status', '=', 'opt_in')
          .execute()
        return rows.map(r => r.id)
      }
    },
    {
      key: 'role',
      label: 'are members with the role {role}',
      params: [{ key: 'role', label: 'Role', type: 'choice', options: roles.map(r => ({ value: r.role, label: r.role })) }],
      returns: 'accounts',
      async resolve(tx, orgId, params) {
        const role = text(params, 'role')
        if (!role) return []
        const rows = await sql<{ id: string }>`SELECT user_id AS id FROM memberships WHERE org_id = ${orgId} AND ${role} = ANY(roles)`.execute(tx)
        return rows.rows.map(r => r.id)
      }
    },
    {
      key: 'clicked',
      label: 'clicked a link in {email}',
      params: [{ key: 'email', label: 'Email', type: 'choice', options: sentEmails.map(e => ({ value: e.id, label: e.subject || 'Untitled email' })) }],
      returns: 'contacts',
      async resolve(tx, _orgId, params) {
        const email = text(params, 'email')
        if (!/^[0-9a-f-]{36}$/i.test(email)) return []
        const rows: { id: string | null }[] = await tx
          .selectFrom('marketing_click as c')
          .innerJoin('marketing_delivery as d', 'd.id', 'c.delivery_id')
          .select('d.contact_id as id')
          .distinct()
          .where('c.email_id', '=', email)
          .execute()
        return rows.map(r => r.id).filter((id): id is string => !!id)
      }
    },
    {
      key: 'added',
      label: 'were added between {from} and {to}',
      params: [{ key: 'from', label: 'From', type: 'date' }, { key: 'to', label: 'To', type: 'date' }],
      returns: 'contacts',
      async resolve(tx, _orgId, params) {
        const from = text(params, 'from')
        const to = text(params, 'to')
        let q = tx.selectFrom('records_entries').select('id').where('record_type', '=', 'contacts').where('closed_at', 'is', null)
        if (/^\d{4}-\d{2}-\d{2}$/.test(from)) q = q.where('created_at', '>=', new Date(`${from}T00:00:00Z`))
        if (/^\d{4}-\d{2}-\d{2}$/.test(to)) q = q.where('created_at', '<', new Date(new Date(`${to}T00:00:00Z`).getTime() + 86_400_000))
        const rows: { id: string }[] = await q.execute()
        return rows.map(r => r.id)
      }
    }
  ]
}

// The layer's conditions, then the host's for the org.
export async function listConditions(host: MarketingHost, tx: MarketingTx, orgId: string): Promise<MarketingCondition[]> {
  return [...await layerConditions(host, tx, orgId), ...(host.conditions ? await host.conditions(tx, orgId) : [])]
}

// ── Validation ──────────────────────────────────────────────────────────────

export class ListError extends Error {
  statusCode = 400
}

// A well-formed definition using only known conditions and purposes, or throws.
export function parseListDefinition(input: unknown, conditions: MarketingCondition[], purposes: string[]): ListDefinition {
  const raw = input as { purpose?: unknown, rules?: unknown } | null
  if (!raw || typeof raw !== 'object') throw new ListError('A list needs a purpose and rules.')
  const purpose = String(raw.purpose ?? '')
  if (!purposes.includes(purpose)) throw new ListError('Choose what the list is emailed under.')
  const known = new Map(conditions.map(c => [c.key, c]))
  let count = 0
  const rule = (r: unknown, depth: number): ListRule => {
    const v = r as Record<string, unknown> | null
    if (!v || typeof v !== 'object') throw new ListError('A rule is malformed.')
    const not = v.not === true ? { not: true } : {}
    if (v.type === 'group') {
      if (depth >= MAX_LIST_DEPTH) throw new ListError(`Groups can nest ${MAX_LIST_DEPTH} deep at most.`)
      if (!Array.isArray(v.rules)) throw new ListError('A group needs rules.')
      return { type: 'group', match: v.match === 'any' ? 'any' : 'all', ...not, rules: v.rules.map(x => rule(x, depth + 1)) }
    }
    if (v.type !== 'condition') throw new ListError('A rule is malformed.')
    const def = known.get(String(v.key))
    if (!def) throw new ListError(`Unknown condition "${String(v.key)}".`)
    if (++count > MAX_LIST_CONDITIONS) throw new ListError(`A list can have ${MAX_LIST_CONDITIONS} conditions at most.`)
    const given = (v.params && typeof v.params === 'object' ? v.params : {}) as Record<string, unknown>
    const params: Record<string, unknown> = {}
    for (const p of def.params) {
      const value = given[p.key] ?? p.default
      if (value === undefined || value === null || value === '') continue
      if (p.type === 'number') {
        const n = Number(value)
        if (Number.isFinite(n)) params[p.key] = Math.min(p.max ?? n, Math.max(p.min ?? n, n))
      } else if (p.type === 'choices') {
        params[p.key] = (Array.isArray(value) ? value : [value]).map(String).slice(0, 200)
      } else {
        params[p.key] = String(value).slice(0, 200)
      }
    }
    return { type: 'condition', key: def.key, params, ...not }
  }
  const root = rule(raw.rules, 0)
  if (root.type !== 'group') throw new ListError('A list\'s rules start with a group.')
  return { purpose, rules: root }
}

// ── Evaluation ──────────────────────────────────────────────────────────────

// Open contacts with a verified email address: what "not" is taken from.
async function universe(tx: HostTx): Promise<Set<string>> {
  const rows: { id: string }[] = await tx
    .selectFrom('records_entries as r')
    .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'r.id')
    .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
    .select('r.id')
    .distinct()
    .where('r.record_type', '=', 'contacts')
    .where('r.closed_at', 'is', null)
    .where('ch.channel_type', '=', 'email')
    .where('ch.verified', '=', true)
    .execute()
  return new Set(rows.map(r => r.id))
}

async function contactsOfAccounts(tx: HostTx, userIds: string[]): Promise<string[]> {
  const out: string[] = []
  for (let i = 0; i < userIds.length; i += 5000) {
    const rows: { id: string }[] = await tx
      .selectFrom('records_entries')
      .select('id')
      .where('record_type', '=', 'contacts')
      .where('closed_at', 'is', null)
      .where(sql<boolean>`user_id = any(${uuidArray(userIds.slice(i, i + 5000))})`)
      .execute()
    out.push(...rows.map(r => r.id))
  }
  return out
}

// The contact ids a list's rules match; a group without rules matches everyone.
export async function evaluateRules(host: MarketingHost, tx: MarketingTx, orgId: string, rules: ListGroup): Promise<Set<string>> {
  const conditions = new Map((await listConditions(host, tx, orgId)).map(c => [c.key, c]))
  const everyone = await universe(tx)
  const evaluate = async (r: ListRule): Promise<Set<string>> => {
    let set: Set<string>
    if (r.type === 'condition') {
      const def = conditions.get(r.key)
      const ids = def ? await def.resolve(tx, orgId, r.params) : []
      set = new Set((def?.returns === 'accounts' ? await contactsOfAccounts(tx, ids) : ids).filter(id => everyone.has(id)))
    } else if (!r.rules.length) {
      set = new Set(everyone)
    } else {
      const parts = []
      for (const child of r.rules) parts.push(await evaluate(child))
      set = r.match === 'all'
        ? parts.reduce((a, b) => new Set([...a].filter(id => b.has(id))))
        : new Set(parts.flatMap(p => [...p]))
    }
    return r.not ? new Set([...everyone].filter(id => !set.has(id))) : set
  }
  return await evaluate(rules)
}

function firstNameOf(name: string | null, address: string): string | null {
  const n = (name ?? '').trim()
  if (!n || n === address.split('@')[0]) return null
  return n.split(/\s+/)[0]!.slice(0, 60)
}

// Verified email addresses of the contacts, in `language`.
export async function defaultContactMembers(tx: HostTx, contactIds: string[], language: string): Promise<AudienceMember[]> {
  const out: AudienceMember[] = []
  for (let i = 0; i < contactIds.length; i += 5000) {
    const rows: { contactId: string, channelId: string, address: string, name: string | null, created: Date }[] = await tx
      .selectFrom('records_entries as r')
      .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'r.id')
      .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
      .select(['r.id as contactId', 'ch.id as channelId', 'ch.normalized_value as address', 'r.name as name', 'r.created_at as created'])
      .where('ch.channel_type', '=', 'email')
      .where('ch.verified', '=', true)
      .where(sql<boolean>`r.id = any(${uuidArray(contactIds.slice(i, i + 5000))})`)
      .execute()
    out.push(...rows.map(r => ({ contactId: r.contactId, channelId: r.channelId, address: r.address, language, joinedAt: new Date(r.created), firstName: firstNameOf(r.name, r.address) })))
  }
  return out
}

export async function listMembers(host: MarketingHost, tx: MarketingTx, orgId: string, rules: ListGroup): Promise<AudienceMember[]> {
  const ids = [...await evaluateRules(host, tx, orgId, rules)]
  if (!ids.length) return []
  if (host.contactMembers) return await host.contactMembers(tx, orgId, ids)
  return await defaultContactMembers(tx, ids, (await host.languages(tx, orgId)).defaultLanguage)
}

// ── Saved lists and snapshots ───────────────────────────────────────────────

// The lists an email's audience keys and own lists stand for, as they are now.
export async function resolveLists(tx: MarketingTx, audienceKeys: string[], inline: ListDefinition[]): Promise<ListSnapshot[]> {
  const ids = audienceKeys.filter(k => k.startsWith(LIST_KEY_PREFIX)).map(k => k.slice(LIST_KEY_PREFIX.length)).filter(id => /^[0-9a-f-]{36}$/i.test(id))
  const saved = ids.length
    ? await tx.selectFrom('marketing_list').select(['id', 'name', 'purpose', 'rules']).where('id', 'in', ids).execute()
    : []
  return [
    ...saved.map(l => ({ key: `${LIST_KEY_PREFIX}${l.id}`, name: l.name, purpose: l.purpose, rules: l.rules as ListGroup })),
    ...inline.map((l, i) => ({ key: `inline:${i}`, name: null, purpose: l.purpose, rules: l.rules }))
  ]
}
