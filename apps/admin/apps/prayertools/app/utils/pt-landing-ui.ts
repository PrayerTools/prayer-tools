// Landing page editor copy: what each fixed section shows, its icon, and the
// guidance a campaign template gives for the champion's own "why" and about texts.
import type { PtAutosaveStatus } from '../composables/usePtAutosave'

const SECTION_INFO: Record<string, { description: string, icon: string }> = {
  top: { description: 'Heading, subtitle, hero image and the signup button.', icon: 'i-lucide-panel-top' },
  goal: { description: 'The campaign\'s dates, progress toward its goal, people count and a calendar of its days.', icon: 'i-lucide-target' },
  why: { description: 'Your own words about why people should pray.', icon: 'i-lucide-message-square-quote' },
  about: { description: 'More about the people, place or event you pray for. Hidden until there is text.', icon: 'i-lucide-info' },
  custom: { description: 'A section of your own.', icon: 'i-lucide-layout-list' },
  stories: { description: 'Stories from people who prayed, ones you publish from the Stories page.', icon: 'i-lucide-heart-handshake' },
  how: { description: 'Four steps with icons: signing up, reminders, praying and meeting God.', icon: 'i-lucide-list-checks' },
  signup: { description: 'The signup form.', icon: 'i-lucide-user-plus' },
  today: { description: 'A preview of today\'s prayer content.', icon: 'i-lucide-book-open' },
  share: { description: 'Invites visitors to share the campaign.', icon: 'i-lucide-share-2' },
  contact: { description: 'A link to your contact form.', icon: 'i-lucide-mail' },
  app: { description: 'A link to the Prayer.Tools app, shown once the app is available.', icon: 'i-lucide-smartphone' }
}

export const PT_LANDING_SECTION_INFO: Record<string, { title: string, description: string, icon: string }> = Object.fromEntries(
  Object.entries(SECTION_INFO).map(([key, info]) => [key, { title: PT_LABELS.landingSection[key] ?? key, ...info }])
)

// The editor block for the selected section, in the yellow the preview outlines it with.
// The dark variant outranks the card's own dark ring color.
export const PT_LANDING_SELECTED = 'ring-2 ring-amber-400 dark:ring-amber-400'

// The site's own wording for each section's standard text (pt_site_string
// keys); the first field is the section heading.
export const PT_LANDING_TEXT_FIELDS: Record<string, { key: string, label: string, multiline?: boolean }[]> = {
  goal: [{ key: 'landing.goal.title', label: 'Heading' }],
  why: [{ key: 'landing.why.title', label: 'Heading' }],
  about: [{ key: 'landing.about.title', label: 'Heading' }],
  stories: [{ key: 'landing.stories.title', label: 'Heading' }],
  how: [
    { key: 'landing.how.title', label: 'Heading' },
    { key: 'landing.how.step1', label: 'Step 1' },
    { key: 'landing.how.step2', label: 'Step 2' },
    { key: 'landing.how.step3', label: 'Step 3' },
    { key: 'landing.how.step4', label: 'Step 4' }
  ],
  signup: [{ key: 'landing.signup.title', label: 'Heading' }, { key: 'landing.signup.intro', label: 'Introduction', multiline: true }],
  today: [{ key: 'landing.today.title', label: 'Heading' }],
  share: [{ key: 'landing.share.title', label: 'Heading' }, { key: 'landing.share.body', label: 'Text', multiline: true }],
  contact: [{ key: 'landing.contact.title', label: 'Heading' }, { key: 'landing.contact.body', label: 'Text', multiline: true }],
  app: [{ key: 'landing.app.title', label: 'Heading' }, { key: 'landing.app.body', label: 'Text', multiline: true }]
}

export function ptLandingSectionInfo(key: string) {
  return PT_LANDING_SECTION_INFO[key] ?? { title: PT_LABELS.landingSection[key] ?? key, description: '', icon: 'i-lucide-square' }
}

const GUIDANCE: Record<string, Record<string, string>> = {
  why: {
    generic: 'Tell visitors what you are praying for and why it matters. Two or three short paragraphs work well: who or what you pray for, what you hope God will do, and why each person\'s prayer counts.',
    ramadan: 'During Ramadan many Muslims seek God. Share why you are praying for them this month, what you hope for, and how praying 15 minutes a day makes a difference.',
    disaster_4: 'Say briefly what happened, who is affected, and what you are asking God for in these first days. Keep it short: people should be able to start praying right away.',
    anytime: 'Tell visitors what they will pray for and that they can start today: everyone begins at the first entry on the day they sign up.'
  },
  about: {
    generic: 'Background for people who want to know more: the people, place or event you pray for, its history and its needs. Leave it empty to hide the section.',
    ramadan: 'The standard text explains what Ramadan is and why it is a strategic time to pray. Replace it with your own if you want to say more about the people you pray for.'
  }
}

export function ptLandingGuidance(key: string, template: string | null | undefined): string | null {
  return GUIDANCE[key]?.[template ?? 'generic'] ?? GUIDANCE[key]?.generic ?? null
}

// A question the setup wizard asks among the landing page's sections
// (PtLandingEditor's `stops`), written in its slot `stop-<target>`. A stop
// whose target is a section's adds its questions to that section instead.
export interface PtLandingStop {
  target: string
  title?: string
  description?: string
  icon?: string
  // The row it follows, such as 'top-image'; absent for the first row.
  after?: string
  // What the preview outlines while it is open: a section, or a part such as 'title' or 'logo'.
  focus: { section: string, part?: string }
  // Saves the answer when Done is clicked; false keeps the stop open.
  done?: () => Promise<boolean> | boolean
  // Why Done can't be clicked yet.
  blocked?: string
  // How saving the answer is going, shown beside Done.
  saving?: { status: PtAutosaveStatus, error: string | null, retry: () => void }
}
