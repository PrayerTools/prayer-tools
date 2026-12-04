// Display labels for code-owned values (the database stores only keys).
export const PT_LABELS = {
  siteStatus: { draft: 'Draft', published: 'Published', archived: 'Archived' } as Record<string, string>,
  campaignStatus: { upcoming: 'Upcoming', active: 'Active', ended: 'Ended' } as Record<string, string>,
  campaignState: { upcoming: 'Starting soon', active: 'Running', between: 'Between campaigns' } as Record<string, string>,
  subscriptionStatus: { active: 'Active', inactive: 'Inactive', completed: 'Completed', unsubscribed: 'Unsubscribed' } as Record<string, string>,
  startMode: { date: 'On a date', join: 'When each person joins' } as Record<string, string>,
  endMode: { date: 'On a date', none: 'No end', days: 'After the last entry' } as Record<string, string>,
  goal: { people: 'Number of people', prayer_time: 'Amount of prayer', coverage: '24/7 coverage' } as Record<string, string>,
  cadence: { daily: 'Daily', weekly: 'Weekly', monthly: 'Monthly' } as Record<string, string>,
  length: { fixed: 'Fixed', ongoing: 'Ongoing' } as Record<string, string>,
  campaignType: { fixed: 'Short and focused', ongoing: 'Ongoing', anytime: 'Start anytime' } as Record<string, string>,
  template: {
    generic: 'Start from scratch',
    ramadan: 'Ramadan',
    disaster_4: 'Natural disaster — 4 days',
    ongoing: 'Ongoing',
    anytime: 'Start anytime'
  } as Record<string, string>,
  templateDescription: {
    generic: 'You choose the dates, goal and rhythm.',
    ramadan: 'About 30 days of daily prayer through the month of Ramadan.',
    disaster_4: 'A short, urgent campaign after a disaster.',
    ongoing: 'Starts on a date and keeps going.',
    anytime: 'No start date. Each person begins at day 1 when they sign up.'
  } as Record<string, string>,
  purpose: {
    season: 'A season or holy day',
    crisis: 'A crisis',
    place: 'A place or people group',
    other: 'Something else'
  } as Record<string, string>,
  purposeDescription: {
    season: 'Pray through a time of year, like Ramadan.',
    crisis: 'A disaster, war or urgent need. Short, and starts soon.',
    place: 'Prayer that keeps going, for a city, country or people group.',
    other: 'Answer every question yourself.'
  } as Record<string, string>,
  goalDescription: {
    people: 'Count how many people commit to pray. The easiest goal to picture and share, such as "100 people praying 15 minutes".',
    prayer_time: 'Aim for an amount of prayer, such as 24 hours of prayer every day. Each person picks a set time to pray, and a plan helps them keep at it.',
    coverage: 'Fill every moment of the day and night with someone praying, from the start date to the end date. Suits a large network ready for a challenge: every time needs someone, and one cancellation leaves a gap.'
  } as Record<string, string>,
  license: { own: 'Our own content', permission: 'Used with permission', cc_by: 'CC BY', cc_by_sa: 'CC BY-SA', other: 'Other (described)' } as Record<string, string>,
  // The English headings the public page shows (apps/public i18n `landing.*.title`).
  landingSection: {
    top: 'Top of the page', goal: 'Our progress', why: 'Why we pray', about: 'About this campaign', custom: 'Custom sections', stories: 'Stories', how: 'How it works', signup: 'Sign up to pray',
    today: 'Today\'s prayer', share: 'Invite others to pray', contact: 'Contact us', app: 'Pray with the app'
  } as Record<string, string>,
  emailKind: {
    reminder: 'Prayer reminder', checkin: 'Check-in', thank_you: 'Thank-you', verify: 'Confirm email', add_times: 'Confirm new prayer times', manage_link: 'Manage link', site_email: 'Site email'
  } as Record<string, string>,
  sessionSource: { porch: 'on the website', manage: 'from the manage page', app: 'in the app', email: 'from an email' } as Record<string, string>,
  role: { 'admin': 'Owner', 'pt-editor': 'Editor', 'pt-mobilizer': 'Mobilizer', 'pt-translator': 'Translator', 'pt-viewer': 'Viewer', 'member': 'Member' } as Record<string, string>,
  roleDescription: {
    'admin': 'Team, domains, sending identity, deleting the site, and everything an editor can do.',
    'pt-editor': 'Content, email, settings, and intercessors including their details.',
    'pt-mobilizer': 'Invites people and talks with intercessors: share and thank-you messages, stories, email and the inbox.',
    'pt-translator': 'Edits translations of content and custom sections.',
    'pt-viewer': 'Stats only, no personal data.'
  } as Record<string, string>,
  domainStatus: { pending: 'Waiting for DNS', active: 'Active', failing: 'Not pointing to us' } as Record<string, string>,
  directoryStatus: { requested: 'Waiting for review', listed: 'Listed', unlisted: 'Not listed' } as Record<string, string>,
  weekday: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
  // Days a monthly prayer time can fall on, keyed `d<day of month>` or `w<weekday>` (the first of it).
  monthDay: {
    d1: '1st of the month',
    d15: '15th of the month',
    w0: 'First Sunday of the month',
    w1: 'First Monday of the month',
    w2: 'First Tuesday of the month',
    w3: 'First Wednesday of the month',
    w4: 'First Thursday of the month',
    w5: 'First Friday of the month',
    w6: 'First Saturday of the month'
  } as Record<string, string>,
  setting: {
    checkins_enabled: 'Send check-in emails to people who stop praying (ongoing campaigns)',
    show_people_count: 'Show the number of people signed up',
    show_praying_now: 'Show how many are praying right now',
    default_duration_min: 'Default prayer time (minutes)',
    share_prompts: 'Invite people to share after they sign up and pray',
    auto_ack_contact: 'Confirm to people that their message was received'
  } as Record<string, string>
}

