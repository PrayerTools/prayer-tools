// The view model the server builds for every page request. The catch-all
// page renders it; SSR reads it from the request context and client-side
// navigation fetches it from `/api/view`.
import type { CheckinResponse, Goal, Cadence, StartMode, SignupFieldKind, SubscriptionStatus } from '@prayertools/shared/db/schema'
import type { VideoEmbed } from '@prayertools/shared/video'
import type { NextStep } from '@prayertools/shared/next-step'

export type CampaignState = 'upcoming' | 'active' | 'between' | 'ended'

export interface CampaignView {
  id: string
  slug: string
  name: string
  state: CampaignState
  isCurrent: boolean
  // Runs beside the main campaign at its own address.
  side: boolean
  goal: Goal
  goalTarget: number | null
  cadence: Cadence
  startMode: StartMode
  startDate: string | null
  endDate: string | null
  // The date of a campaign that runs on one day only.
  onlyDay: string | null
  timezone: string
  length: number | null
  durationRule: 'required' | 'optional' | 'hidden'
  durations: number[]
  defaultDuration: number
  // 24/7 coverage campaigns: minutes in one coverage slot.
  slotMinutes: number | null
  todayEntry: number
}

// A side campaign the main landing page points to.
export interface SideCampaignView {
  slug: string
  name: string
  state: 'upcoming' | 'active'
  startDate: string | null
  endDate: string | null
}

export interface FeedbackView {
  scriptUrl: string
  projectId: string
  apiBase: string
  mode: string
}

export interface SiteView {
  orgId: string
  slug: string
  name: string
  url: string
  path: string
  lang: string
  uiLang: string
  dir: 'ltr' | 'rtl'
  defaultLanguage: string
  languages: { code: string, native: string }[]
  brand: { color: string, text: string }
  logoUrl: string | null
  image: { url: string, alt: string, credit: string | null, fx: number, fy: number, tint: boolean } | null
  shareImageUrl: string | null
  description: string
  status: 'draft' | 'published' | 'archived'
  preview: boolean
  // Set inside the admin landing-page editor's preview frame.
  editor: { adminOrigin: string, defaults: Record<string, string> } | null
  campaign: CampaignView | null
  // Campaign segment in links, null for the current campaign.
  campaignSegment: string | null
  pastCampaigns: { slug: string, name: string }[]
  strings: Record<string, string>
  shareMessage: string | null
  settings: { showPeopleCount: boolean, showPrayingNow: boolean, sharePrompts: boolean }
  donateUrl: string
  myUrl: string
  privacyUrl: string
  termsUrl: string
  goUrl: string
  appStoreUrl: string | null
  playStoreUrl: string | null
  feedback: FeedbackView | null
  turnstileSiteKey: string | null
}

export interface GoalProgressView {
  goal: Goal
  people: number
  value: number
  target: number | null
  percent: number | null
}

// The dates of a campaign that starts on a date, for the landing page's goal
// section. The calendar shows up to two months from the start or from today,
// with each campaign day's share of a coverage or prayer-time goal (null for
// other goals); campaigns without an end have none.
export interface CampaignRunView {
  start: string
  end: string | null
  today: string
  calendar: { months: string[], days: { date: string, percent: number | null }[] } | null
}

// The landing page's prayer preview: today's entry, or the latest one when the
// content stops before today (`current` false). `date` is the entry's date on a
// campaign that starts on a date.
export interface TodayView {
  day: number
  html: string
  title: string
  current: boolean
  date: string | null
}

export interface ContentBlockView {
  title: string
  html: string
}

export interface StatsView {
  progress: GoalProgressView
  // Ongoing campaigns: everyone who has signed up since the start.
  signedUp: number | null
  commitments: number
  prayers: number
  prayerMinutes: number
  // Ended campaigns: the minutes of prayer their prayer times committed to.
  minutesCommitted: number | null
  groupPrayers: number
  prayingNow: number
}

