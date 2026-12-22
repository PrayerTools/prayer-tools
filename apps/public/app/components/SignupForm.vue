<script setup lang="ts">
import type { SignupFormView } from '~~/shared/view'
import { browserTimezone, describeRule, formatMinutes, formatPrayerTime, newCommitment, timezones, wallTime, type CommitmentInput } from '~/utils/commitment'

// `embedded`: inside another website's frame, where this site's cookies are not
// sent, so sign-in is left out and a finished signup stays on the form.
const props = defineProps<{ form: SignupFormView, embedded?: boolean }>()
const emit = defineEmits<{ joined: [verify: boolean] }>()
const { site, link, st, fullDate } = useSite()
const { t, n } = useI18n()
const route = useRoute()

const campaign = computed(() => site.value.campaign!)
const isCoverage = computed(() => campaign.value.goal === 'coverage')
// A campaign that runs on one day only never asks how often: 24/7 campaigns
// pick slots of that day, the others a time.
const onlyDay = computed(() => campaign.value.onlyDay)
// Before the campaign starts, the line above the form names the day.
const showDay = computed(() => !!onlyDay.value && campaign.value.state !== 'upcoming')
const showPrayerOptions = computed(() => isCoverage.value && campaign.value.cadence !== 'monthly' && !onlyDay.value)

