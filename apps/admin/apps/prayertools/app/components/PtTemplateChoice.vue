<script setup lang="ts">
// "What is this campaign for?": each purpose presets a template from those on
// offer today; a purpose with several (seasons) lists them with their dates.
// With `withPersonal`, the champion's own templates and those shared with them follow.
import { CAMPAIGN_PURPOSES, getTemplate, offeredTemplates, suggestedStartDate, type CampaignPurpose } from '@prayertools/shared/setup'
import { addDays, todayIn } from '@prayertools/shared/dates'
import type { PtPersonalTemplateOption } from '../composables/usePtCampaignDraft'

const props = defineProps<{ timezone?: string, withPersonal?: boolean }>()
const model = defineModel<string>({ required: true })
const purpose = defineModel<CampaignPurpose | null>('purpose', { default: null })
const personalId = defineModel<string | null>('personal', { default: null })
const emit = defineEmits<{ choose: [key: string], choosePersonal: [template: PtPersonalTemplateOption] }>()

const today = computed(() => todayIn(props.timezone ?? 'UTC'))
const purposes = computed(() => {
  const keys = offeredTemplates(today.value)
  return CAMPAIGN_PURPOSES
    .map(p => ({ key: p, templates: keys.filter(k => getTemplate(k).purpose === p) }))
    .filter(p => p.templates.length)
})

// A dated template's next dates and length, e.g. "Ramadan 2027", "Feb 8 – Mar 9, 2027 · 30 days".
function templateOption(key: string) {
  const start = suggestedStartDate(key, today.value)
  const days = getTemplate(key).setup.length_days
  const label = PT_LABELS.template[key] ?? key
  if (!start || !days) return { key, label, detail: PT_LABELS.templateDescription[key] ?? '' }
  return {
    key,
    label: getTemplate(key).purpose === 'season' ? `${label} ${start.slice(0, 4)}` : label,
    detail: `${ptFormatDate(start)} – ${ptFormatDate(addDays(start, days - 1))} · ${days} days`
  }
}

type PersonalOption = PtPersonalTemplateOption & { role: 'owner' | 'editor' | 'viewer', owner_name: string, libraries: number }
const { data: personal } = useFetch<{ templates: PersonalOption[] }>('/api/pt/campaign-templates', { key: 'pt-campaign-template-choice', immediate: !!props.withPersonal, server: false })
const personalTemplates = computed(() => props.withPersonal ? personal.value?.templates ?? [] : [])

function choose(key: string) {
  model.value = key
  purpose.value = getTemplate(key).purpose
  personalId.value = null
  emit('choose', key)
}

// A purpose keeps its chosen template, or starts on its first.
function choosePurpose(p: { key: CampaignPurpose, templates: string[] }) {
  if (purpose.value === p.key && !personalId.value && p.templates.includes(model.value)) return
  choose(p.templates[0]!)
}

function choosePersonal(t: PersonalOption) {
  personalId.value = t.id
  purpose.value = null
  emit('choosePersonal', t)
}

const chosenPurpose = (p: CampaignPurpose) => !personalId.value && purpose.value === p
const optionClass = (selected: boolean) => selected ? 'border-(--ui-primary) ring-1 ring-(--ui-primary) bg-(--ui-bg-elevated)' : 'border-(--ui-border) hover:bg-(--ui-bg-elevated)'
</script>

<template>
  <UFormField
    label="What is this campaign for?"
    description="Your answer fills in what it can. You can change any of it below."
    :ui="{ label: 'text-base font-semibold', description: 'mb-3' }"
  >
    <div class="space-y-4">
      <div class="space-y-3">
        <div
          v-for="p in purposes"
          :key="p.key"
          class="rounded-lg border transition"
          :class="optionClass(chosenPurpose(p.key))"
        >
          <button
            type="button"
            class="w-full text-start p-3 rounded-lg focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
            :aria-pressed="chosenPurpose(p.key)"
            @click="choosePurpose(p)"
          >
            <span class="flex items-center gap-2">
              <UIcon
                :name="PT_PURPOSE_ICONS[p.key] ?? 'i-lucide-sparkles'"
                class="size-5 shrink-0 text-(--ui-primary)"
              />
              <span class="font-medium">{{ PT_LABELS.purpose[p.key] }}</span>
            </span>
            <span class="block text-sm text-(--ui-text-muted) mt-1 ps-7">{{ PT_LABELS.purposeDescription[p.key] }}</span>
          </button>
          <div
            v-if="chosenPurpose(p.key) && (p.key === 'season' || p.templates.length > 1)"
            class="grid sm:grid-cols-2 gap-2 px-3 pb-3 ps-10"
          >
            <button
              v-for="t in p.templates.map(templateOption)"
              :key="t.key"
              type="button"
              class="text-start rounded-md border px-3 py-2 transition focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
              :class="optionClass(model === t.key)"
              :aria-pressed="model === t.key"
              @click="choose(t.key)"
            >
              <span class="block text-sm font-medium">{{ t.label }}</span>
              <span class="block text-xs text-(--ui-text-muted)">{{ t.detail }}</span>
            </button>
          </div>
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
    </div>
  </UFormField>
</template>
