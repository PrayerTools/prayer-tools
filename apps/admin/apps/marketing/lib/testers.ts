// Who an org's test emails may go to: its members with a verified address and
// its open contacts tagged TESTER_TAG. Tests go to nobody else.
import type { HostTx } from './types'

export const TESTER_TAG = 'tester'
export const MAX_TEST_RECIPIENTS = 20

export interface Tester {
  // `user:<id>` for a member, `contact:<id>` for a tagged contact.
  id: string
  name: string
  address: string
  self: boolean
}

export async function orgTesters(tx: HostTx, orgId: string, selfUserId: string): Promise<Tester[]> {
  const members: { id: string, name: string, email: string }[] = await tx
    .selectFrom('memberships as m')
    .innerJoin('users as u', 'u.id', 'm.user_id')
    .select(['u.id as id', 'u.display_name as name', 'u.email as email'])
    .where('m.org_id', '=', orgId)
    .where('u.verified', '=', true)
    .where('u.email', 'is not', null)
    .where('u.email', '<>', '')
    .execute()
  const contacts: { id: string, name: string | null, address: string }[] = await tx
    .selectFrom('records_field_entries as t')
    .innerJoin('records_entries as r', 'r.id', 't.record_id')
    .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'r.id')
    .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
    .select(['r.id as id', 'r.name as name', 'ch.normalized_value as address'])
    .where('t.field_key', '=', 'tags')
    .where('t.normalized_value', '=', TESTER_TAG)
    .where('r.record_type', '=', 'contacts')
    .where('r.closed_at', 'is', null)
    .where('ch.channel_type', '=', 'email')
    .where('ch.verified', '=', true)
    .execute()
  const byAddress = new Map<string, Tester>()
  for (const m of members) {
    const address = m.email.trim().toLowerCase()
    byAddress.set(address, { id: `user:${m.id}`, name: m.name || address, address, self: m.id === selfUserId })
  }
  for (const c of contacts) {
    const address = c.address.trim().toLowerCase()
    if (!byAddress.has(address)) byAddress.set(address, { id: `contact:${c.id}`, name: c.name || address, address, self: false })
  }
  return [...byAddress.values()].sort((a, b) => Number(b.self) - Number(a.self) || a.name.localeCompare(b.name))
}

// The testers asked for, or the signed-in member alone when none are named.
// Throws when a name isn't one of the org's testers or too many are asked for.
export function pickTesters(testers: Tester[], requested: unknown): Tester[] {
  if (requested === undefined || requested === null) {
    const self = testers.find(t => t.self)
    return self ? [self] : []
  }
  if (!Array.isArray(requested)) throw Object.assign(new Error('to must be a list of testers.'), { statusCode: 400 })
  const ids = [...new Set(requested.map(String))]
  if (ids.length > MAX_TEST_RECIPIENTS) throw Object.assign(new Error(`A test can go to ${MAX_TEST_RECIPIENTS} testers at most.`), { statusCode: 400 })
  const byId = new Map(testers.map(t => [t.id, t]))
  const unknown = ids.filter(id => !byId.has(id))
  if (unknown.length) throw Object.assign(new Error('Tests go only to the team and to contacts tagged "tester".'), { statusCode: 403 })
  return ids.map(id => byId.get(id)!)
}
