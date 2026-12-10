import { monthlyStartDate, SETUP_DEFAULTS, suggestedStartDate } from '@prayertools/shared/setup'
import { addDays, addMonths, todayIn } from '@prayertools/shared/dates'
import type { SitePlaceWording } from '@prayertools/shared/place'
import type { PersonalTemplateSetup } from '@prayertools/shared/db/schema'
import type { SetupDraft } from '../components/PtSetupForm.vue'
import type { PtLocation } from '../components/PtLocationSearch.vue'
import type { PtCampaign } from '../utils/pt-campaign-ui'

// A campaign's answers while it is created or edited (site setup, New
// campaign, the campaign page), edited with PtCampaignFields.
export interface PtCampaignDraft {
  templateKey: string
  // One of the champion's own (or shared) templates the campaign starts from.
  personalTemplateId: string | null
  // Set once a template is clicked or the draft comes from a campaign; the other answers wait for it.
  templateChosen: boolean
  name: string
  setup: SetupDraft
  timezone: string
  location: PtLocation | null
  peopleGroup: string
  placeWording: SitePlaceWording
}

export interface PtPersonalTemplateOption {
  id: string
  name: string
  template_key: string | null
  setup: PersonalTemplateSetup
}

export interface PtCampaignDraftOptions {
  // The name when the template suggests none.
  fallbackName?: () => string
  // A relaunch keeps the previous campaign's length rather than the template's.
  relaunch?: () => boolean
}

export function usePtCampaignDraft(opts: PtCampaignDraftOptions = {}) {
  const { data: meta } = usePtMeta()
  const draft = ref<PtCampaignDraft>({
    templateKey: 'generic',
    personalTemplateId: null,
    templateChosen: false,
    name: '',
    setup: { start_mode: 'date', start_date: null, end_mode: 'date', end_date: null, length_days: null, goal: null, cadence: 'daily', track_time: SETUP_DEFAULTS.track_time, goal_target: null, slot_min: null },
    timezone: 'UTC',
    location: null,
    peopleGroup: '',
    placeWording: {}
  })
  // The name the chosen template suggested; a name the user typed stays when the template changes.
  const suggestedName = ref('')
  // The name a template suggests for a campaign starting on `start`.
  function templateName(key: string, start: string | null): string {
    return key === 'ramadan' && start ? `Ramadan ${start.slice(0, 4)}` : (opts.fallbackName?.() ?? '')
  }
  // How many days a dated campaign from the chosen personal template runs.
  const personalLength = ref<number | null>(null)

  // Starts from an existing campaign; `dates: false` (a relaunch) leaves its dates out.
  function fillFrom(c: PtCampaign, { dates = true } = {}) {
    draft.value = {
      templateKey: c.template_key ?? 'generic',
      personalTemplateId: null,
      templateChosen: true,
      name: c.name,
      setup: { start_mode: c.start_mode, start_date: dates ? c.start_date : null, end_mode: c.end_mode, end_date: dates ? c.end_date : null, length_days: c.length_days, goal: c.goal, cadence: c.cadence, track_time: c.track_time, goal_target: c.goal_target, slot_min: c.slot_min ?? null },
      timezone: c.timezone,
      location: c.place_name ? { name: c.place_name, country: c.place_country, latitude: c.latitude, longitude: c.longitude } : null,
      peopleGroup: c.people_group ?? '',
      placeWording: { ...c.place_wording }
    }
    suggestedName.value = c.name === templateName(draft.value.templateKey, c.start_date) ? c.name : ''
  }

  // A template fills its setup answers and suggested start date.
  function chooseTemplate(key: string) {
    const d = draft.value
    d.templateKey = key
    d.personalTemplateId = null
    d.templateChosen = true
    personalLength.value = null
    const t = meta.value?.templates.find(x => x.key === key)
    if (!t) return
    d.setup = { ...d.setup, ...(t.setup as Partial<SetupDraft>) }
    if (t.setup.length_days && d.setup.start_mode === 'date') d.setup.length_days = null
    const start = d.setup.start_mode === 'date' ? suggestedStartDate(key, todayIn(d.timezone)) : null
    if (start) d.setup.start_date = start
    if (!d.name.trim() || d.name === suggestedName.value) {
      suggestedName.value = templateName(key, start)
      d.name = suggestedName.value
    }
    fillEndDate()
  }

  // A personal template fills its setup answers; a dated one keeps its length.
  function choosePersonalTemplate(t: PtPersonalTemplateOption) {
    const d = draft.value
    d.templateKey = t.template_key ?? 'generic'
    d.personalTemplateId = t.id
    d.templateChosen = true
    const { length_days, ...answers } = t.setup
    d.setup = { ...d.setup, ...answers }
    const dated = d.setup.start_mode === 'date' && d.setup.end_mode === 'date'
    d.setup.length_days = dated ? null : (length_days ?? null)
    personalLength.value = dated ? (length_days ?? null) : null
    if (d.setup.start_mode === 'join') d.setup.start_date = null
    if (d.setup.end_mode !== 'date') d.setup.end_date = null
    fillEndDate()
  }

  // Templates with a fixed length end their dated campaigns that many days after the start.
  function fillEndDate() {
    const d = draft.value
    const days = d.personalTemplateId ? personalLength.value : meta.value?.templates.find(x => x.key === d.templateKey)?.setup.length_days as number | undefined
    if (opts.relaunch?.() || (d.templateKey === 'generic' && !d.personalTemplateId) || !days || d.setup.start_mode !== 'date' || !d.setup.start_date) return
    d.setup.end_date = addDays(d.setup.start_date, days - 1)
  }
  // Moving a start that already has an end date is PtSetupForm's job: it keeps the length.
  watch(() => draft.value.setup.start_date, () => {
    if (!draft.value.setup.end_date) fillEndDate()
  })

  // A dated campaign the template gave no dates starts tomorrow (a monthly one
  // on the 1st of a month) and runs for the template's length, or 30 days (two
  // months for a monthly one), until the champion chooses its dates.
  const STARTING_DAYS = 30
  function fillStartingDates() {
    const d = draft.value
    if (d.setup.start_mode !== 'date') return
    const tomorrow = addDays(todayIn(d.timezone), 1)
    if (!d.setup.start_date) d.setup.start_date = d.setup.cadence === 'monthly' ? monthlyStartDate(tomorrow, tomorrow) : tomorrow
    if (d.setup.end_mode !== 'date' || d.setup.end_date) return
    fillEndDate()
    if (d.setup.end_date) return
    d.setup.end_date = d.setup.cadence === 'monthly'
      ? addDays(addMonths(d.setup.start_date, 2), -1)
      : addDays(d.setup.start_date, STARTING_DAYS - 1)
  }

  // The campaign routes' request body. A relaunch without an end date leaves
  // it to the server, which keeps the previous campaign's length.
  function toBody(): Record<string, unknown> {
    const d = draft.value
    const body: Record<string, unknown> = {
      ...d.setup,
      name: d.name.trim(),
      template_key: d.templateKey,
      timezone: d.timezone,
      people_group: d.peopleGroup.trim() || null,
      place_name: d.location?.name ?? null,
      place_country: d.location?.country ?? null,
      latitude: d.location?.latitude ?? null,
      longitude: d.location?.longitude ?? null,
      place_wording: d.location ? d.placeWording : {}
    }
    if (opts.relaunch?.() && !d.setup.end_date) delete body.end_date
    if (d.personalTemplateId) body.personal_template_id = d.personalTemplateId
    return body
  }

  return { draft, fillFrom, chooseTemplate, choosePersonalTemplate, fillStartingDates, toBody }
}
