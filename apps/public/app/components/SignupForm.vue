<script setup lang="ts">
import type { SignupFormView } from '~~/shared/view'
import { parseDate, type DateValue } from '@internationalized/date'
import { coverageByTimeOfDay, slotsInRange, type CoverageCalendar } from '@prayertools/shared/coverage'
import { browserTimezone, describeRule, formatMinutes, formatTime, newCommitment, timezones, type CommitmentInput } from '~/utils/commitment'

// `embedded`: inside another website's frame, where this site's cookies are not
// sent, so sign-in is left out and a finished signup stays on the form.
const props = defineProps<{ form: SignupFormView, embedded?: boolean }>()
const emit = defineEmits<{ joined: [verify: boolean, timeKept: string | null] }>()
const { site, link, st } = useSite()
const { t, n } = useI18n()
const route = useRoute()

const campaign = computed(() => site.value.campaign!)
const isCoverage = computed(() => campaign.value.goal === 'coverage')
const showPrayerOptions = computed(() => isCoverage.value && campaign.value.cadence !== 'monthly')

const { data: coverage, status: coverageStatus, execute: loadCoverage } = useFetch<CoverageCalendar>('/api/coverage.json', {
  query: { campaign: campaign.value.id },
  server: false,
  immediate: false
})

function blankCommitment(): CommitmentInput {
  const c = newCommitment(campaign.value.durationRule, campaign.value.defaultDuration, campaign.value.cadence)
  if (isCoverage.value) c.time = ''
  return c
}

const state = reactive({
  email: '',
  name: '',
  language: site.value.lang,
  timezone: 'UTC',
  prayerOption: 'daily' as 'daily' | 'dates',
  commitments: [blankCommitment()] as CommitmentInput[],
  picks: [] as string[],
  siteUpdates: false,
  platformNews: false,
  custom: [] as string[],
  answers: {} as Record<string, string | boolean>,
  turnstile: ''
})
const timezoneOpen = ref(false)
const availableTimezones = timezones()
const timezoneGroups = computed(() => [{
  id: 'timezones',
  items: [state.timezone, ...availableTimezones.filter(timezone => timezone !== state.timezone)].map(timezone => ({
    label: timezone.replaceAll('_', ' '),
    onSelect: () => {
      state.timezone = timezone
      timezoneOpen.value = false
    }
  }))
}])
const pickDates = computed(() => isCoverage.value && (!showPrayerOptions.value || state.prayerOption === 'dates'))
const recurringCommitments = computed(() => {
  if (!pickDates.value) return state.commitments
  if (showPrayerOptions.value || (state.picks.length && state.commitments.length === 1 && !state.commitments[0]?.time)) return []
  return state.commitments
})
const prayerOptions = computed(() => [
  { value: 'daily', label: t('signup.daily_time') },
  { value: 'dates', label: t('signup.dates_and_times') }
])
const sending = ref(false)
const error = ref<string | null>(null)
const step = ref(1)
const stepHeadingId = useId()
const stepHeading = ref<HTMLHeadingElement | null>(null)
const stepTitles = ['signup.commitment_title', 'signup.when_title', 'signup.contact_info']
// Rule errors the server reports that only step 1 can fix; the rest belong to step 2.
const STEP_ONE_FIELDS = ['duration_min', 'frequency', 'days_of_week', 'day_of_month', 'kind']
const showContact = computed(() => !isCoverage.value || step.value === 3)
const selectedDate = ref<string>()
const dateCalendarOpen = ref(false)
const selectedPeriod = ref<number>()
const periodLabels = ['signup.overnight', 'signup.morning', 'signup.afternoon', 'signup.evening']
const slotStyles = {
  open: { label: 'signup.slot_open', class: 'border-stone-300 bg-white text-stone-800' },
  covered: { label: 'signup.slot_covered', class: 'border-stone-300 bg-stone-200 text-stone-800' },
  selected: { label: 'signup.slot_selected', class: 'border-primary bg-primary text-inverted' }
}

