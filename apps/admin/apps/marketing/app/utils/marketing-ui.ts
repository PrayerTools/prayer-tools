import type { ConditionParam, ListCondition, ListDefinition, ListGroup, ListRule } from '../../lib/types'
import { emailBlock } from '../../lib/blocks'

export interface MarketingLanguage { code: string, label: string, dir: 'ltr' | 'rtl', icon?: string }
export interface MarketingVariable { key: string, label: string }
export interface MarketingDoc { type: 'doc', content?: unknown[] }
export interface MarketingVersion { subject: string, preheader?: string, content: MarketingDoc, texts?: Record<string, unknown> }
export type MarketingVersions = Record<string, MarketingVersion>
export interface MarketingDraft { versions: MarketingVersions, source_language: string, audiences: string[], lists?: ListDefinition[] }
// The steps a draft is written in: subject and audience, the email itself, then preview and send.
export type MarketingStep = 'details' | 'content' | 'review'

export const MARKETING_STATUS: Record<string, { label: string, color: 'neutral' | 'info' | 'primary' | 'warning' | 'success' | 'error' }> = {
  draft: { label: 'Draft', color: 'neutral' },
  scheduled: { label: 'Scheduled', color: 'info' },
  sending: { label: 'Sending', color: 'primary' },
  paused: { label: 'Paused', color: 'warning' },
  sent: { label: 'Sent', color: 'success' },
  cancelled: { label: 'Cancelled', color: 'error' },
  failed: { label: 'Not sent', color: 'error' }
}

export const MARKETING_SKIP_REASONS: Record<string, string> = {
  no_consent: 'Didn\'t opt in',
  suppressed: 'Address bounced or complained',
  cancelled: 'Cancelled before sending',
  no_address: 'No address',
  recipient_check: 'Stopped by the recipient check'
}

export const MARKETING_PAUSE_REASONS: Record<string, string> = {
  manual: 'Paused by a team member.',
  complaint_rate: 'Paused automatically: too many recipients marked this site\'s email as spam this week. It stays paused until the complaint rate drops.',
  unsubscribe_rate: 'Paused automatically: an unusually large share of recipients unsubscribed this week. It stays paused until the unsubscribe rate drops.'
}

export const MARKETING_FAILED_REASONS: Record<string, string> = {
  recipient_check: 'Not sent: its recipients didn\'t match this site\'s people, so Prayer.Tools stopped it. Nobody received it. Contact support.'
}

export function marketingEmptyDoc(): MarketingDoc {
  return { type: 'doc', content: [] }
}

export function marketingEmptyVersion(): MarketingVersion {
  return { subject: '', preheader: '', content: marketingEmptyDoc() }
}

export function marketingErrorMessage(err: unknown): string {
  const e = err as { data?: { statusMessage?: string, message?: string }, statusMessage?: string, message?: string }
  return e?.data?.statusMessage || e?.data?.message || e?.statusMessage || e?.message || 'Something went wrong.'
}

export function marketingDate(d: string | Date | null | undefined): string {
  if (!d) return ''
  return new Date(d).toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' })
}

export function marketingHasText(doc: MarketingDoc | undefined): boolean {
  const walk = (nodes: unknown[] | undefined): boolean => (nodes ?? []).some((n) => {
    const node = n as { type?: string, text?: string, content?: unknown[] }
    return (node.type === 'text' && !!node.text?.trim()) || node.type === 'image' || !!emailBlock(node.type) || walk(node.content)
  })
  return !!doc && walk(doc.content)
}

// ── Lists ───────────────────────────────────────────────────────────────────

// A list condition as the conditions endpoint describes it.
export interface MarketingConditionDef {
  key: string
  label: string
  group: string | null
  params: ConditionParam[]
  returns: 'contacts' | 'accounts'
}

export interface MarketingPurpose { value: string, label: string }

// The rules without conditions still being chosen and without empty groups.
export function marketingPruneRules(group: ListGroup): ListGroup {
  const rules: ListRule[] = []
  for (const r of group.rules) {
    if (r.type === 'condition') {
      if (r.key) rules.push(r)
    } else {
      const g = marketingPruneRules(r)
      if (g.rules.length) rules.push(g)
    }
  }
  return { ...group, rules }
}

export function marketingEmptyList(purpose = ''): ListDefinition {
  return { purpose, rules: { type: 'group', match: 'all', rules: [{ type: 'condition', key: '', params: {} }] } }
}

// A list in one line: "People opted in to News who prayed in Ramadan
// campaigns in 2026 and not (run a site with an active campaign)".
export function marketingDescribeList(def: ListDefinition, defs: MarketingConditionDef[], purposes: MarketingPurpose[]): string {
  const known = new Map(defs.map(d => [d.key, d]))
  const condition = (c: ListCondition): string => {
    const d = known.get(c.key)
    if (!d) return c.key
    return d.label.replace(/\{(\w+)\}/g, (_m, key: string) => {
      const p = d.params.find(x => x.key === key)
      const v = c.params[key]
      const label = (x: unknown) => p?.options?.find(o => o.value === x)?.label ?? String(x ?? '…')
      return Array.isArray(v) ? v.map(label).join(' or ') : label(v)
    })
  }
  const rule = (r: ListRule, top: boolean): string => {
    const text = r.type === 'condition'
      ? condition(r)
      : (top ? (s: string) => s : (s: string) => `(${s})`)(r.rules.map(x => rule(x, false)).join(r.match === 'all' ? ' and ' : ' or '))
    return r.not ? `not ${text}` : text
  }
  const purpose = purposes.find(p => p.value === def.purpose)?.label ?? def.purpose
  const rules = marketingPruneRules(def.rules)
  return rules.rules.length ? `People opted in to ${purpose} who ${rule(rules, true)}` : `People opted in to ${purpose}`
}