export interface StoryView {
  id: string
  body: string
  name: string | null
}

export interface CustomSectionView {
  id: string
  heading: string
  html: string
  imageUrl: string | null
  imageAlt: string
  video: VideoEmbed | null
  buttonLabel: string | null
  buttonUrl: string | null
}

export interface ConsentOptionView {
  key: string
  label: string
}

export interface SignupFieldView {
  key: string
  kind: SignupFieldKind
  label: string
  required: boolean
  options: { key: string, label: string }[]
}

export interface SignInProvidersView {
  google: boolean
  apple: boolean
}

export interface SignupFormView {
  consentOptions: ConsentOptionView[]
  fields: SignupFieldView[]
  signIn: SignInProvidersView
  open: boolean
}

export interface CommitmentView {
  id: string
  campaignId: string
  campaignName: string
  campaignEnded: boolean
  // The date of a campaign that runs on one day only.
  onlyDay: string | null
  kind: 'recurring' | 'dates'
  frequency: 'daily' | 'weekly' | 'monthly' | null
  daysOfWeek: number[]
  dayOfMonth: number | null
  time: string
  timezone: string
  durationMin: number | null
  dates: string[]
  paused: boolean
  startsOn: string
  endsOn: string | null
}

// One campaign on the manage page with the person's prayer times in it.
export interface ManageCampaignView {
  id: string
  name: string
  state: 'upcoming' | 'active' | 'ended'
  // Start-anytime campaigns hold one prayer time per person.
  personal: boolean
  onlyDay: string | null
  goal: Goal
  cadence: Cadence
  durationRule: 'required' | 'optional' | 'hidden'
  durations: number[]
  defaultDuration: number
  commitments: CommitmentView[]
}

export interface ManageView {
  subscriptionId: string
  name: string
  // The name belongs to the person's account and changes on My prayer.
  accountLinked: boolean
  email: string | null
  language: string
  timezone: string
  status: SubscriptionStatus
  verified: boolean
  referralCode: string
  campaigns: ManageCampaignView[]
  consents: { key: string, label: string, granted: boolean }[]
  icsUrl: string
  prayUrl: string
}

// A site waiting for the signed-in person to confirm signing in to it.
export interface MyConfirmSiteView {
  host: string
  name: string
  returnTo: string
  // The site at returnTo, for leaving without signing in.
  siteUrl: string
}

export interface MySiteView {
  orgId: string
  subscriptionId: string
  name: string
  url: string
  languages: { code: string, native: string }[]
  language: string
  timezone: string
  status: SubscriptionStatus
  siteUpdates: boolean
  customConsents: { key: string, label: string, granted: boolean }[]
  current: { campaign: { id: string, name: string, state: CampaignState, onlyDay: string | null, goal: Goal, cadence: Cadence, durationRule: 'required' | 'optional' | 'hidden', durations: number[], defaultDuration: number }, commitments: CommitmentView[] }[]
  past: { id: string, name: string, prayers: number, minutes: number }[]
}

export interface MyManagedSiteView {
  name: string
  adminUrl: string
}

export interface MyView {
  signedIn: boolean
  // `canChangeEmail` is false for an operator, whose address changes in the admin app.
  // `language` is the one Prayer.Tools writes to them in (null: not known).
  account: { name: string, email: string | null, avatar: string | null, language: string | null, canChangeEmail: boolean } | null
  // News from Prayer.Tools and Gospel Ambition News, by consent purpose.
  news: { platform_news: boolean, go_news: boolean }
  // Updates for champions; null when the account hasn't created a site.
  championUpdates: boolean | null
  // The champion email series; null when the account never started one.
  championSeries: boolean | null
  sites: MySiteView[]
  managing: MyManagedSiteView[]
  createUrl: string | null
}