watch(step, (current) => {
  if (current === 2 && isCoverage.value && (coverageStatus.value === 'idle' || coverageStatus.value === 'error')) void loadCoverage()
})

const dateOptions = computed(() => {
  if (!coverage.value) return []
  const { start, slotMinutes, days } = coverage.value
  const firstSlot = Date.parse(start)
  const now = Date.now()
  const formatter = new Intl.DateTimeFormat(site.value.lang, { dateStyle: 'full', timeZone: 'UTC' })
  return days.filter(day => firstSlot + (day.to - 1) * slotMinutes * 60_000 >= now)
    .map(day => ({ value: day.date, label: formatter.format(new Date(`${day.date}T00:00:00Z`)) }))
})
const date = computed({
  get: () => dateOptions.value.some(option => option.value === selectedDate.value) ? selectedDate.value : dateOptions.value[0]?.value,
  set: value => { selectedDate.value = value }
})
const dateCalendarValue = computed(() => date.value ? parseDate(date.value) : undefined)
const firstCalendarDate = computed(() => dateOptions.value[0] ? parseDate(dateOptions.value[0].value) : undefined)
const lastCalendarDate = computed(() => {
  const last = dateOptions.value.at(-1)
  return last ? parseDate(last.value) : undefined
})
const selectedDateLabel = computed(() => dateOptions.value.find(option => option.value === date.value)?.label)

function selectCalendarDate(value: DateValue | DateValue[] | { start?: DateValue, end?: DateValue } | null | undefined) {
  if (!value || Array.isArray(value) || !('calendar' in value)) return
  date.value = value.toString()
  dateCalendarOpen.value = false
}
watch(pickDates, () => { selectedPeriod.value = undefined })
const slotOptions = computed(() => {
  const calendar = coverage.value
  if (calendar && !pickDates.value && state.commitments.length) {
    return coverageByTimeOfDay(calendar, state.timezone, new Date()).map(slot => {
      const value = `${String(Math.floor(slot.minute / 60)).padStart(2, '0')}:${String(slot.minute % 60).padStart(2, '0')}`
      const count = slot.minPeople === slot.maxPeople ? n(slot.minPeople) : `${n(slot.minPeople)}–${n(slot.maxPeople)}`
      return { value, count, covered: slot.covered === slot.total, label: formatTime(value, site.value.lang), period: Math.floor(slot.minute / 360) }
    })
  }
  const day = calendar?.days.find(d => d.date === date.value)
  if (!calendar || !day) return []
  const timeZone = state.timezone
  const time = new Intl.DateTimeFormat(site.value.lang, { timeStyle: 'short', timeZone })
  const weekdayTime = new Intl.DateTimeFormat(site.value.lang, { weekday: 'short', hour: 'numeric', minute: '2-digit', timeZone })
  const localDate = new Intl.DateTimeFormat('en-CA', { year: 'numeric', month: '2-digit', day: '2-digit', timeZone })
  const hour = new Intl.DateTimeFormat('en-GB', { hour: 'numeric', hourCycle: 'h23', timeZone })
  return slotsInRange(calendar, day.from, day.to).filter(slot => !slot.past).map(slot => {
    const value = slot.at.toISOString()
    return {
      value,
      count: n(slot.count),
      covered: slot.count > 0,
      label: (localDate.format(slot.at) === day.date ? time : weekdayTime).format(slot.at),
      period: Math.floor(Number(hour.format(slot.at)) / 6)
    }
  })
})
const periods = computed(() => {
  const formatter = new Intl.DateTimeFormat(site.value.lang, { hour: 'numeric', timeZone: 'UTC' })
  return periodLabels.map((label, value) => {
    const start = new Date(Date.UTC(2024, 0, 1, value * 6))
    const end = new Date(Date.UTC(2024, 0, 1, (value + 1) * 6))
    return { label, value, range: `${formatter.format(start)} – ${formatter.format(end)}` }
  }).filter(period => slotOptions.value.some(slot => slot.period === period.value))
})
const activePeriod = computed(() => {
  const preferred = selectedPeriod.value ?? 1
  return periods.value.find(period => period.value === preferred)?.value ?? periods.value[0]?.value
})
const visibleSlots = computed(() => slotOptions.value.filter(slot => slot.period === activePeriod.value))

