// The marketing layer's data model and the contract a host fills in. Plain
// TypeScript: the admin app, the worker and tests all import it.
import type { ColumnType, Generated, Kysely, Transaction } from 'kysely'

type Timestamp = ColumnType<Date, Date | string | undefined, Date | string>
type NullableTimestamp = ColumnType<Date | null, Date | string | null | undefined, Date | string | null>
type Json<T> = ColumnType<T, T | string, T | string>

// ── Vocabularies (code-owned) ───────────────────────────────────────────────

export const EMAIL_STATUSES = ['draft', 'scheduled', 'sending', 'paused', 'sent', 'cancelled', 'failed'] as const
export type EmailStatus = typeof EMAIL_STATUSES[number]

export const DELIVERY_STATUSES = ['pending', 'sent', 'skipped', 'failed'] as const
export type DeliveryStatus = typeof DELIVERY_STATUSES[number]

export type SkipReason = 'no_consent' | 'suppressed' | 'cancelled' | 'no_address' | 'recipient_check'
export type PauseReason = 'manual' | 'complaint_rate' | 'unsubscribe_rate'
export type AutoPauseReason = Exclude<PauseReason, 'manual'>
// The worker refused the send: more deliveries than the site has email
// addresses, or a delivery to another site's address.
export type FailedReason = 'recipient_check'

// ── Content ─────────────────────────────────────────────────────────────────

export interface TiptapNode {
  type: string
  attrs?: Record<string, unknown>
  content?: TiptapNode[]
  marks?: { type: string, attrs?: Record<string, unknown> }[]
  text?: string
}

export interface TiptapDoc {
  type: 'doc'
  content?: TiptapNode[]
}

// One language version of an email.
export interface EmailVersion {
  subject: string
  preheader?: string
  content: TiptapDoc
  // A builder email's translation: its words by block id (see builder-content).
  texts?: Record<string, TiptapNode[] | string>
}

// The editor an email is written in: one document per language, or the
// drag-and-drop builder with one design and translated words.
export type MarketingEditorKind = 'template' | 'builder'

export type EmailVersions = Record<string, EmailVersion>

// ── Lists ───────────────────────────────────────────────────────────────────

export interface ListCondition {
  type: 'condition'
  key: string
  params: Record<string, unknown>
  not?: boolean
}

export interface ListGroup {
  type: 'group'
  match: 'all' | 'any'
  not?: boolean
  rules: ListRule[]
}

export type ListRule = ListCondition | ListGroup

// Who a list is: the people its rules match, emailed under `purpose`.
export interface ListDefinition {
  purpose: string
  rules: ListGroup
}

// The lists an email used, as they were when it started sending.
export interface ListSnapshot {
  key: string
  name: string | null
  purpose: string
  rules: ListGroup
}

// ── Tables ──────────────────────────────────────────────────────────────────

export interface MarketingEmailTable {
  id: Generated<string>
  org_id: Generated<string>
  parent_id: string | null
  // A multi-site send's chosen sites (empty for a single-site email).
  parent_org_ids: Generated<string[]>
  versions: Json<EmailVersions>
  source_language: string
  audiences: Generated<string[]>
  // 'builder' for an email written in the drag-and-drop builder.
  editor: string | null
  // Lists built for this email alone.
  lists: ColumnType<ListDefinition[], ListDefinition[] | string | undefined, ListDefinition[] | string>
  list_snapshot: Json<ListSnapshot[]> | null
  status: Generated<EmailStatus>
  scheduled_at: NullableTimestamp
  started_at: NullableTimestamp
  finished_at: NullableTimestamp
  paused_reason: string | null
  failed_reason: string | null
  recipients: Generated<number>
  sent: Generated<number>
  skipped: Generated<number>
  failed: Generated<number>
  unsubscribes: Generated<number>
  created_by: string | null
  created_at: Timestamp
  updated_at: Timestamp
}

export interface MarketingDeliveryTable {
  id: Generated<string>
  org_id: Generated<string>
  email_id: string
  contact_id: string | null
  channel_id: string | null
  address: string | null
  first_name: string | null
  language: string
  purpose: string | null
  status: Generated<DeliveryStatus>
  skip_reason: string | null
  error: string | null
  attempts: Generated<number>
  claimed_at: NullableTimestamp
  provider_id: string | null
  sent_at: NullableTimestamp
  created_at: Timestamp
}

export interface MarketingParentTable {
  id: Generated<string>
  owner_user_id: string
  versions: Json<EmailVersions>
  source_language: string
  org_ids: Generated<string[]>
  audiences: Generated<string[]>
  status: Generated<EmailStatus>
  scheduled_at: NullableTimestamp
  resolved_at: NullableTimestamp
  started_at: NullableTimestamp
  finished_at: NullableTimestamp
  people: Generated<number>
  recipients: Generated<number>
  sent: Generated<number>
  skipped: Generated<number>
  failed: Generated<number>
  unsubscribes: Generated<number>
  created_at: Timestamp
  updated_at: Timestamp
}

