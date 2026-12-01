<script setup lang="ts">
import type { SignupFormView } from '~~/shared/view'
import { coverageByTimeOfDay, slotsInRange, type CoverageCalendar } from '@prayertools/shared/coverage'
import { languageFlag } from '@prayertools/shared/languages'
import { browserTimezone, formatTime, newCommitment, timezones, type CommitmentInput } from '~/utils/commitment'

// `embedded`: inside another website's frame, where this site's cookies are not
// sent, so sign-in is left out and a finished signup stays on the form.
const props = defineProps<{ form: SignupFormView, embedded?: boolean }>()
const emit = defineEmits<{ joined: [verify: boolean] }>()
const { site, link, st } = useSite()
const { t, n } = useI18n()
const route = useRoute()

const campaign = computed(() => site.value.campaign!)
const tzItems = timezones()
const isCoverage = computed(() => campaign.value.goal === 'coverage')
const showPrayerOptions = computed(() => isCoverage.value && campaign.value.cadence !== 'monthly')
const defaultReminderTime = '07:00'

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
  prayerOption: 'daily' as 'daily' | 'weekly' | 'flexible',
  commitments: [blankCommitment()] as CommitmentInput[],
  picks: [] as string[],
  siteUpdates: false,
  platformNews: false,
  custom: [] as string[],
  answers: {} as Record<string, string | boolean>,
  turnstile: ''
})
const recurringCommitments = computed(() => state.picks.length && state.commitments.length === 1 && !state.commitments[0]?.time
  ? []
  : state.commitments)