function slotStyle(slot: { value: string, covered: boolean }) {
  return slotStyles[slotInPrayerBlock(slot.value) ? 'selected' : slot.covered ? 'covered' : 'open']
}

function slotSelected(value: string) {
  return pickDates.value ? state.picks.includes(value) : state.commitments[0]?.time === value
}

// Highlight the slots covered by the chosen duration, while storing only each
// start time and its duration in the signup.
const prayerDuration = computed(() => state.commitments[0]?.duration_min ?? campaign.value.defaultDuration)

function minutesOfDay(time: string) {
  const [hours = 0, minutes = 0] = time.split(':').map(Number)
  return hours * 60 + minutes
}

function slotInPrayerBlock(value: string) {
  if (pickDates.value) {
    const instant = Date.parse(value)
    return state.picks.some(pick => {
      const offset = (instant - Date.parse(pick)) / 60_000
      return offset >= 0 && offset < prayerDuration.value
    })
  }
  const start = state.commitments[0]?.time
  if (!start) return false
  const offset = (minutesOfDay(value) - minutesOfDay(start) + 1440) % 1440
  return offset < prayerDuration.value
}
const turnstile = ref<{ reset: () => void } | null>(null)
const signupEmail = useState<string | null>('pt-signup-email', () => null)
// Signed in to Prayer.Tools on this site: the account's address signs up
// without a confirmation email.
const account = ref<{ email: string, name: string | null } | null>(null)
const useAccount = ref(false)
const signInUrl = computed(() => `/account/sign-in?return=${encodeURIComponent(route.fullPath.split('#')[0]!)}`)
const googleUrl = computed(() => props.form.signIn.google ? `${signInUrl.value}&with=google` : null)
const appleUrl = computed(() => props.form.signIn.apple ? `${signInUrl.value}&with=apple` : null)

// Google / Apple sign-in leaves the page; what was filled in waits in this tab.
const draftKey = computed(() => `pt-signup-draft:${campaign.value.id}`)
const DRAFT_FIELDS = ['email', 'name', 'language', 'timezone', 'commitments', 'picks', 'siteUpdates', 'platformNews', 'custom', 'answers'] as const

function saveDraft() {
  try {
    sessionStorage.setItem(draftKey.value, JSON.stringify({
      ...Object.fromEntries(DRAFT_FIELDS.map(k => [k, state[k]])),
      prayerOption: state.prayerOption,
      step: step.value
    }))
  } catch {
    // storage unavailable
  }
}

function restoreDraft() {
  try {
    const raw = sessionStorage.getItem(draftKey.value)
    if (!raw) return
    sessionStorage.removeItem(draftKey.value)
    const draft = JSON.parse(raw) as Partial<Omit<typeof state, 'prayerOption'>> & { step?: number, prayerOption?: string }
    for (const k of DRAFT_FIELDS) if (draft[k] !== undefined) Object.assign(state, { [k]: draft[k] })
    if (showPrayerOptions.value) {
      state.prayerOption = draft.prayerOption === 'daily' || draft.prayerOption === 'dates'
        ? draft.prayerOption
        : (state.picks.length ? 'dates' : 'daily')
      const previous = state.commitments[0]
      state.commitments = [{ ...blankCommitment(), duration_min: previous?.duration_min ?? campaign.value.defaultDuration, time: previous?.frequency === 'daily' ? previous.time : '', frequency: 'daily' }]
      if (scheduleError()) return
    }
    if (isCoverage.value && (draft.step === 2 || draft.step === 3)) step.value = 3
  } catch {
    // storage unavailable
  }
}