export interface MarketingParentRecipientTable {
  parent_id: string
  fingerprint: string
  org_id: string
  joined_at: Timestamp
}

export interface MarketingTemplateTable {
  id: Generated<string>
  org_id: Generated<string>
  name: string
  editor: string | null
  versions: Json<EmailVersions>
  source_language: string
  created_by: string | null
  created_at: Generated<Date>
  updated_at: Generated<Date>
}

export interface MarketingListTable {
  id: Generated<string>
  org_id: Generated<string>
  name: string
  purpose: string
  rules: Json<ListGroup>
  created_by: string | null
  created_at: Generated<Date>
  updated_at: Generated<Date>
}

export interface MarketingClickTable {
  id: Generated<string>
  org_id: Generated<string>
  email_id: string
  delivery_id: string
  link_index: number
  url: string
  clicked_at: Generated<Date>
}

export interface MarketingTables {
  marketing_click: MarketingClickTable
  marketing_list: MarketingListTable
  marketing_email: MarketingEmailTable
  marketing_delivery: MarketingDeliveryTable
  marketing_parent: MarketingParentTable
  marketing_parent_recipient: MarketingParentRecipientTable
  marketing_template: MarketingTemplateTable
}

// The CRM and tenancy tables the layer reads directly.
interface CrmChannelConsentsRead {
  id: Generated<string>
  org_id: Generated<string>
  channel_id: string
  purpose: string
  status: 'opt_in' | 'opt_out'
}

interface CrmChannelsRead {
  id: Generated<string>
  org_id: Generated<string>
  channel_type: string
  value: string
  normalized_value: string
  verified: Generated<boolean>
}

interface OrgsRead {
  id: Generated<string>
  slug: string
  name: string
  suspended_at: NullableTimestamp
}

interface UsersRead {
  id: Generated<string>
  display_name: string
}

export interface MarketingDatabase extends MarketingTables {
  crm_channel_consents: CrmChannelConsentsRead
  crm_channels: CrmChannelsRead
  orgs: OrgsRead
  users: UsersRead
}

export type MarketingDb = Kysely<MarketingDatabase>
export type MarketingTx = Transaction<MarketingDatabase>

// ── Host contract ───────────────────────────────────────────────────────────
// Every host method that touches data receives the org-scoped transaction
// (`app.current_org` is set), typed loosely so a host can use its own schema.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export type HostTx = Transaction<any>

export interface MarketingAudience {
  key: string
  label: string
  description?: string
  // CRM consent purpose a recipient must be opted into.
  purpose: string
}

export interface AudienceMember {
  contactId: string | null
  channelId: string
  address: string
  language: string
  joinedAt: Date
  firstName?: string | null
}

export interface ConditionParam {
  key: string
  label: string
  type: 'number' | 'text' | 'date' | 'choice' | 'choices'
  options?: { label: string, value: string }[]
  min?: number
  max?: number
  default?: string | number
}

export interface MarketingCondition {
  key: string
  // Completes "People who …", with `{param}` where a parameter goes, e.g.
  // "prayed in the last {days} days".
  label: string
  group?: string
  params: ConditionParam[]
  // Contact record ids, or user account ids matched to the org's contacts.
  returns: 'contacts' | 'accounts'
  resolve(tx: HostTx, orgId: string, params: Record<string, unknown>): Promise<string[]>
}

// A template the host ships in code; orgs start emails from it or copy it.
export interface MarketingBuiltinTemplate {
  key: string
  name: string
  description?: string
  versions: EmailVersions
  source_language: string
}

export interface MarketingRecipient {
  contactId: string | null
  channelId: string | null
  address: string
  language: string
  firstName?: string | null
}

export interface MarketingLanguage {
  code: string
  label: string
  dir: 'ltr' | 'rtl'
  // Iconify name shown beside the language in pickers.
  icon?: string
}

export interface MarketingSender {
  fromName: string
  fromLocal: string
  replyTo: string | null
}

export interface MarketingVariable {
  key: string
  label: string
}

export interface MarketingCopy {
  title: string
  intro: string
  // Under the audience picker: who is counted and emailed.
  audienceNote: string
}

export interface MarketingMail {
  to: string
  fromName: string
  fromLocal: string
  replyTo: string | null
  subject: string
  html: string
  text: string
  // RFC 8058 one-click endpoint, sent as List-Unsubscribe + List-Unsubscribe-Post.
  unsubscribeUrl: string | null
  // The site sending it.
  orgId: string
  // The delivery row, echoed back on the provider's events for this message.
  ref?: string
}

// `suppressed`: the address is on the suppression list, so nothing was sent.
// Any other outcome throws, with `retryable: false` when a retry can't help.
export type MarketingSendResult = { status: 'sent', id: string | null } | { status: 'suppressed' }

export interface ConsentWithdrawal {
  source: string
  surface: string
  ip?: string | null
  userAgent?: string | null
}

export interface MarketingHost {
  // The personal app (`registerApp({ scope: 'user' })`) whose handlers own a
  // user's templates and multi-site sends.
  personalAppId: string
  // HMAC secret for unsubscribe tokens.
  secret(): string
  // Origin serving the layer's unsubscribe page and endpoint.
  unsubscribeBaseUrl(): string

