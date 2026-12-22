<script setup lang="ts">
// The slots of a 24/7 campaign by time of day, with how many people have each:
// `pickDates` picks real slots (`picks`), one date at a time; otherwise one
// time of day for every day of the campaign (`time`).
import { parseDate, type DateValue } from '@internationalized/date'
import { coverageByTimeOfDay, slotsInRange, type CoverageCalendar } from '@prayertools/shared/coverage'
import { formatTime } from '~/utils/commitment'

const props = defineProps<{ url: string, pickDates: boolean, timezone: string, lang: string, duration: number }>()
const picks = defineModel<string[]>('picks', { default: () => [] })
const chosenTime = defineModel<string>('time', { default: '' })
const { t, n } = useI18n()

const MAX_PICKS = 100
const { data: coverage, status: coverageStatus, execute: loadCoverage } = useFetch<CoverageCalendar>(() => props.url, { server: false })

const selectedDate = ref<string>()
const dateCalendarOpen = ref(false)
const selectedPeriod = ref<number>()
const periodLabels = ['signup.overnight', 'signup.morning', 'signup.afternoon', 'signup.evening']
const slotStyles = {
  open: { label: 'signup.slot_open', class: 'border-stone-300 bg-white text-stone-800' },
  covered: { label: 'signup.slot_covered', class: 'border-stone-300 bg-stone-200 text-stone-800' },
  selected: { label: 'signup.slot_selected', class: 'border-primary bg-primary text-inverted' }
}

const dateOptions = computed(() => {
  if (!coverage.value) return []
  const { start, slotMinutes, days } = coverage.value
  const firstSlot = Date.parse(start)
  const now = Date.now()
  const formatter = new Intl.DateTimeFormat(props.lang, { dateStyle: 'full', timeZone: 'UTC' })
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
watch(() => props.pickDates, () => { selectedPeriod.value = undefined })
const slotOptions = computed(() => {
  const calendar = coverage.value
  if (calendar && !props.pickDates) {
    return coverageByTimeOfDay(calendar, props.timezone, new Date()).map(slot => {
      const value = `${String(Math.floor(slot.minute / 60)).padStart(2, '0')}:${String(slot.minute % 60).padStart(2, '0')}`
      const count = slot.minPeople === slot.maxPeople ? n(slot.minPeople) : `${n(slot.minPeople)}–${n(slot.maxPeople)}`
      return { value, count, covered: slot.covered === slot.total, label: formatTime(value, props.lang), period: Math.floor(slot.minute / 360) }
    })
  }
  const day = calendar?.days.find(d => d.date === date.value)
  if (!calendar || !day) return []
  const timeZone = props.timezone
  const time = new Intl.DateTimeFormat(props.lang, { timeStyle: 'short', timeZone })
  const weekdayTime = new Intl.DateTimeFormat(props.lang, { weekday: 'short', hour: 'numeric', minute: '2-digit', timeZone })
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
  const formatter = new Intl.DateTimeFormat(props.lang, { hour: 'numeric', timeZone: 'UTC' })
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
  return props.pickDates ? picks.value.includes(value) : chosenTime.value === value
}

function minutesOfDay(time: string) {
  const [hours = 0, minutes = 0] = time.split(':').map(Number)
  return hours * 60 + minutes
}

// Highlight the slots covered by the chosen duration, while storing only each
// start time and its duration in the signup.
function slotInPrayerBlock(value: string) {
  if (props.pickDates) {
    const instant = Date.parse(value)
    return picks.value.some(pick => {
      const offset = (instant - Date.parse(pick)) / 60_000
      return offset >= 0 && offset < props.duration
    })
  }
  const start = chosenTime.value
  if (!start) return false
  const offset = (minutesOfDay(value) - minutesOfDay(start) + 1440) % 1440
  return offset < props.duration
}

function togglePick(value: string) {
  if (!props.pickDates) {
    chosenTime.value = chosenTime.value === value ? '' : value
    return
  }
  if (picks.value.includes(value)) {
    picks.value = picks.value.filter(p => p !== value)
    return
  }
  if (picks.value.length >= MAX_PICKS || Date.parse(value) < Date.now()) return
  picks.value = [...picks.value, value].sort()
}
</script>

<template>
  <div class="space-y-3">
    <p v-if="coverageStatus === 'pending' || coverageStatus === 'idle'" role="status">{{ t('common.loading') }}</p>
    <div v-else-if="coverageStatus === 'error'" class="space-y-2">
      <p role="alert">{{ t('errors.generic') }}</p>
      <UButton type="button" variant="outline" color="neutral" icon="i-lucide-refresh-cw" :label="t('common.retry')" @click="loadCoverage()" />
    </div>
    <p v-else-if="!slotOptions.length" role="status">{{ t('signup.no_date_times') }}</p>
    <template v-else>
      <p class="text-sm text-stone-600">{{ t('coverage.times_in', { tz: timezone }) }}</p>
      <UFormField v-if="pickDates && coverage && coverage.days.length > 1" :label="t('signup.pick_date')">
        <UPopover v-model:open="dateCalendarOpen" :content="{ align: 'start' }">
          <UButton type="button" variant="outline" color="neutral" icon="i-lucide-calendar" :label="selectedDateLabel ?? t('common.choose')" />
          <template #content>
            <UCalendar
              :model-value="dateCalendarValue"
              :min-value="firstCalendarDate"
              :max-value="lastCalendarDate"
              :is-date-unavailable="value => !dateOptions.some(option => option.value === value.toString())"
              :locale="lang"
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
          :disabled="pickDates && picks.length >= MAX_PICKS && !slotSelected(slot.value)"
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
  </div>
</template>