onMounted(async () => {
  state.timezone = browserTimezone()
  const slots = typeof route.query.slots === 'string' ? route.query.slots.split(',') : []
  state.picks = slots.filter(s => !Number.isNaN(Date.parse(s))).slice(0, 100)
  if (isCoverage.value && state.picks.length) {
    state.prayerOption = 'dates'
    if (!showPrayerOptions.value) {
      state.commitments = []
      step.value = 2
    }
  }
  if (props.embedded) return
  restoreDraft()
  const me = await fetchMe()
  if (me?.account) {
    account.value = me.account
    useAccount.value = true
    if (!state.name && me.account.name) state.name = me.account.name
  }
})

function useOtherEmail() {
  useAccount.value = false
}

function addCommitment() {
  state.commitments.push(blankCommitment())
}

function removePick(iso: string) {
  state.picks = state.picks.filter(p => p !== iso)
}

function togglePick(iso: string) {
  if (!pickDates.value) {
    const commitment = state.commitments[0]
    if (commitment) commitment.time = commitment.time === iso ? '' : iso
    return
  }
  if (state.picks.includes(iso)) {
    removePick(iso)
    return
  }
  if (state.picks.length >= 100 || Date.parse(iso) < Date.now()) return
  state.picks = [...state.picks, iso].sort()
}

// Wall-clock time of an instant in the chosen timezone, as HH:MM.
function wallTime(iso: string): string {
  return new Intl.DateTimeFormat('en-GB', { hour: '2-digit', minute: '2-digit', hourCycle: 'h23', timeZone: state.timezone || undefined }).format(new Date(iso))
}

function pickLabel(iso: string): string {
  return new Intl.DateTimeFormat(site.value.lang, { dateStyle: 'medium', timeStyle: 'short', timeZone: state.timezone || undefined }).format(new Date(iso))
}

function frequencyError() {
  if (campaign.value.durationRule === 'required' && state.commitments.some(c => c.duration_min === null)) return 'commitment'
  if (recurringCommitments.value.some(c => c.frequency === 'weekly' && !c.days_of_week.length)) return 'commitment'
}

function scheduleError() {
  if (!recurringCommitments.value.length && !(pickDates.value && state.picks.length)) return 'commitments'
  if (recurringCommitments.value.some(c => !c.time)) return 'time'
}

function contactError() {
  if (!(useAccount.value && account.value) && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(state.email.trim())) return 'email'
  if (props.form.fields.some(f => {
    if (!f.required) return false
    const answer = state.answers[f.key]
    return f.kind === 'checkbox' ? answer !== true : typeof answer !== 'string' || !answer.trim()
  })) return 'required_field'
}

async function showStep(number: number) {
  error.value = null
  step.value = number
  await nextTick()
  stepHeading.value?.focus()
}