  listAudiences(tx: HostTx, orgId: string): Promise<MarketingAudience[]>
  // The editor the org writes new emails in (default 'builder').
  editorFor?(tx: HostTx, orgId: string): Promise<MarketingEditorKind>
  // Templates shipped in code for the org, shown above the org's own.
  builtinTemplates?(tx: HostTx, orgId: string): Promise<MarketingBuiltinTemplate[]>
  // The org's own list conditions, beside the layer's.
  conditions?(tx: HostTx, orgId: string): Promise<MarketingCondition[]>
  // Recipients for contacts a list matched: each contact's verified email
  // addresses in the language the host would mail them in.
  contactMembers?(tx: HostTx, orgId: string, contactIds: string[]): Promise<AudienceMember[]>
  resolveAudience(tx: HostTx, orgId: string, key: string): Promise<AudienceMember[]> | AsyncIterable<AudienceMember>

  languages(tx: HostTx, orgId: string): Promise<{ languages: MarketingLanguage[], defaultLanguage: string }>
  variableList: MarketingVariable[]
  // The org's placeholders when they differ from `variableList`.
  variableListFor?(tx: HostTx, orgId: string): Promise<MarketingVariable[]>
  // Placeholder values for one recipient (null: a preview or test send).
  variables(tx: HostTx, orgId: string, lang: string, recipient: MarketingRecipient | null): Promise<Record<string, string>>
  renderContent(tx: HostTx, orgId: string, doc: TiptapDoc, opts: { lang: string, vars: Record<string, string> }): Promise<{ html: string, text: string }>
  // Branding and footer around the body.
  // `purpose` is the consent purpose the recipient gets this email under, for
  // the footer's reason line; null when unknown.
  wrap(tx: HostTx, orgId: string, lang: string, body: { html: string, text: string }, opts: { unsubscribeUrl: string | null, test: boolean, purpose?: string | null }): Promise<{ html: string, text: string }>
  sender(tx: HostTx, orgId: string): Promise<MarketingSender>
  // The Email pages' wording for the org; missing parts use the layer's.
  copy?(tx: HostTx, orgId: string): Promise<Partial<MarketingCopy>>
  // Whether the org can be one of the orgs in a send to several orgs (default true).
  multiOrgSends?(tx: HostTx, orgId: string): Promise<boolean>

  // Lowercased addresses the org may not mail.
  suppressedAmong(tx: HostTx, orgId: string, addresses: string[]): Promise<Set<string>>
  // Channel ids opted into `purpose`. Defaults to the CRM consent state.
  consentedAmong?(tx: HostTx, channelIds: string[], purpose: string): Promise<Set<string>>
  // Purposes that reach everyone in the audience unless they opted out,
  // instead of only those who opted in (used when `consentedAmong` is absent).
  optOutPurposes?: string[]
  // The org's email channel for an address, if any.
  findChannel?(tx: HostTx, orgId: string, address: string): Promise<string | null>
  withdrawConsent(tx: HostTx, channelId: string, purpose: string, capture: ConsentWithdrawal): Promise<boolean>
  // What a purpose's emails are called on the unsubscribe page, to follow
  // "will no longer get", e.g. "updates for campaign leaders"; null when unnamed.
  listName?(tx: HostTx, orgId: string, purpose: string): Promise<string | null>

  send(mail: MarketingMail): Promise<MarketingSendResult>

  // The address a link in a sent email's body goes through so its clicks are
  // counted; null (or no hook) leaves links as they are.
  trackLink?(link: { orgId: string, emailId: string, deliveryId: string, index: number, url: string }): string | null

  // Marketing complaints recorded for the org since `since`.
  complaintCount(tx: HostTx, orgId: string, since: Date): Promise<number>
  throttlePerMinute(orgId: string): number
  // Complaint rate that pauses an org's sends; defaults to COMPLAINT_PAUSE_RATE.
  complaintPauseRate?: number
  // Unsubscribe rate that pauses an org's sends; defaults to UNSUBSCRIBE_PAUSE_RATE.
  unsubscribePauseRate?: number
  // Why the org may not send right now (shown to its team), or null. A blocked
  // org's scheduled emails wait and its queued deliveries are held.
  sendingBlocked?(tx: HostTx, orgId: string): Promise<string | null>
  // Called once when the layer pauses an org's sending emails on its own.
  onAutoPause?(tx: HostTx, orgId: string, info: { reason: AutoPauseReason, rate: number, emails: number }): Promise<void>

  // The email body format AI clients write through the MCP tools: `help`
  // describes it, `toDoc` converts it (throwing an Error that says what is
  // wrong) and `fromDoc` reads a body back. Without it the tools take and
  // return Tiptap JSON.
  mcpContent?: {
    help: string
    toDoc(blocks: unknown[]): TiptapDoc
    fromDoc(doc: TiptapDoc): { blocks: unknown[], exact: boolean }
  }
}
