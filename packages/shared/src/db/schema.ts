// Kysely table types for prayer.tools' own tables (`pt_*`), plus the subset of
// Nuxtinator layer tables (core, tenancy, CRM, inbox) the public server and
// worker read and write. The admin app gets the layer tables from the layers
// themselves and merges only `PtTables` into its schema.
import type { ColumnType, Generated } from 'kysely'
import type { SitePlaceWording } from '../place'
import type { RamadanListing } from '../ramadan'

type Timestamp = ColumnType<Date, Date | string | undefined, Date | string>
type NullableTimestamp = ColumnType<Date | null, Date | string | null | undefined, Date | string | null>
type DateOnly = ColumnType<string, string, string>
type NullableDateOnly = ColumnType<string | null, string | null | undefined, string | null>
type Json<T> = ColumnType<T, T | string, T | string>
type JsonDefault<T> = ColumnType<T, T | string | undefined, T | string>

// ── Vocabularies (code-owned; labels live in i18n) ─────────────────────────

export type SiteStatus = 'draft' | 'published' | 'archived'
export type StartMode = 'date' | 'join'
export type EndMode = 'date' | 'none' | 'days'
export type Goal = 'people' | 'prayer_time' | 'coverage'
export type Cadence = 'daily' | 'weekly' | 'monthly'
// Stored only for side campaigns; NULL is the site's main campaign.
export type CampaignKind = 'side'
export type SubscriptionStatus = 'active' | 'inactive' | 'completed' | 'unsubscribed'
// Who set a subscription to unsubscribed.
export type UnsubscribedBy = 'person' | 'staff'
export type CommitmentKind = 'recurring' | 'dates'
export type Frequency = 'daily' | 'weekly' | 'monthly'
export type DomainStatus = 'pending' | 'active' | 'failing'
export type DirectoryStatus = 'requested' | 'listed' | 'unlisted'
export type JobStatus = 'pending' | 'processing' | 'completed' | 'failed'
export type CheckinKind = 'checkin' | 'reminder' | 'manual'
export type CheckinResponse = 'yes' | 'sometimes' | 'no'
export type SessionSource = 'porch' | 'manage' | 'app' | 'email'
export type SignupFieldKind = 'text' | 'select' | 'checkbox'
export type LibraryVisibility = 'private' | 'published'
export type ShareStatus = 'requested' | 'approved' | 'rejected'
export type ShareRole = 'viewer' | 'editor'
// How the logo and name sit in an email's header.
export type EmailBanner = 'logo_and_name' | 'logo_beside_name' | 'logo_only' | 'name_only'

// Text a champion writes in one language and translates into the site's
// other languages. `stale` lists languages whose value predates the latest
// edit of the source language.
export interface TranslatableText {
  source: string
  values: Record<string, string>
  stale?: string[]
}

export interface TiptapDoc {
  type: 'doc'
  content?: TiptapNode[]
}

export interface TiptapNode {
  type: string
  attrs?: Record<string, unknown>
  content?: TiptapNode[]
  marks?: { type: string, attrs?: Record<string, unknown> }[]
  text?: string
}

// ── Global tables ──────────────────────────────────────────────────────────

// A phone removed because its account was deleted (pt_T049).
export interface PtRemovedDeviceTable {
  credential_hash: string
  removed_at: Timestamp
}

export interface PtUserDeviceTable {
  id: Generated<string>
  user_id: string
  credential_hash: string
  platform: string | null
  app_version: string | null
  push_id: string | null
  // The phone's app-wide notifications switch: off, no pushes go to it.
  notifications: Generated<boolean>
  timezone: string | null
  language: string | null
  created_at: Timestamp
  last_seen_at: Timestamp
  // When the phone last signed in to its account (null while anonymous).
  signed_in_at: NullableTimestamp
}

export type AuthCodePurpose = 'sign_in' | 'handoff' | 'email_change' | 'email_undo' | 'identity_link' | 'feedback' | 'app_email'