async function submit() {
  if (sending.value) return
  error.value = null
  if (step.value === 1 && showPrayerOptions.value && state.commitments[0]) {
    state.commitments[0].frequency = 'daily'
  }
  const invalid = isCoverage.value
    ? (step.value === 1 ? frequencyError() : step.value === 2 ? scheduleError() : contactError())
    : frequencyError() ?? scheduleError() ?? contactError()
  if (invalid) {
    error.value = t(`errors.${invalid}`)
    return
  }
  if (isCoverage.value && step.value < stepTitles.length) {
    await showStep(step.value + 1)
    return
  }
  sending.value = true
  try {
    const commitments: Record<string, unknown>[] = recurringCommitments.value.map(c => ({
      kind: 'recurring',
      frequency: c.frequency,
      days_of_week: c.frequency === 'weekly' || (c.frequency === 'monthly' && !c.day_of_month) ? c.days_of_week : [],
      day_of_month: c.frequency === 'monthly' ? c.day_of_month : null,
      time: c.time,
      duration_min: c.duration_min
    }))
    if (pickDates.value && state.picks.length) {
      commitments.push({ kind: 'dates', dates: state.picks, time: wallTime(state.picks[0]!), duration_min: prayerDuration.value })
    }
    const res = await $fetch<{ ok: true, verify: boolean, referral_code: string | null, time_kept: string | null }>('/api/signup', {
      method: 'POST',
      body: {
        campaign: campaign.value.slug,
        email: useAccount.value && account.value ? account.value.email : state.email,
        name: state.name,
        language: state.language,
        timezone: state.timezone,
        commitments,
        consents: { site_updates: state.siteUpdates, platform_news: state.platformNews, custom: state.custom },
        answers: state.answers,
        referral: typeof route.query.r === 'string' ? route.query.r : null,
        from: typeof route.query.from === 'string' ? route.query.from : null,
        turnstile: state.turnstile
      }
    })
    if (res.referral_code) rememberReferral(site.value.orgId, res.referral_code)
    signupEmail.value = useAccount.value && account.value ? account.value.email : state.email
    // Before a campaign starts there is nothing to pray yet, and an embedded form
    // stays in its frame, so the signup page stays.
    if (campaign.value.state === 'upcoming' || props.embedded) emit('joined', res.verify, res.time_kept)
    else await navigateTo(`${link('pray', [], { lang: state.language })}?joined=1${res.verify ? '&verify=1' : ''}${res.time_kept ? `&kept=${res.time_kept}` : ''}`)
  } catch (err) {
    const data = (err as { data?: { statusMessage?: string, data?: { fields?: string[] } } }).data
    const msg = data?.statusMessage ?? 'generic'
    if (isCoverage.value) {
      if (data?.data?.fields?.some(f => STEP_ONE_FIELDS.includes(f))) await showStep(1)
      else if (['commitment', 'commitments', 'time', 'timezone'].includes(msg)) await showStep(2)
    }
    error.value = t(`errors.${msg}`) === `errors.${msg}` ? t('errors.generic') : t(`errors.${msg}`)
    turnstile.value?.reset()
  } finally {
    sending.value = false
  }
}
</script>