function blankCommitment(): CommitmentInput {
  const c = newCommitment(campaign.value.durationRule, campaign.value.defaultDuration, campaign.value.cadence, onlyDay.value)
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
  if (showPrayerOptions.value || onlyDay.value || (state.picks.length && state.commitments.length === 1 && !state.commitments[0]?.time)) return []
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
// The steps of a 24/7 signup. On a one-day campaign the length and the slots share a step.
type Step = 'commitment' | 'when' | 'contact'
const steps = computed<Step[]>(() => onlyDay.value ? ['when', 'contact'] : ['commitment', 'when', 'contact'])
const stepTitles: Record<Step, string> = { commitment: 'signup.commitment_title', when: 'signup.when_title', contact: 'signup.contact_info' }
const currentStep = computed(() => steps.value[step.value - 1]!)
// Rule errors the server reports that only the commitment step can fix; the rest belong to the slots.
const COMMITMENT_FIELDS = ['duration_min', 'frequency', 'days_of_week', 'day_of_month', 'kind']
const showContact = computed(() => !isCoverage.value || currentStep.value === 'contact')
const prayerDuration = computed(() => state.commitments[0]?.duration_min ?? campaign.value.defaultDuration)
const dailyTime = computed({
  get: () => state.commitments[0]?.time ?? '',
  set: (time) => { if (state.commitments[0]) state.commitments[0].time = time }
})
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
    if (onlyDay.value && scheduleError()) return
    if (isCoverage.value && (draft.step === 2 || draft.step === 3)) step.value = steps.value.length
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
    if (!showPrayerOptions.value && !onlyDay.value) {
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

function pickLabel(iso: string): string {
  if (onlyDay.value) return formatPrayerTime(iso, state.timezone, site.value.lang)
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
  if (currentStep.value === 'commitment' && showPrayerOptions.value && state.commitments[0]) {
    state.commitments[0].frequency = 'daily'
  }
  const invalid = isCoverage.value
    ? (currentStep.value === 'commitment' ? frequencyError() : currentStep.value === 'when' ? frequencyError() ?? scheduleError() : contactError())
    : frequencyError() ?? scheduleError() ?? contactError()
  if (invalid) {
    error.value = t(`errors.${invalid}`)
    return
  }
  if (isCoverage.value && step.value < steps.value.length) {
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
      commitments.push({ kind: 'dates', dates: state.picks, time: wallTime(state.picks[0]!, state.timezone), duration_min: prayerDuration.value })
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
    const data = (err as { data?: { statusMessage?: string, data?: { fields?: string[] } } }).data
    const msg = data?.statusMessage ?? 'generic'
    if (isCoverage.value) {
      if (data?.data?.fields?.some(f => COMMITMENT_FIELDS.includes(f))) await showStep(1)
      else if (['commitment', 'commitments', 'time', 'timezone'].includes(msg)) await showStep(steps.value.indexOf('when') + 1)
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
        <p class="text-sm text-stone-600">{{ t('signup.step_progress', { step: n(step), total: n(steps.length) }) }}</p>
        <div class="grid gap-2" :class="onlyDay ? 'grid-cols-2' : 'grid-cols-3'" aria-hidden="true">
          <span v-for="number in steps.length" :key="number" class="h-1 rounded-full" :class="number <= step ? 'bg-(--brand)' : 'bg-stone-200'" />
        </div>
        <h2 :id="stepHeadingId" ref="stepHeading" tabindex="-1" class="scroll-mt-16 text-lg font-semibold">{{ t(stepTitles[currentStep]) }}</h2>
        <p v-if="showDay && currentStep === 'when'" class="font-medium">{{ fullDate(onlyDay!) }}</p>
      </div>
      <fieldset v-if="!isCoverage || currentStep !== 'contact'" :aria-labelledby="isCoverage ? stepHeadingId : undefined" class="space-y-4">
        <legend v-if="!isCoverage" class="text-lg font-semibold">{{ t('signup.commitment_title') }}</legend>
        <p v-if="!isCoverage && showDay" class="font-medium">{{ fullDate(onlyDay!) }}</p>
        <template v-if="isCoverage && step === 1 && (showPrayerOptions || onlyDay)">
          <CommitmentFields v-if="state.commitments[0] && campaign.durationRule !== 'hidden'" v-model="state.commitments[0]!" :duration-rule="campaign.durationRule" :durations="campaign.durations" :id-prefix="`c0`" :lang="site.lang" section="duration" />
          <fieldset v-if="showPrayerOptions" class="space-y-2">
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
          <div v-if="!showPrayerOptions && !(isCoverage && onlyDay)" class="rounded-lg border border-stone-200 bg-white p-4 space-y-3">
            <CommitmentFields v-model="state.commitments[i]!" :duration-rule="campaign.durationRule" :durations="campaign.durations" :id-prefix="`c${i}`" :lang="site.lang" :cadence="campaign.cadence" :only-day="!!onlyDay" :section="!isCoverage ? undefined : step === 2 ? 'time' : 'schedule'" />
            <UButton v-if="step === 1 && (state.commitments.length > 1 || state.picks.length)" variant="link" color="neutral" icon="i-lucide-x" :label="t('commitment.remove')" @click="state.commitments.splice(i, 1)" />
          </div>
        </template>
        <UButton v-if="step === 1 && !showPrayerOptions && !(isCoverage && onlyDay) && (campaign.startMode !== 'join' || !state.commitments.length)" variant="outline" icon="i-lucide-plus" :label="t('signup.add_time')" :ui="{ label: 'whitespace-normal text-start' }" @click="addCommitment" />
        <section v-if="isCoverage && currentStep === 'when'" class="space-y-3 rounded-lg border border-stone-200 bg-white p-4">
          <h3 class="font-medium">{{ t(pickDates && !onlyDay ? 'signup.pick_slots' : 'signup.pick_time') }}</h3>
          <p v-if="onlyDay" class="text-sm text-stone-600">{{ t('signup.pick_one_or_more') }}</p>
          <SlotPicker v-model:picks="state.picks" v-model:time="dailyTime" :url="`/api/coverage.json?campaign=${campaign.id}`" :pick-dates="pickDates" :timezone="state.timezone" :lang="site.lang" :duration="prayerDuration" />
        </section>
        <div v-if="isCoverage && currentStep === 'when' && pickDates && state.picks.length" class="rounded-lg border border-stone-200 bg-white p-4">
          <p class="font-medium">{{ t(onlyDay ? 'manage.times' : 'signup.picked_times') }}</p>
          <ul class="mt-2 space-y-1">
            <li v-for="p in state.picks" :key="p" class="flex items-center gap-2">
              <span>{{ pickLabel(p) }}</span>
              <UButton size="xs" variant="ghost" color="neutral" icon="i-lucide-x" :aria-label="t('commitment.remove')" @click="removePick(p)" />
            </li>
          </ul>
        </div>
        <div v-if="!isCoverage || currentStep === 'when'" class="flex flex-wrap items-baseline gap-x-2 text-sm">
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