export type PageView =
  // `sections` are the sections after the hero, in page order: a standard key or `custom:<id>`.
  // `placeholders` are the ones the admin editor's preview shows as empty.
  | { kind: 'landing', sections: string[], progress: GoalProgressView | null, run: CampaignRunView | null, signedUp: number | null, subtitle: string, template: string | null, why: string, about: string, today: TodayView | null, stories: StoryView[], custom: CustomSectionView[], prayingNow: number, form: SignupFormView, placeholders: string[], side: SideCampaignView[] }
  // `notify` offers the "notify me" form; `again` is the open run of the same
  // series, shown in its place.
  | { kind: 'between', template: string | null, stats: StatsView | null, endMessage: string, hasGuide: boolean, next: NextStep | null, notify: boolean, again: { campaign: string, path: string } | null }
  | { kind: 'about', template: string | null, about: string, together: string, prayertools: boolean }
  | { kind: 'archived' }
  | { kind: 'not_started', startDate: string }
  // `nextDate`: link to `next` only once the viewer's local date reaches it.
  | { kind: 'pray', day: number, chosen: boolean, personal: boolean, dateLabel: string | null, blocks: ContentBlockView[], prev: number | null, next: number | null, nextDate: string | null, length: number | null }
  | { kind: 'signup', form: SignupFormView }
  | { kind: 'stats', stats: StatsView }
  | { kind: 'coverage', progress: GoalProgressView | null }
  | { kind: 'contact', fields: SignupFieldView[] }
  | { kind: 'stories' }
  | { kind: 'manage', manage: ManageView | null, signedInAs: string | null }
  | { kind: 'link_expired', token: string }
  | { kind: 'unsubscribe', token: string, valid: boolean, account: boolean, times: CommitmentView[] }
  // `campaign` is null when the link is not valid.
  // The stop link in email series emails.
  | { kind: 'series_stop', token: string, valid: boolean }
  // The page of a restart link: one button that restarts the person's reminders.
  | { kind: 'restart', token: string, valid: boolean }
  | { kind: 'notice', key: string }
  | { kind: 'embed', progress: GoalProgressView | null, form: SignupFormView | null }
  | { kind: 'not_found' }

export interface SiteResponse {
  host: 'site'
  site: SiteView
  page: PageView
  status: number
  cache: 'shared' | 'private'
  title: string
  robots?: string
  canonical?: string
}

// `url` is null for a campaign whose site is gone; `countries` are ISO 3166-1 alpha-2 codes.
export interface RamadanCampaignView {
  name: string
  url: string | null
  flags: string
  countries: string[]
  coverage: number | null
  time: string
}

// One finished Ramadan's results.
export interface RamadanYearView {
  year: number
  intro: string[]
  video: string | null
  stats: string[][]
  campaigns: RamadanCampaignView[]
}

export interface PlatformResponse {
  host: 'platform'
  lang: string
  donateUrl: string
  page: { kind: 'my', my: MyView, notice: string | null, noticeProvider: string | null, continueTo: string | null, confirmSite: MyConfirmSiteView | null, signIn: SignInProvidersView, feedback: FeedbackView | null } | { kind: 'home', adminUrl: string, ramadan: boolean, feedback: FeedbackView | null, account: string | null } | { kind: 'legal', doc: 'privacy' | 'terms' } | { kind: 'give', adminUrl: string, turnstileSiteKey: string | null } | { kind: 'about' | 'insight', adminUrl: string } | { kind: 'ramadan', ramadan: RamadanYearView, years: number[], adminUrl: string } | { kind: 'ramadan_next', dates: { start: string, end: string }, campaigns: RamadanCampaignView[], years: number[], adminUrl: string } | { kind: 'ramadan_champions', dates: { start: string, end: string }, last: RamadanYearView, adminUrl: string } | { kind: 'confirm_identity', code: string, provider: string | null } | { kind: 'series_stop', token: string, valid: boolean } | { kind: 'not_found' }
  status: number
  cache: 'private'
  title: string
}

export type ViewResponse = SiteResponse | PlatformResponse

export type { CheckinResponse }