<template>
  <form class="@container" novalidate @submit.prevent="submit">
    <div :class="isCoverage ? 'mx-auto max-w-2xl space-y-6' : 'grid gap-8 @2xl:grid-cols-2 @2xl:gap-10'">
      <div v-if="isCoverage" class="space-y-2">
        <p class="text-sm text-stone-600">{{ t('signup.step_progress', { step: n(step), total: n(stepTitles.length) }) }}</p>
        <div class="grid grid-cols-3 gap-2" aria-hidden="true">
          <span v-for="number in stepTitles.length" :key="number" class="h-1 rounded-full" :class="number <= step ? 'bg-(--brand)' : 'bg-stone-200'" />
        </div>
        <h2 :id="stepHeadingId" ref="stepHeading" tabindex="-1" class="scroll-mt-16 text-lg font-semibold">{{ t(stepTitles[step - 1]!) }}</h2>
      </div>
      <fieldset v-if="!isCoverage || step <= 2" :aria-labelledby="isCoverage ? stepHeadingId : undefined" class="space-y-4">
        <legend v-if="!isCoverage" class="text-lg font-semibold">{{ t('signup.commitment_title') }}</legend>
        <template v-if="step === 1 && showPrayerOptions">
          <CommitmentFields v-if="state.commitments[0] && campaign.durationRule !== 'hidden'" v-model="state.commitments[0]!" :duration-rule="campaign.durationRule" :durations="campaign.durations" :id-prefix="`c0`" :lang="site.lang" section="duration" />
          <fieldset class="space-y-2">
            <legend class="text-sm font-medium">{{ t('commitment.how_often') }}</legend>
            <div v-for="option in prayerOptions" :key="option.value" class="rounded-lg border" :class="state.prayerOption === option.value ? 'border-primary bg-primary/10 ring-1 ring-primary' : 'border-default bg-default'">
              <label class="flex cursor-pointer items-start gap-3 p-3">
                <input v-model="state.prayerOption" type="radio" :name="`${stepHeadingId}-frequency`" :value="option.value" class="mt-0.5 size-4 shrink-0 accent-(--ui-primary)">
                <span class="text-sm">
                  <span class="block font-medium">{{ option.label }}</span>
                </span>
              </label>
            </div>
          </fieldset>
        </template>
        <template v-for="(_, i) in state.commitments" :key="i">
          <div v-if="!showPrayerOptions" class="rounded-lg border border-stone-200 bg-white p-4 space-y-3">
            <CommitmentFields v-model="state.commitments[i]!" :duration-rule="campaign.durationRule" :durations="campaign.durations" :id-prefix="`c${i}`" :lang="site.lang" :cadence="campaign.cadence" :section="!isCoverage ? undefined : step === 2 ? 'time' : 'schedule'" />
            <UButton v-if="step === 1 && (state.commitments.length > 1 || state.picks.length)" variant="link" color="neutral" icon="i-lucide-x" :label="t('commitment.remove')" @click="state.commitments.splice(i, 1)" />
          </div>
        </template>
        <UButton v-if="step === 1 && !showPrayerOptions && (campaign.startMode !== 'join' || !state.commitments.length)" variant="outline" icon="i-lucide-plus" :label="t('signup.add_time')" :ui="{ label: 'whitespace-normal text-start' }" @click="addCommitment" />
        <section v-if="step === 2 && isCoverage" class="space-y-3 rounded-lg border border-stone-200 bg-white p-4">
          <h3 class="font-medium">{{ t(pickDates ? 'signup.pick_slots' : 'signup.pick_time') }}</h3>
          <p v-if="coverageStatus === 'pending' || coverageStatus === 'idle'" role="status">{{ t('common.loading') }}</p>
          <div v-else-if="coverageStatus === 'error'" class="space-y-2">
          <p role="alert">{{ t('errors.generic') }}</p>
          <UButton type="button" variant="outline" color="neutral" icon="i-lucide-refresh-cw" :label="t('common.retry')" @click="loadCoverage()" />
        </div>
          <p v-else-if="!slotOptions.length" role="status">{{ t('signup.no_date_times') }}</p>
          <template v-else>
            <p class="text-sm text-stone-600">{{ t('coverage.times_in', { tz: state.timezone }) }}</p>
            <UFormField v-if="pickDates" :label="t('signup.pick_date')">
              <UPopover v-model:open="dateCalendarOpen" :content="{ align: 'start' }">
                <UButton type="button" variant="outline" color="neutral" icon="i-lucide-calendar" :label="selectedDateLabel ?? t('common.choose')" />
                <template #content>
                  <UCalendar
                    :model-value="dateCalendarValue"
                    :min-value="firstCalendarDate"
                    :max-value="lastCalendarDate"
                    :is-date-unavailable="value => !dateOptions.some(option => option.value === value.toString())"
                    :locale="site.lang"
                    prevent-deselect
                    class="p-2"
                    @update:model-value="selectCalendarDate"
                  />
                </template>
              </UPopover>
            </UFormField>
            <fieldset v-if="periods.length > 1">
              <legend class="mb-1.5 text-sm font-medium">{{ t('signup.time_of_day') }}</legend>
              <div class="grid grid-cols-2 gap-2 sm:grid-cols-4">
                <UButton
                  v-for="period in periods"
                  :key="period.value"
                  type="button"
                  class="min-h-12 justify-center pb-2.5 text-center"
                  :color="activePeriod === period.value ? 'primary' : 'neutral'"
                  :variant="activePeriod === period.value ? 'solid' : 'outline'"
                  :aria-pressed="activePeriod === period.value"
                  @click="selectedPeriod = period.value"
                >
                  <span>
                    <span class="block font-semibold">{{ t(period.label) }}</span>
                    <span class="block text-xs">{{ period.range }}</span>
                  </span>
                </UButton>
              </div>
            </fieldset>
            <ul class="flex flex-wrap gap-x-4 gap-y-1 text-xs text-stone-700">
              <li v-for="style in slotStyles" :key="style.label" class="flex items-center gap-1.5">
                <span aria-hidden="true" class="size-3 rounded-sm border" :class="style.class" />
                {{ t(style.label) }}
              </li>
              <li class="flex items-center gap-1.5">
                <UIcon name="i-lucide-user-round" aria-hidden="true" class="size-3" />
                {{ t('signup.slot_count_key') }}
              </li>
            </ul>
            <div class="grid grid-cols-3 gap-1.5 sm:grid-cols-4" role="group" :aria-label="t('signup.pick_time')">
              <button
                v-for="slot in visibleSlots"
                :key="slot.value"
                type="button"
                class="flex min-h-9 flex-wrap items-center justify-center gap-x-1.5 rounded-md border px-1 py-1 text-center text-xs font-medium tabular-nums sm:text-sm enabled:hover:ring-1 enabled:hover:ring-stone-400 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-(--brand) disabled:opacity-50"
                :class="slotStyle(slot).class"
                :aria-pressed="slotSelected(slot.value)"
                :disabled="pickDates && state.picks.length >= 100 && !slotSelected(slot.value)"
                @click="togglePick(slot.value)"
              >
                <span>{{ slot.label }}</span>
                <span aria-hidden="true" class="inline-flex items-center gap-0.5 rounded bg-current/10 px-1 text-xs">
                  <UIcon name="i-lucide-user-round" class="size-3" />
                  {{ slot.count }}
                </span>
                <span class="sr-only">, {{ t(slotStyle(slot).label) }}, {{ t('coverage.people_in_slot', { n: slot.count }) }}</span>
              </button>
            </div>
          </template>
        </section>
        <div v-if="step === 2 && pickDates && state.picks.length" class="rounded-lg border border-stone-200 bg-white p-4">
          <p class="font-medium">{{ t('signup.picked_times') }}</p>
          <ul class="mt-2 space-y-1">
            <li v-for="p in state.picks" :key="p" class="flex items-center gap-2">
              <span>{{ pickLabel(p) }}</span>
              <UButton size="xs" variant="ghost" color="neutral" icon="i-lucide-x" :aria-label="t('commitment.remove')" @click="removePick(p)" />
            </li>
          </ul>
        </div>
        <div v-if="!isCoverage || step === 2" class="flex flex-wrap items-baseline gap-x-2 text-sm">
          <span class="font-medium">{{ t('signup.timezone') }}</span>
          <UModal v-model:open="timezoneOpen" :title="t('signup.timezone')">
            <UButton type="button" variant="link" class="px-0 underline underline-offset-2" :label="state.timezone.replaceAll('_', ' ')" />
            <template #body>
              <UCommandPalette :groups="timezoneGroups" :fuse="{ resultLimit: availableTimezones.length + 1 }" class="h-72" />
            </template>
          </UModal>
        </div>
      </fieldset>

      <div :class="isCoverage ? 'space-y-6' : 'space-y-8'">
        <fieldset v-if="showContact" :aria-labelledby="isCoverage ? stepHeadingId : undefined" class="space-y-4">
          <legend v-if="!isCoverage" class="text-lg font-semibold">{{ t('signup.contact_info') }}</legend>
          <div v-if="isCoverage" class="space-y-2 rounded-lg border border-stone-200 bg-stone-50 p-4">
            <h3 class="font-semibold">{{ t('signup.schedule_summary') }}</h3>
            <ul v-if="recurringCommitments.length" class="space-y-1 text-sm">
              <li v-for="(commitment, index) in recurringCommitments" :key="index">
                {{ describeRule(commitment, site.lang, t) }}
                <span v-if="commitment.duration_min" class="text-stone-600">· {{ formatMinutes(commitment.duration_min, site.lang) }}</span>
              </li>
            </ul>
            <ul v-if="pickDates && state.picks.length" class="max-h-40 space-y-1 overflow-y-auto text-sm" :tabindex="state.picks.length > 6 ? 0 : undefined">
              <li v-for="pick in state.picks" :key="pick">
                {{ pickLabel(pick) }}
                <span class="text-stone-600">· {{ formatMinutes(prayerDuration, site.lang) }}</span>
              </li>
            </ul>
            <p class="text-xs text-stone-600">{{ t('coverage.times_in', { tz: state.timezone.replaceAll('_', ' ') }) }}</p>
          </div>
          <template v-if="useAccount && account">
            <UAlert color="success" variant="soft" icon="i-lucide-badge-check" :title="t('signup.account_as', { email: account.email })" />
            <UButton variant="link" color="neutral" size="sm" class="px-0" :label="t('signup.use_other_email')" @click="useOtherEmail" />
          </template>
          <template v-else>
            <SignInButtons
              v-if="!embedded && (googleUrl || appleUrl)"
              :google-href="googleUrl"
              :google-label="t('signup.google')"
              :apple-href="appleUrl"
              :apple-label="t('signup.apple')"
              @leave="saveDraft"
            />
            <UFormField :label="t('signup.email')" name="email" required>
              <UInput v-model="state.email" type="email" autocomplete="email" inputmode="email" required class="w-full" />
            </UFormField>
            <p v-if="!account && !embedded" class="text-sm text-stone-600">
              {{ t('signup.sign_in_prompt') }} <a :href="signInUrl" class="underline" @click="saveDraft">{{ t('signup.sign_in') }}</a>
            </p>
          </template>
          <UFormField :label="t('signup.name')" :hint="t('common.optional')" name="name">
            <UInput v-model="state.name" autocomplete="given-name" class="w-full" />
          </UFormField>
          <UFormField v-for="f in form.fields" :key="f.key" :label="f.kind === 'checkbox' ? undefined : f.label" :name="`field-${f.key}`" :required="f.required">
            <UInput v-if="f.kind === 'text'" v-model="(state.answers[f.key] as string)" :required="f.required" class="w-full" :aria-label="f.label" />
            <USelect v-else-if="f.kind === 'select'" v-model="(state.answers[f.key] as string)" :items="f.options.map(o => ({ label: o.label, value: o.key }))" :placeholder="t('common.choose')" class="w-full" :aria-label="f.label" />
            <UCheckbox v-else v-model="(state.answers[f.key] as boolean)" :label="f.label" :required="f.required" />
          </UFormField>
        </fieldset>

        <fieldset v-if="showContact" class="space-y-3">
          <legend class="font-medium">{{ t('signup.consent_title') }}</legend>
          <UCheckbox v-model="state.siteUpdates" :label="t('consent.site_updates', { site: site.name })" />
          <UCheckbox v-model="state.platformNews" :label="t('consent.platform_news')" />
          <UCheckbox
            v-for="o in form.consentOptions"
            :key="o.key"
            :model-value="state.custom.includes(o.key)"
            :label="o.label"
            @update:model-value="v => v ? state.custom.push(o.key) : state.custom.splice(state.custom.indexOf(o.key), 1)"
          />
          <p class="text-xs text-stone-500">{{ t('signup.reminders_note') }}</p>
        </fieldset>

        <div v-if="site.turnstileSiteKey" v-show="showContact">
          <TurnstileWidget ref="turnstile" v-model="state.turnstile" :site-key="site.turnstileSiteKey" />
        </div>

        <UAlert v-if="error" color="error" variant="soft" icon="i-lucide-circle-alert" :title="error" role="alert" />

        <div v-if="isCoverage" class="flex items-center justify-end gap-3">
          <UButton v-if="step > 1" type="button" color="neutral" variant="outline" size="lg" :disabled="sending" :label="t('signup.step_back')" @click="showStep(step - 1)" />
          <UButton type="submit" size="lg" :loading="sending" :label="showContact ? st('landing.signup.title') : t('signup.step_continue')" />
        </div>
        <UButton v-else type="submit" size="xl" block :loading="sending" :label="st('landing.signup.title')" />
      </div>
    </div>
  </form>
</template>