export interface PtAuthCodeTable {
  id: Generated<string>
  // Null once the account was deleted: the code never works again, and
  // stays until the retention sweep so per-address limits still count it.
  user_id: string | null
  purpose: AuthCodePurpose
  code_hash: string
  // handoff: the host the code may be redeemed on.
  host: string | null
  // email_change: the new address; email_undo: the address to go back to;
  // identity_link, app_email: the address the link or code was mailed to.
  email: string | null
  // identity_link: the Google / Apple identity the code links to the account.
  provider: string | null
  subject: string | null
  return_to: string | null
  // app_email: how many wrong codes were tried.
  attempts: Generated<number>
  // handoff: when the person signed in, carried to the session it starts.
  authenticated_at: NullableTimestamp
  expires_at: Timestamp
  used_at: NullableTimestamp
  created_at: Timestamp
}

export interface PtAccountSessionTable {
  id: Generated<string>
  user_id: string
  // The only host the session's cookie is accepted on, or `.<domain>` for
  // the platform host and sites sharing one cookie.
  host: string
  token_hash: string
  created_at: Generated<Date>
  last_used_at: Generated<Date>
  expires_at: Timestamp
  user_agent: string | null
  ip: string | null
}

export interface PtJobTable {
  id: Generated<string>
  type: string
  org_id: string | null
  reference_type: string | null
  reference_id: string | null
  payload: JsonDefault<Record<string, unknown>>
  status: Generated<JobStatus>
  priority: Generated<number>
  scheduled_at: Timestamp
  attempts: Generated<number>
  max_attempts: Generated<number>
  last_attempt_at: NullableTimestamp
  error_message: string | null
  result: Json<Record<string, unknown> | null> | null
  completed_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

export interface PtSiteDomainTable {
  id: Generated<string>
  org_id: string
  hostname: string
  status: Generated<DomainStatus>
  cf_hostname_id: string | null
  verification: JsonDefault<Record<string, unknown>>
  last_checked_at: NullableTimestamp
  activated_at: NullableTimestamp
  failing_since: NullableTimestamp
  alerted_at: NullableTimestamp
  created_at: Timestamp
}

// A site's former hostname; requests to it redirect to the site's address.
export interface PtSiteAliasTable {
  hostname: string
  org_id: string
  created_at: Generated<Date>
}

export interface PtDirectoryEntryTable {
  org_id: string
  slug: string
  name: string
  description: string | null
  languages: Generated<string[]>
  image_url: string | null
  status: DirectoryStatus
  people_count: Generated<number>
  campaign_name: string | null
  campaign_starts_on: NullableDateOnly
  // The site's campaign for the Ramadan being listed.
  ramadan: ColumnType<RamadanListing | null, RamadanListing | string | null | undefined, RamadanListing | string | null>
  requested_at: NullableTimestamp
  reviewed_by: string | null
  reviewed_at: NullableTimestamp
  updated_at: Timestamp
}

export interface PtSiteReportTable {
  id: Generated<string>
  org_id: string
  reason: string
  details: string | null
  source: string | null
  // The account (a phone's anonymous one too) it came from in the app, and the address to reply to.
  user_id: string | null
  reporter_email: string | null
  created_at: Timestamp
  handled_at: NullableTimestamp
  handled_by: string | null
}

export interface PtLibraryTable {
  id: Generated<string>
  owner_user_id: string | null
  // Platform libraries only: names the library in content packs and the CLI.
  key: string | null
  title: string
  description: string | null
  cadence: Cadence
  entry_count: Generated<number>
  languages: Generated<string[]>
  source_language: string
  topics: Generated<string[]>
  template_keys: Generated<string[]>
  // Yearly libraries share a series; the catalog shows its newest edition.
  series: string | null
  edition: string | null
  license: string
  license_note: string | null
  credit: string | null
  visibility: Generated<LibraryVisibility>
  share_status: ShareStatus | null
  share_requested_at: NullableTimestamp
  rights_confirmed: Generated<boolean>
  published_version: Generated<number>
  published_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

export interface PtLibraryEntryTable {
  id: Generated<string>
  library_id: string
  day: number
  language: string
  draft: Json<TiptapDoc>
  published: Json<TiptapDoc | null> | null
  published_version: number | null
  // Hash of the draft a content pack last wrote; a different draft hash means
  // the entry was edited since.
  pushed_hash: string | null
  updated_at: Timestamp
}

export interface PtPersonalAssetTable {
  id: Generated<string>
  owner_user_id: string
  storage_key: string
  url: string
  url_small: string | null
  content_type: string
  width: number | null
  height: number | null
  alt: Json<TranslatableText | null> | null
  credit: string | null
  focal_x: Generated<number>
  focal_y: Generated<number>
  created_at: Timestamp
}

export interface PtPersonalBlockTable {
  id: Generated<string>
  owner_user_id: string
  name: string
  content: Json<TiptapDoc>
  created_at: Timestamp
  updated_at: Timestamp
}

// A champion's own campaign template: a campaign's setup answers (no dates;
// a dated campaign keeps its length in `length_days`), landing page,
// end-of-campaign message, call to action, email text and the libraries it uses.
export interface PtPersonalTemplateTable {
  id: Generated<string>
  owner_user_id: string
  name: string
  template_key: string | null
  setup: JsonDefault<PersonalTemplateSetup>
  landing: JsonDefault<CampaignLanding>
  branding: JsonDefault<CampaignBranding>
  description: Json<TranslatableText | null> | null
  end_message: Json<TranslatableText | null> | null
  cta: JsonDefault<CampaignCta>
  email_text: JsonDefault<CampaignEmailText>
  library_ids: Generated<string[]>
  created_at: Generated<Date>
  updated_at: Generated<Date>
}

export interface PersonalTemplateSetup {
  start_mode?: StartMode
  end_mode?: EndMode
  length_days?: number | null
  goal?: Goal
  cadence?: Cadence
  track_time?: boolean
  goal_target?: number | null
  slot_min?: number | null
}

// A share of one personal library item (core's `createShareTable`): a user,
// or a pending invite that becomes that user when accepted.
export interface PtShareTable {
  id: Generated<string>
  resource_id: string
  grantee_user_id: string | null
  grantee_invite_id: string | null
  role: ShareRole
  granted_by: string | null
  created_at: Generated<Date>
}

export interface PtLegacyKeyTable {
  id: Generated<string>
  org_id: string
  kind: 'manage' | 'fuel' | 'ics'
  key_hash: string
  subscription_id: string | null
  created_at: Timestamp
}

// ── Site-scoped tables (org_id + RLS) ──────────────────────────────────────

// The part of an image kept for one use, as fractions of the image's width and height.
export interface ImageCrop {
  x: number
  y: number
  w: number
  h: number
}

// Site-wide look: shown on every campaign's pages and in emails.
export interface SiteBranding {
  color?: string
  logo_asset_id?: string
  // The cropped logo file; the source image and crop it was made from.
  logo_url?: string
  logo_source_url?: string
  logo_crop?: ImageCrop
}

// A campaign's hero image and link-preview image.
export interface CampaignBranding {
  image_asset_id?: string
  image_url?: string
  image_alt?: TranslatableText
  image_credit?: string
  // When the hero file was cropped: the source image and crop it was made from.
  image_source_url?: string
  image_crop?: ImageCrop
  focal_x?: number
  focal_y?: number
  // false shows the hero image without the brand-color tint.
  tint?: false
  // The cropped 1200 × 630 link-preview file; the source image and crop it was made from.
  share_image_url?: string
  share_image_source_url?: string
  share_image_crop?: ImageCrop
}

export interface SiteEmailIdentity {
  from_name?: string
  from_local?: string
  reply_to?: string
  logo_url?: string
  signature?: TranslatableText
  banner?: EmailBanner
  // The name in the email header, when it differs from the site name.
  header_name?: string
  footer?: TranslatableText
}

export interface LandingCustomSection {
  id: string
  heading: TranslatableText
  body: Record<string, TiptapDoc>
  image_url?: string
  image_alt?: TranslatableText
  video_url?: string
  button_label?: TranslatableText
  button_url?: string
}

export interface CampaignLanding {
  // Shown under the hero heading; the campaign's description is for search and link previews.
  subtitle?: TranslatableText
  why?: Record<string, TiptapDoc>
  about?: Record<string, TiptapDoc>
  // The About page's text about praying together.
  together?: Record<string, TiptapDoc>
  // Standard section keys, `custom:<id>` for one custom section, or `custom` for all of them.
  hidden?: string[]
  // The sections after the top one, as `hidden` names them; absent while the default order applies.
  order?: string[]
  custom?: LandingCustomSection[]
  stories?: boolean
  // A side campaign's chosen stories; absent until it chooses.
  story_ids?: string[]
  // The About page's standard sections the site hid (ABOUT_PAGE_SECTIONS).
  about_hidden?: string[]
}

export interface CampaignShare {
  messages?: TranslatableText
}

// The champion's own words in a campaign's emails; a missing key adds nothing.
export interface CampaignEmailText {
  // A sentence right after the welcome email's greeting.
  tagline?: TranslatableText
  // Shown in the welcome email after the prayer times, per language.
  welcome?: Record<string, TiptapDoc>
  // Shown in every prayer reminder after its main text, per language.
  reminder?: Record<string, TiptapDoc>
}

export interface SiteOnboarding {
  step?: string
  completed?: boolean
}

// The public contact form's extra questions, and who is notified of new
// messages. Without `notify_user_ids` the site's admins are notified.
export interface ContactFormField {
  key: string
  kind: SignupFieldKind
  label: TranslatableText
  options: { key: string, label: TranslatableText }[]
  required: boolean
}

export interface SiteContactForm {
  fields?: ContactFormField[]
  notify_user_ids?: string[]
}

export interface PtSiteTable {
  org_id: string
  status: Generated<SiteStatus>
  languages: Generated<string[]>
  default_language: Generated<string>
  timezone: Generated<string>
  branding: JsonDefault<SiteBranding>
  email_identity: JsonDefault<SiteEmailIdentity>
  settings: JsonDefault<Record<string, unknown>>
  onboarding: JsonDefault<SiteOnboarding>
  contact_form: JsonDefault<SiteContactForm>
  preview_token_hash: string | null
  published_at: NullableTimestamp
  archived_at: NullableTimestamp
  anonymized_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

// The champion's own button, or `mode: 'none'` for no button at all. Empty
// means a side campaign invites its intercessors to the main campaign.
export interface CampaignCta {
  label?: TranslatableText
  url?: string
  mode?: 'none'
}

export interface PtCampaignTable {
  id: Generated<string>
  org_id: Generated<string>
  slug: string
  name: string
  template_key: string | null
  kind: CampaignKind | null
  start_mode: StartMode
  start_date: NullableDateOnly
  end_mode: EndMode
  end_date: NullableDateOnly
  length_days: number | null
  goal: Goal
  cadence: Cadence
  track_time: Generated<boolean>
  goal_target: number | null
  slot_min: number | null
  timezone: string
  place_name: string | null
  // ISO 3166-1 alpha-2 code of the place's country.
  place_country: string | null
  stats_until: NullableTimestamp
  place_wording: JsonDefault<SitePlaceWording>
  people_group: string | null
  latitude: number | null
  longitude: number | null
  end_message: Json<TranslatableText | null> | null
  cta: JsonDefault<CampaignCta>
  landing: JsonDefault<CampaignLanding>
  branding: JsonDefault<CampaignBranding>
  share: JsonDefault<CampaignShare>
  description: Json<TranslatableText | null> | null
  email_text: JsonDefault<CampaignEmailText>
  // The campaign this one was relaunched from.
  relaunch_of: string | null
  // Null while the campaign is a draft being set up.
  published_at: NullableTimestamp
  ended_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

// An image in a site's library, shared by the site's team. An archived image
// is left out of the library; content that uses it keeps working.
export interface PtSiteImageTable {
  id: Generated<string>
  org_id: Generated<string>
  url: string
  url_small: string | null
  storage_key: string | null
  width: number | null
  height: number | null
  alt: Json<TranslatableText | null> | null
  credit: string | null
  added_by: string | null
  created_at: Timestamp
  archived_at: NullableTimestamp
}

export interface PtSiteLibraryTable {
  id: Generated<string>
  org_id: Generated<string>
  library_id: string | null
  title: string
  cadence: Cadence
  frozen_version: number | null
  created_at: Timestamp
}

export interface PtSiteEntryTable {
  id: Generated<string>
  org_id: Generated<string>
  site_library_id: string
  day: number
  language: string
  content: Json<TiptapDoc>
  edited: Generated<boolean>
  stale: Generated<boolean>
  // Shown in the admin only; intercessors see the day as not written yet.
  draft: Generated<boolean>
  updated_at: Timestamp
}

export interface PtCampaignLibraryTable {
  id: Generated<string>
  org_id: Generated<string>
  campaign_id: string
  site_library_id: string
  position: Generated<number>
}

export interface PtSubscriptionTable {
  id: Generated<string>
  org_id: Generated<string>
  contact_id: string | null
  user_id: string | null
  status: Generated<SubscriptionStatus>
  // Whether the subscription's emails go out (once verified). Independent of the app.
  email: Generated<boolean>
  // When the app first pulled the subscription; null if it never has.
  app_synced_at: NullableTimestamp
  language: string
  timezone: string
  verified_at: NullableTimestamp
  verify_token_hash: string | null
  verify_expires_at: NullableTimestamp
  // The normalized address the confirmation link was mailed to.
  verify_email: string | null
  // "News from Prayer.Tools" asked for before the address was verified.
  platform_news_requested_at: NullableTimestamp
  manage_version: Generated<number>
  referral_code: string
  referred_by: string | null
  joined_from: string | null
  last_activity_at: NullableTimestamp
  checkin_cycle_started_at: NullableTimestamp
  unsubscribed_at: NullableTimestamp
  // Set while the status is unsubscribed; null there counts as the person.
  unsubscribed_by: UnsubscribedBy | null
  // The emailed link that restarts reminders the person stopped, and when it was sent.
  restart_token_hash: string | null
  restart_sent_at: NullableTimestamp
  inactive_at: NullableTimestamp
  completed_at: NullableTimestamp
  anonymized_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

export interface PtCommitmentTable {
  id: Generated<string>
  org_id: Generated<string>
  subscription_id: string
  campaign_id: string
  kind: Generated<CommitmentKind>
  frequency: Frequency | null
  days_of_week: Generated<number[]>
  // Monthly rules fall on this day of the month, or when null on the first of
  // the one weekday in `days_of_week`.
  day_of_month: number | null
  time: string
  timezone: string
  duration_min: number | null
  dates: Generated<Date[]>
  starts_on: DateOnly
  ends_on: NullableDateOnly
  paused: Generated<boolean>
  next_reminder_utc: NullableTimestamp
  claimed_at: NullableTimestamp
  entries_done: Generated<number>
  advanced_on: NullableDateOnly
  // Personal-start campaigns: when the person went through the last entry.
  finished_at: NullableTimestamp
  // When the person left the campaign; the commitment ends that day.
  left_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

export interface PtReminderSentTable {
  commitment_id: string
  org_id: Generated<string>
  local_date: DateOnly
  slot_key: Generated<string>
  sent_at: Timestamp
}

export interface PtCheckinTable {
  id: Generated<string>
  org_id: Generated<string>
  subscription_id: string
  kind: CheckinKind
  token_hash: string | null
  sent_at: Timestamp
  response: CheckinResponse | null
  responded_at: NullableTimestamp
}

// What the signup form asked for, kept until the address's owner confirms it
// (see `SignupRequest` in the public server).
export interface PtSignupRequestTable {
  id: Generated<string>
  org_id: Generated<string>
  subscription_id: string
  campaign_id: string
  token_hash: string
  request: Json<Record<string, unknown>>
  expires_at: Timestamp
  created_at: Timestamp
}

// "Notify me when this campaign runs again". `token_hash` is the emailed
// confirm link's, cleared once confirmed.
export interface PtNotifyRequestTable {
  id: Generated<string>
  org_id: Generated<string>
  contact_id: string
  // The campaign the request was made on.
  campaign_id: string
  language: string
  token_hash: string | null
  // The normalized address the confirmation link was mailed to.
  mailed_email: string | null
  created_at: Timestamp
  confirmed_at: NullableTimestamp
  // The normalized address that confirmed; the request counts while it is the contact's.
  confirmed_email: string | null
  notified_at: NullableTimestamp
  // The run the person was told about.
  notified_campaign_id: string | null
}

// The same request made in the app, by the phone's account, answered by a push.
export interface PtAppNotifyRequestTable {
  id: Generated<string>
  org_id: Generated<string>
  user_id: string
  campaign_id: string
  language: string
  created_at: Timestamp
  notified_at: NullableTimestamp
  notified_campaign_id: string | null
}

// An inbox conversation a site team member sent to Prayer.Tools; one open
// request per conversation.
export interface PtHelpRequestTable {
  id: Generated<string>
  org_id: Generated<string>
  conversation_id: string
  requested_by: string | null
  note: string
  created_at: Timestamp
  handled_at: NullableTimestamp
  handled_by: string | null
  // The operator's answer to the person who asked.
  reply: string | null
}

export interface PtEmailLogTable {
  id: Generated<string>
  org_id: Generated<string>
  subscription_id: string
  campaign_id: string | null
  kind: string
  subject: string
  day: number | null
  sent_at: Timestamp
}

// One person on one email series, in the org that sends it (packages/shared/src/email/series.ts).
export interface PtSeriesEnrollmentTable {
  id: Generated<string>
  org_id: Generated<string>
  series: string
  user_id: string
  // The intercessor's subscription; null for a champion.
  subscription_id: string | null
  // The champion's contact in the staff org; null for an intercessor.
  contact_id: string | null
  campaign_org_id: string
  campaign_id: string
  // '' or a Ramadan year: the repeat rule's key.
  period: Generated<string>
  joined_on: DateOnly
  timezone: string
  // The next email to consider, by position in the series.
  position: Generated<number>
  next_at: NullableTimestamp
  last_sent_on: NullableDateOnly
  claimed_at: NullableTimestamp
  stopped_at: NullableTimestamp
  stop_reason: string | null
  finished_at: NullableTimestamp
  created_at: Generated<Date>
}

export interface PtSeriesSentTable {
  id: Generated<string>
  org_id: Generated<string>
  enrollment_id: string | null
  user_id: string
  email_id: string
  period: Generated<string>
  sent_at: Generated<Date>
}

export interface PtPrayerSessionTable {
  id: string
  org_id: Generated<string>
  campaign_id: string | null
  subscription_id: string | null
  user_id: string | null
  visitor: string | null
  source: SessionSource
  day: number | null
  language: string | null
  country: string | null
  started_at: Timestamp
  last_ping_at: Timestamp
  seconds: Generated<number>
  completed: Generated<boolean>
  group_size: Generated<number>
}

export interface PtPersonTotalTable {
  org_id: Generated<string>
  campaign_id: string
  subscription_id: string
  prayers: Generated<number>
  seconds: Generated<number>
  last_prayed_at: NullableTimestamp
}

export interface PtWorkerLeaseTable {
  name: string
  holder: string
  until: Timestamp
}

export interface PtStatDailyTable {
  org_id: Generated<string>
  campaign_id: string | null
  day: DateOnly
  metric: string
  value: Generated<string>
}

export interface PtStatDimDailyTable {
  org_id: Generated<string>
  campaign_id: string | null
  day: DateOnly
  dim: string
  key: string
  value: Generated<string>
}

export interface PtStatVisitorDayTable {
  org_id: Generated<string>
  day: DateOnly
  visitor_hash: string
}

export interface PtEventTable {
  id: Generated<string>
  org_id: Generated<string>
  campaign_id: string | null
  type: string
  visitor_hash: string | null
  country: string | null
  source: string | null
  meta: JsonDefault<Record<string, unknown>>
  created_at: Timestamp
}

export interface PtStoryTable {
  id: Generated<string>
  org_id: Generated<string>
  campaign_id: string | null
  conversation_id: string | null
  name: string | null
  body: string
  language: string
  may_publish: Generated<boolean>
  may_platform: Generated<boolean>
  use_name: Generated<boolean>
  wording_version: string
  published: Generated<boolean>
  published_at: NullableTimestamp
  created_at: Timestamp
}

export interface PtConsentOptionTable {
  id: Generated<string>
  org_id: Generated<string>
  key: string
  label: Json<TranslatableText>
  active: Generated<boolean>
  position: Generated<number>
  created_at: Timestamp
}

export interface PtSignupFieldTable {
  id: Generated<string>
  org_id: Generated<string>
  key: string
  kind: SignupFieldKind
  label: Json<TranslatableText>
  options: JsonDefault<{ key: string, label: TranslatableText }[]>
  required: Generated<boolean>
  position: Generated<number>
  created_at: Timestamp
}

export interface PtSiteStringTable {
  org_id: Generated<string>
  key: string
  language: string
  value: string
  updated_at: Timestamp
}

export interface PtExportLogTable {
  id: Generated<string>
  org_id: Generated<string>
  user_id: string
  row_count: number
  created_at: Timestamp
}

export interface PtCoverageCacheTable {
  org_id: Generated<string>
  campaign_id: string
  slots: Json<number[]>
  computed_at: Timestamp
}

export interface PtTables {
  pt_user_device: PtUserDeviceTable
  pt_removed_device: PtRemovedDeviceTable
  pt_auth_code: PtAuthCodeTable
  pt_account_session: PtAccountSessionTable
  pt_job: PtJobTable
  pt_site_domain: PtSiteDomainTable
  pt_site_alias: PtSiteAliasTable
  pt_directory_entry: PtDirectoryEntryTable
  pt_site_report: PtSiteReportTable
  pt_library: PtLibraryTable
  pt_library_entry: PtLibraryEntryTable
  pt_personal_asset: PtPersonalAssetTable
  pt_personal_block: PtPersonalBlockTable
  pt_personal_template: PtPersonalTemplateTable
  pt_library_shares: PtShareTable
  pt_personal_asset_shares: PtShareTable
  pt_personal_block_shares: PtShareTable
  pt_personal_template_shares: PtShareTable
  pt_legacy_key: PtLegacyKeyTable
  pt_site: PtSiteTable
  pt_campaign: PtCampaignTable
  pt_site_library: PtSiteLibraryTable
  pt_site_image: PtSiteImageTable
  pt_site_entry: PtSiteEntryTable
  pt_campaign_library: PtCampaignLibraryTable
  pt_subscription: PtSubscriptionTable
  pt_commitment: PtCommitmentTable
  pt_reminder_sent: PtReminderSentTable
  pt_checkin: PtCheckinTable
  pt_signup_request: PtSignupRequestTable
  pt_notify_request: PtNotifyRequestTable
  pt_app_notify_request: PtAppNotifyRequestTable
  pt_help_request: PtHelpRequestTable
  pt_email_log: PtEmailLogTable
  pt_series_enrollment: PtSeriesEnrollmentTable
  pt_series_sent: PtSeriesSentTable
  pt_prayer_session: PtPrayerSessionTable
  pt_person_total: PtPersonTotalTable
  pt_stat_daily: PtStatDailyTable
  pt_worker_lease: PtWorkerLeaseTable
  pt_stat_dim_daily: PtStatDimDailyTable
  pt_stat_visitor_day: PtStatVisitorDayTable
  pt_event: PtEventTable
  pt_story: PtStoryTable
  pt_consent_option: PtConsentOptionTable
  pt_signup_field: PtSignupFieldTable
  pt_site_string: PtSiteStringTable
  pt_export_log: PtExportLogTable
  pt_coverage_cache: PtCoverageCacheTable
}

// ── Nuxtinator layer tables used outside the admin app ─────────────────────

export interface UsersTable {
  id: Generated<string>
  created: Generated<Date>
  updated: Generated<Date>
  email: string | null
  display_name: string
  password: string | null
  is_admin: Generated<boolean>
  verified: Generated<boolean>
  // Image URL, '' for none.
  avatar: Generated<string>
  // Language code for mail that isn't from one site; null when not known.
  language: string | null
  // An address change asked for in the admin app, waiting for its emailed link.
  pending_email: string | null
  email_change_token: string | null
}

// The social-auth layer's Google / Apple accounts linked to a user.
export interface UserIdentitiesTable {
  id: Generated<string>
  user_id: string
  provider: string
  subject: string
  email: string | null
  created_at: Generated<Date>
  last_used_at: Generated<Date>
}

// Core's admin app sign-ins.
export interface SessionsTable {
  id: Generated<string>
  user_id: string
}

export interface OrgsTable {
  id: Generated<string>
  slug: string
  name: string
  suspended_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

export interface MembershipsTable {
  id: Generated<string>
  user_id: string
  org_id: string
  roles: Generated<string[]>
  created_at: Timestamp
  updated_at: Timestamp
}

export interface CrmRecordsTable {
  id: Generated<string>
  org_id: Generated<string>
  record_type: string
  name: string
  status: string | null
  data: JsonDefault<Record<string, unknown>>
  created_by: string
  created_at: Timestamp
  updated_at: Timestamp
  // The person's account; it owns the contact's name and email address.
  user_id: string | null
}

export interface CrmChannelsTable {
  id: Generated<string>
  org_id: Generated<string>
  channel_type: string
  value: string
  normalized_value: string
  verified: Generated<boolean>
  verified_at: NullableTimestamp
  verification_token_hash: string | null
  verification_expires_at: NullableTimestamp
  created_at: Timestamp
  updated_at: Timestamp
}

export interface CrmContactChannelsTable {
  id: Generated<string>
  org_id: Generated<string>
  record_id: string
  channel_id: string
  field_key: string
  label: string | null
  is_primary: Generated<boolean>
  sort_order: Generated<number>
}

export interface CrmChannelConsentsTable {
  id: Generated<string>
  org_id: Generated<string>
  channel_id: string
  purpose: string
  status: 'opt_in' | 'opt_out'
  granted_at: NullableTimestamp
  revoked_at: NullableTimestamp
  source: string | null
  capture_meta: JsonDefault<Record<string, unknown>>
}

export interface CrmConsentEventsTable {
  id: Generated<string>
  org_id: Generated<string>
  channel_id: string | null
  channel_value: string
  address_fingerprint: string
  purpose: string
  event: 'grant' | 'revoke'
  source: string | null
  actor_user_id: string | null
  ip: string | null
  user_agent: string | null
  meta: JsonDefault<Record<string, unknown>>
  occurred_at: Timestamp
}

export interface CrmRecordActivityTable {
  id: Generated<string>
  org_id: Generated<string>
  record_id: string
  actor_user_id: string | null
  actor_label: string | null
  action: string
  field_key: string | null
  old_value: unknown
  new_value: unknown
  note: string | null
  created_at: Timestamp
}

export interface InboxConversationsTable {
  id: Generated<string>
  org_id: Generated<string>
  channel_id: string
  subject: string | null
  status: Generated<string>
  assigned_user_id: string | null
  reply_token: string
  needs_review: Generated<boolean>
  source: string
  counterparty_name: string | null
  last_message_at: NullableTimestamp
  last_message_direction: string | null
  tags: Generated<string[]>
  created_at: Timestamp
  updated_at: Timestamp
}

export interface InboxMessagesTable {
  id: Generated<string>
  org_id: Generated<string>
  conversation_id: string
  direction: 'inbound' | 'outbound'
  status: string
  from_email: string | null
  from_name: string | null
  to_email: string | null
  subject: string | null
  body_html: string | null
  body_stripped_html: string | null
  body_text: string | null
  email_message_id: string | null
  authenticated: Generated<boolean>
  created_at: Timestamp
  updated_at: Timestamp
}

export interface NotificationsTable {
  id: Generated<string>
  org_id: Generated<string>
  user_id: string
  app_id: string
  title: string
  body: string | null
  icon: string | null
  link: string
  actor_id: string | null
  email_mode: Generated<'immediate' | 'digest' | 'none'>
  created_at: Generated<Date>
  read_at: NullableTimestamp
  emailed_at: NullableTimestamp
}

export interface LayerTables {
  users: UsersTable
  user_identities: UserIdentitiesTable
  sessions: SessionsTable
  orgs: OrgsTable
  memberships: MembershipsTable
  records_entries: CrmRecordsTable
  crm_channels: CrmChannelsTable
  crm_contact_channels: CrmContactChannelsTable
  crm_channel_consents: CrmChannelConsentsTable
  crm_consent_events: CrmConsentEventsTable
  records_activity: CrmRecordActivityTable
  inbox_conversations: InboxConversationsTable
  inbox_messages: InboxMessagesTable
  notifications: NotificationsTable
}

export type DB = PtTables & LayerTables
