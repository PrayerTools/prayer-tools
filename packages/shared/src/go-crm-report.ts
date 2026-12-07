// Changes to the news lists that the Gospel Ambition CRM reports (its manage
// page, Brevo unsubscribes), applied to the staff org's channel for the address.
import { normalizeEmail, setConsent } from './crm'
import { GO_CRM_PURPOSE_LISTS, GO_CRM_SOURCE } from './go-crm'
import type { Tx } from './db/scope'

export interface GoCrmReport {
  email: string
  added: string[]
  removed: string[]
  unsubscribedFromAll: boolean
}

const lists = (v: unknown) => Array.isArray(v) ? v.filter((l): l is string => typeof l === 'string') : []

export function parseGoCrmReport(body: unknown): GoCrmReport | null {
  if (!body || typeof body !== 'object') return null
  const b = body as Record<string, unknown>
  const { normalized, valid } = normalizeEmail(String(b.email ?? ''))
  if (!valid) return null
  return { email: normalized, added: lists(b.added), removed: lists(b.removed), unsubscribedFromAll: b.unsubscribed_from_all === true }
}

// Runs inside the staff org. `at` is when the CRM sent the change: a purpose
// changed in prayer.tools after that keeps its own state, so a late or
// repeated report never undoes a newer choice. Returns the changes made, or
// null when prayer.tools doesn't hold the address.
export async function applyGoCrmReport(tx: Tx, report: GoCrmReport, at: Date): Promise<string[] | null> {
  const channel = await tx.selectFrom('crm_channels').select('id').where('channel_type', '=', 'email').where('normalized_value', '=', report.email).executeTakeFirst()
  if (!channel) return null
  const removed = new Set(report.removed)
  const added = new Set(report.added)
  if (report.unsubscribedFromAll) for (const l of Object.values(GO_CRM_PURPOSE_LISTS)) removed.add(l)
  const capture = { wording: { label: GO_CRM_SOURCE }, surface: 'go_crm', source: GO_CRM_SOURCE }
  const done: string[] = []
  for (const [purpose, list] of Object.entries(GO_CRM_PURPOSE_LISTS)) {
    const grant = removed.has(list) ? false : added.has(list) ? true : null
    if (grant === null) continue
    const current = await tx.selectFrom('crm_channel_consents').select(['granted_at', 'revoked_at']).where('channel_id', '=', channel.id).where('purpose', '=', purpose).executeTakeFirst()
    const last = Math.max(new Date(current?.granted_at ?? 0).getTime(), new Date(current?.revoked_at ?? 0).getTime())
    if (last > at.getTime()) continue
    if (await setConsent(tx, channel.id, purpose, grant, capture)) done.push(`${purpose}:${grant ? 'grant' : 'revoke'}`)
  }
  return done
}