const flexible = computed(() => showPrayerOptions.value && state.prayerOption === 'flexible')
const prayerOptions = computed(() => [
  { value: 'daily', label: t('signup.path_daily'), description: t('signup.path_daily_help') },
  { value: 'weekly', label: t('signup.path_weekly') },
  { value: 'flexible', label: t('signup.path_flexible'), description: t('signup.path_flexible_help', { time: formatTime(defaultReminderTime, site.value.lang) }) }
])
const sending = ref(false)
const error = ref<string | null>(null)
const step = ref(1)
const stepHeadingId = useId()
const stepHeading = ref<HTMLHeadingElement | null>(null)
const stepTitles = ['signup.commitment_title', 'signup.when_title', 'signup.contact_info']
const selectedDate = ref<string>()
const selectedPeriod = ref<number>()
const pickDates = ref(!showPrayerOptions.value)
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
watch([date, pickDates], () => { selectedPeriod.value = undefined })
const slotOptions = computed(() => {
  const calendar = coverage.value
  const commitment = state.commitments[0]
  if (calendar && !pickDates.value && commitment) {
    const weekdays = commitment.frequency === 'weekly' ? commitment.days_of_week : []
    return coverageByTimeOfDay(calendar, state.timezone, new Date(), weekdays).map(slot => {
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
const DRAFT_FIELDS = ['email', 'name', 'language', 'timezone', 'prayerOption', 'commitments', 'picks', 'siteUpdates', 'platformNews', 'custom', 'answers'] as const

function saveDraft() {
  try {
    sessionStorage.setItem(draftKey.value, JSON.stringify({
      ...Object.fromEntries(DRAFT_FIELDS.map(k => [k, state[k]])),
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
    const draft = JSON.parse(raw) as Partial<typeof state> & { step?: number }
    for (const k of DRAFT_FIELDS) if (draft[k] !== undefined) Object.assign(state, { [k]: draft[k] })
    if (draft.step === 2 || draft.step === 3) step.value = 3
  } catch {
    // storage unavailable
  }
}

onMounted(async () => {
  state.timezone = browserTimezone()
  const slots = typeof route.query.slots === 'string' ? route.query.slots.split(',') : []
  state.picks = slots.filter(s => !Number.isNaN(Date.parse(s))).slice(0, 100)
  if (state.picks.length) {
    state.commitments = []
    pickDates.value = true
    step.value = 2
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

const languageItems = computed(() => site.value.languages.map(l => ({ label: l.native, value: l.code, icon: languageFlag(l.code) })))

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
  if (campaign.value.durationRule === 'required' && state.commitments.some((c, i) => (!flexible.value || i === 0) && c.duration_min === null)) return 'commitment'
  if (!flexible.value && recurringCommitments.value.some(c => c.frequency === 'weekly' && !c.days_of_week.length)) return 'commitment'
}

function scheduleError() {
  if (!recurringCommitments.value.length && !state.picks.length) return 'commitments'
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

async function continueWithoutTime() {
  state.prayerOption = 'flexible'
  await showStep(3)
}

async function submit() {
  if (sending.value) return
  error.value = null
  if (step.value === 1 && showPrayerOptions.value && state.commitments[0] && !flexible.value) {
    state.commitments[0].frequency = state.prayerOption === 'weekly' ? 'weekly' : 'daily'
  }
  const invalid = step.value === 1 ? frequencyError() : step.value === 2 ? scheduleError() : contactError()
  if (invalid) {
    error.value = t(`errors.${invalid}`)
    return
  }
  if (step.value < stepTitles.length) {
    await showStep(flexible.value ? 3 : step.value + 1)
    return
  }
  sending.value = true
  try {
    const commitments: Record<string, unknown>[] = flexible.value ? [{
      kind: 'recurring', frequency: 'daily', time: defaultReminderTime, reminder_only: true,
      duration_min: prayerDuration.value
    }] : recurringCommitments.value.map(c => ({
      kind: 'recurring',
      frequency: c.frequency,
      days_of_week: c.frequency === 'weekly' || (c.frequency === 'monthly' && !c.day_of_month) ? c.days_of_week : [],
      day_of_month: c.frequency === 'monthly' ? c.day_of_month : null,
      time: c.time,
      duration_min: c.duration_min
    }))
    if (!flexible.value && state.picks.length) {
      commitments.push({ kind: 'dates', dates: state.picks, time: wallTime(state.picks[0]!), duration_min: prayerDuration.value })
    }
    const res = await $fetch<{ ok: true, verify: boolean, referral_code: string | null }>('/api/signup', {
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
    if (campaign.value.state === 'upcoming' || props.embedded) emit('joined', res.verify)
    else await navigateTo(`${link('pray', [], { lang: state.language })}?joined=1${res.verify ? '&verify=1' : ''}`)
  } catch (err) {
    const msg = (err as { data?: { statusMessage?: string } }).data?.statusMessage ?? 'generic'
    if (!flexible.value && ['commitment', 'commitments', 'time', 'timezone'].includes(msg)) await showStep(2)
    error.value = t(`errors.${msg}`) === `errors.${msg}` ? t('errors.generic') : t(`errors.${msg}`)
    turnstile.value?.reset()
  } finally {
    sending.value = false
  }
}
</script>

<template>
  <form class="mx-auto max-w-2xl space-y-6" novalidate @submit.prevent="submit">
    <div class="space-y-2">
      <p class="text-sm text-stone-600">{{ t('signup.step_progress', { step: n(step), total: n(stepTitles.length) }) }}</p>
      <div class="grid grid-cols-3 gap-2" aria-hidden="true">
        <span v-for="number in stepTitles.length" :key="number" class="h-1 rounded-full" :class="number <= step ? 'bg-(--brand)' : 'bg-stone-200'" />
      </div>
      <h2 :id="stepHeadingId" ref="stepHeading" tabindex="-1" class="scroll-mt-16 text-lg font-semibold">{{ t(stepTitles[step - 1]!) }}</h2>
    </div>
    <fieldset v-if="step <= 2" :aria-labelledby="stepHeadingId" class="space-y-4">
      <template v-if="step === 1 && showPrayerOptions">
        <CommitmentFields v-if="state.commitments[0] && campaign.durationRule !== 'hidden'" v-model="state.commitments[0]!" :duration-rule="campaign.durationRule" :durations="campaign.durations" :id-prefix="`c0`" :lang="site.lang" section="duration" />
        <fieldset class="space-y-2">
          <legend class="text-sm font-medium">{{ t('commitment.how_often') }}</legend>
          <URadioGroup v-model="state.prayerOption" :items="prayerOptions" variant="card" />
        </fieldset>
      </template>
      <template v-for="(_, i) in state.commitments" :key="i">
        <div v-if="!flexible && (!showPrayerOptions || i > 0 || (step === 1 && state.prayerOption === 'weekly'))" class="rounded-lg border border-stone-200 bg-white p-4 space-y-3">
          <CommitmentFields v-model="state.commitments[i]!" :duration-rule="campaign.durationRule" :durations="campaign.durations" :id-prefix="`c${i}`" :lang="site.lang" :cadence="campaign.cadence" :section="step === 2 ? 'time' : showPrayerOptions && i === 0 ? 'weekdays' : 'schedule'" />
          <UButton v-if="step === 1 && (state.commitments.length > 1 || state.picks.length)" variant="link" color="neutral" icon="i-lucide-x" :label="t('commitment.remove')" @click="state.commitments.splice(i, 1)" />
        </div>
      </template>
      <UButton v-if="step === 1 && !flexible && (campaign.startMode !== 'join' || !state.commitments.length)" variant="soft" icon="i-lucide-plus" :label="t('signup.add_time')" :ui="{ label: 'whitespace-normal text-start' }" @click="addCommitment" />
      <section v-if="step === 2 && isCoverage" class="space-y-3 rounded-lg border border-stone-200 bg-white p-4">
        <h3 class="font-medium">{{ t(pickDates ? 'signup.pick_slots' : 'signup.pick_time') }}</h3>
        <UButton v-if="showPrayerOptions && state.commitments.length" type="button" variant="link" :label="t(pickDates ? 'signup.pick_time' : 'signup.pick_slots')" @click="pickDates = !pickDates" />
        <p v-if="coverageStatus === 'pending' || coverageStatus === 'idle'" role="status">{{ t('common.loading') }}</p>
        <p v-else-if="coverageStatus === 'error'" role="alert">{{ t('errors.generic') }}</p>
        <p v-else-if="!slotOptions.length" role="status">{{ t('signup.no_date_times') }}</p>
        <template v-else>
          <p class="text-sm text-stone-600">{{ t('coverage.times_in', { tz: state.timezone }) }}</p>
          <UFormField v-if="pickDates" :label="t('signup.pick_date')">
            <USelect v-model="date" :items="dateOptions" class="w-full sm:max-w-xs" />
          </UFormField>
          <fieldset v-if="periods.length > 1">
            <legend class="mb-1.5 text-sm font-medium">{{ t('signup.time_of_day') }}</legend>
            <div class="grid grid-cols-2 gap-2 sm:grid-cols-4">
              <UButton
                v-for="period in periods"
                :key="period.value"
                type="button"
                class="min-h-12 justify-center text-center"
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
      <div v-if="step === 2 && state.picks.length" class="rounded-lg border border-stone-200 bg-white p-4">
        <p class="font-medium">{{ t('signup.picked_times') }}</p>
        <ul class="mt-2 space-y-1">
          <li v-for="p in state.picks" :key="p" class="flex items-center gap-2">
            <span>{{ pickLabel(p) }}</span>
            <UButton size="xs" variant="ghost" color="neutral" icon="i-lucide-x" :aria-label="t('commitment.remove')" @click="removePick(p)" />
          </li>
        </ul>
      </div>
      <UFormField v-if="step === 2" :label="t('signup.timezone')" name="timezone">
        <USelectMenu v-model="state.timezone" :items="tzItems" class="w-full" />
      </UFormField>
      <div v-if="step === 2 && showPrayerOptions" class="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-stone-200 bg-stone-50 p-4">
        <div>
          <p class="font-semibold">{{ t('signup.time_slot_unavailable') }}</p>
          <p class="text-sm text-stone-600">{{ t('signup.path_flexible_help', { time: formatTime(defaultReminderTime, site.lang) }) }}</p>
        </div>
        <UButton type="button" variant="outline" size="lg" class="min-h-11" :ui="{ label: 'whitespace-normal text-start' }" :label="t('signup.continue_without_time')" @click="continueWithoutTime" />
      </div>
    </fieldset>

    <fieldset v-else :aria-labelledby="stepHeadingId" class="space-y-4">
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
      <UFormField v-if="languageItems.length > 1" :label="t('signup.language')" name="language">
        <USelect v-model="state.language" :items="languageItems" :icon="languageFlag(state.language)" class="w-full" />
      </UFormField>
      <UFormField v-for="f in form.fields" :key="f.key" :label="f.kind === 'checkbox' ? undefined : f.label" :name="`field-${f.key}`" :required="f.required">
        <UInput v-if="f.kind === 'text'" v-model="(state.answers[f.key] as string)" :required="f.required" class="w-full" :aria-label="f.label" />
        <USelect v-else-if="f.kind === 'select'" v-model="(state.answers[f.key] as string)" :items="f.options.map(o => ({ label: o.label, value: o.key }))" :placeholder="t('common.choose')" class="w-full" :aria-label="f.label" />
        <UCheckbox v-else v-model="(state.answers[f.key] as boolean)" :label="f.label" :required="f.required" />
      </UFormField>
    </fieldset>

    <fieldset v-if="step === 3" class="space-y-3">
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

    <div v-if="site.turnstileSiteKey" v-show="step === 3">
      <TurnstileWidget ref="turnstile" v-model="state.turnstile" :site-key="site.turnstileSiteKey" />
    </div>

    <UAlert v-if="error" color="error" variant="soft" icon="i-lucide-circle-alert" :title="error" role="alert" />

    <div class="flex items-center justify-end gap-3">
      <UButton v-if="step > 1" type="button" color="neutral" variant="outline" size="lg" :disabled="sending" :label="t('signup.step_back')" @click="showStep(flexible ? 1 : step - 1)" />
      <UButton type="submit" size="lg" :loading="sending" :label="step === stepTitles.length ? st('landing.signup.title') : t('signup.step_continue')" />
    </div>
  </form>
</template>