export const PT_TEMPLATE_ICONS: Record<string, string> = {
  generic: 'i-lucide-sparkles',
  ramadan: 'i-lucide-moon-star',
  disaster_4: 'i-lucide-siren',
  ongoing: 'i-lucide-infinity',
  anytime: 'i-lucide-play'
}

export const PT_PURPOSE_ICONS: Record<string, string> = {
  season: 'i-lucide-moon-star',
  crisis: 'i-lucide-siren',
  place: 'i-lucide-map-pin',
  other: 'i-lucide-sliders-horizontal'
}

export const PT_CAMPAIGN_TYPE_ICONS: Record<string, string> = {
  fixed: 'i-lucide-calendar-range',
  ongoing: 'i-lucide-infinity',
  anytime: 'i-lucide-play'
}

export const PT_GOAL_ICONS: Record<string, string> = {
  people: 'i-lucide-users',
  prayer_time: 'i-lucide-clock',
  coverage: 'i-lucide-sun-moon'
}

export function ptStatusColor(status: string): 'success' | 'warning' | 'neutral' | 'info' | 'error' {
  return ({ published: 'success', active: 'success', listed: 'success', draft: 'warning', upcoming: 'info', pending: 'warning', requested: 'info', archived: 'neutral', ended: 'neutral', inactive: 'neutral', completed: 'info', unsubscribed: 'error', failing: 'error' } as Record<string, 'success' | 'warning' | 'neutral' | 'info' | 'error'>)[status] ?? 'neutral'
}

export function ptFormatDate(value: string | Date | null | undefined, opts: Intl.DateTimeFormatOptions = { dateStyle: 'medium' }): string {
  if (!value) return '—'
  const d = typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) ? new Date(`${value}T12:00:00`) : new Date(value)
  return Number.isNaN(d.getTime()) ? '—' : new Intl.DateTimeFormat(undefined, opts).format(d)
}

export function ptTimezones(): string[] {
  const intl = Intl as unknown as { supportedValuesOf?: (k: string) => string[] }
  return intl.supportedValuesOf ? intl.supportedValuesOf('timeZone') : ['UTC']
}
