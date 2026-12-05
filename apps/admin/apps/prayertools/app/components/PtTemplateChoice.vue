<script setup lang="ts">
// "How do you want to start?": the templates on offer today, each with the
// dates, length and content it fills in, the champion's own templates
// (`withPersonal`), then "Blank campaign" (the generic template).
import { getTemplate, offeredTemplates, suggestedStartDate } from '@prayertools/shared/setup'
import { addDays, daysBetween, todayIn } from '@prayertools/shared/dates'
import type { PtPersonalTemplateOption } from '../composables/usePtCampaignDraft'

const props = defineProps<{ timezone?: string, withPersonal?: boolean, chosen?: boolean }>()
const model = defineModel<string>({ required: true })
const personalId = defineModel<string | null>('personal', { default: null })
const emit = defineEmits<{ choose: [key: string], choosePersonal: [template: PtPersonalTemplateOption] }>()

const today = computed(() => todayIn(props.timezone ?? 'UTC'))
const keys = computed(() => offeredTemplates(today.value))

// What a template fills in, e.g. "Ramadan 2027" with "Feb 8 – Mar 9, 2027", "Daily · 30 days", "Ramadan prayer guides".
const templates = computed(() => keys.value.filter(k => k !== 'generic').map((key) => {
  const t = getTemplate(key)
  const start = suggestedStartDate(key, today.value)
  const days = t.setup.length_days
  const facts: { icon: string, label: string }[] = []
  if (start && days) {
    const label = start === addDays(today.value, 1) ? 'Starts tomorrow' : `${ptFormatDate(start)} – ${ptFormatDate(addDays(start, days - 1))}`
    facts.push({ icon: 'i-lucide-calendar', label })
  }
  if (t.setup.cadence && days) facts.push({ icon: 'i-lucide-repeat', label: `${PT_LABELS.cadence[t.setup.cadence]} · ${days} days` })
  if (PT_LABELS.templateContent[key]) facts.push({ icon: 'i-lucide-book-open', label: PT_LABELS.templateContent[key]! })
  const startsIn = t.seasonal && start ? daysBetween(today.value, start) : null
  return {
    key,
    label: t.seasonal && start ? `${PT_LABELS.template[key] ?? key} ${start.slice(0, 4)}` : PT_LABELS.template[key] ?? key,
    description: PT_LABELS.templateDescription[key],
    facts,
    startsIn: startsIn && startsIn > 0 ? `Starts in ${ptPlural(startsIn, 'day', 'days')}` : null
  }
}))

type PersonalOption = PtPersonalTemplateOption & { role: 'owner' | 'editor' | 'viewer', owner_name: string, libraries: number }
const { data: personal } = useFetch<{ templates: PersonalOption[] }>('/api/pt/campaign-templates', { key: 'pt-campaign-template-choice', immediate: !!props.withPersonal, server: false })
const personalTemplates = computed(() => props.withPersonal ? personal.value?.templates ?? [] : [])

function choose(key: string) {
  model.value = key
  personalId.value = null
  emit('choose', key)
}

function choosePersonal(t: PersonalOption) {
  personalId.value = t.id
  emit('choosePersonal', t)
}

const optionClass = (selected: boolean) => props.chosen && selected ? 'border-(--ui-primary) ring-1 ring-(--ui-primary) bg-(--ui-bg-elevated)' : 'border-(--ui-border) hover:bg-(--ui-bg-elevated)'
</script>

<template>
  <UFormField
    v-if="keys.length > 1 || personalTemplates.length"
    label="How do you want to start?"
    description="A template fills in the dates, length and prayer content for you. You can change anything afterwards."
    :ui="{ label: 'text-base font-semibold', description: 'mb-3' }"
  >
    <div class="space-y-4">
      <div
        v-if="templates.length"
        class="space-y-2"
      >
        <p class="text-xs font-medium uppercase tracking-wide text-(--ui-text-muted)">
          Templates
        </p>
        <div class="space-y-3">
          <button
            v-for="t in templates"
            :key="t.key"
            type="button"
            class="w-full text-start rounded-lg border p-3 transition focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
            :class="optionClass(!personalId && model === t.key)"
            :aria-pressed="chosen && !personalId && model === t.key"
            @click="choose(t.key)"
          >
            <span class="flex items-start gap-2">
              <UIcon
                :name="PT_TEMPLATE_ICONS[t.key] ?? 'i-lucide-sparkles'"
                class="size-5 shrink-0 text-(--ui-primary) mt-0.5"
              />
              <span class="flex-1 min-w-0">
                <span class="flex items-center justify-between gap-2">
                  <span class="font-medium">{{ t.label }}</span>
                  <span
                    v-if="t.startsIn"
                    class="shrink-0 rounded-full border border-(--ui-primary)/45 bg-(--ui-primary)/10 px-2 py-0.5 text-xs text-(--ui-primary)"
                  >{{ t.startsIn }}</span>
                </span>
                <span class="block text-sm text-(--ui-text-muted) mt-0.5">{{ t.description }}</span>
                <span class="flex flex-wrap gap-1.5 mt-2">
                  <span
                    v-for="f in t.facts"
                    :key="f.label"
                    class="inline-flex items-center gap-1 rounded-full border border-(--ui-border) px-2 py-0.5 text-xs text-(--ui-text-muted)"
                  >
                    <UIcon
                      :name="f.icon"
                      class="size-3.5 shrink-0"
                    />{{ f.label }}
                  </span>
                </span>
              </span>
            </span>
          </button>
        </div>
      </div>
      <div
        v-if="personalTemplates.length"
        class="space-y-2"
      >
        <p class="text-sm font-medium text-(--ui-text-muted)">
          Your templates <InfoTip text="Templates you saved from a campaign, and those shared with you. A campaign started from one takes its answers, landing page, end-of-campaign message, call to action and libraries." />
        </p>
        <div class="grid sm:grid-cols-2 gap-3">
          <button
            v-for="t in personalTemplates"
            :key="t.id"
            type="button"
            class="text-start rounded-lg border p-3 transition focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
            :class="optionClass(personalId === t.id)"
            :aria-pressed="personalId === t.id"
            @click="choosePersonal(t)"
          >
            <span class="flex items-center gap-2">
              <UIcon
                name="i-lucide-bookmark"
                class="size-5 shrink-0 text-(--ui-primary)"
              />
              <span class="font-medium">{{ t.name }}</span>
            </span>
            <span class="block text-sm text-(--ui-text-muted) mt-1">
              {{ ptPlural(t.libraries, 'library', 'libraries') }}<template v-if="t.role !== 'owner'"> · from {{ t.owner_name }}</template>
            </span>
          </button>
        </div>
      </div>
      <USeparator label="or" />
      <button
        type="button"
        class="w-full text-start rounded-lg border p-3 transition focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
        :class="optionClass(!personalId && model === 'generic')"
        :aria-pressed="chosen && !personalId && model === 'generic'"
        @click="choose('generic')"
      >
        <span class="flex items-center gap-2">
          <UIcon
            name="i-lucide-square-dashed"
            class="size-5 shrink-0 text-(--ui-primary)"
          />
          <span class="font-medium">Blank campaign</span>
        </span>
        <span class="block text-sm text-(--ui-text-muted) mt-1 ps-7">{{ PT_LABELS.templateDescription.generic }}</span>
      </button>
    </div>
  </UFormField>
</template>
