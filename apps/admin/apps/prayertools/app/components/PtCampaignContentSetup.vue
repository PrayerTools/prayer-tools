<script setup lang="ts">
// A campaign's prayer content while it is set up: how often there is new
// content, how many entries each person goes through (personal-start
// campaigns without an end), what is in the campaign, and adding or removing a
// library or adding content of one's own. Emits `changed` after the campaign
// itself is saved, and `added` after a library is added or removed. The `after-libraries` slot follows
// the campaign's content.
// `save()` adds the campaign's own content when that is the choice; the
// wizard calls it on Continue.
import type { SetupState } from './PtSetupForm.vue'
import { todayIn } from '@prayertools/shared/dates'
import { contentTemplateKey, monthlyStartDate } from '@prayertools/shared/setup'

const props = defineProps<{
  campaign: { id: string, cadence: SetupState['cadence'], goal: SetupState['goal'], timezone: string, start_mode: SetupState['start_mode'], start_date: string | null, end_mode: SetupState['end_mode'], end_date: string | null, length_days: number | null }
  templateKey: string
}>()
const emit = defineEmits<{ changed: [], added: [] }>()

const { data: site } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()
const confirmAction = useConfirm()

type CampaignContent = { siteLibraryId: string, libraryId: string | null, title: string, entryCount: number, missingLanguages: string[] }
const { data: content, refresh: refreshContent } = useFetch<{ libraries: CampaignContent[] }>('/api/pt/content', {
  query: computed(() => ({ campaign: props.campaign.id })),
  key: computed(() => `pt-setup-content-${props.campaign.id}`)
})
async function useLibrary(libraryId: string) {
  try {
    await $fetch('/api/pt/content/libraries', { method: 'POST', body: { campaignId: props.campaign.id, libraryId } })
    await refreshContent()
    emit('added')
    toast.ok('Added to your campaign')
  } catch (err) {
    toast.fail(err)
  }
}
// The site keeps its copy of a removed library, with any edits, in case it is added again.
async function removeLibrary(libraryId: string) {
  const l = content.value?.libraries.find(x => x.libraryId === libraryId)
  if (l) await removeContent(l)
}
// Own content has no catalog entry to add it back from, so removing it asks first.
async function removeOwn(l: CampaignContent) {
  if (!await confirmAction({
    title: 'Remove your own content?',
    description: l.entryCount
      ? `Its ${l.entryCount} entries are removed from this campaign and can't be added back.`
      : 'It is removed from this campaign.',
    confirmLabel: 'Remove'
  })) return
  await removeContent(l)
}
async function removeContent(l: CampaignContent) {
  try {
    await $fetch(`/api/pt/content/libraries/${l.siteLibraryId}`, { method: 'DELETE', query: { campaign: props.campaign.id } })
    await refreshContent()
    emit('added')
    toast.ok('Removed from your campaign')
  } catch (err) {
    toast.fail(err)
  }
}

const cadence = ref(props.campaign.cadence)
watch(() => props.campaign.cadence, (c) => {
  cadence.value = c
})
const cadenceOpen = computed(() => {
  if (!meta.value) return false
  const t = meta.value.templates.find(x => x.key === props.templateKey)
  return !t || t.open.includes('cadence')
})
// 24/7 coverage isn't offered on monthly campaigns, and a short campaign can't run weekly or monthly.
const cadenceItems = computed(() => PT_CADENCE_ITEMS.map(i => ({ ...i, disabled: (i.value === 'monthly' && props.campaign.goal === 'coverage') || (i.value !== cadence.value && ptCadenceTooShort(props.campaign, i.value as SetupState['cadence'])) })))
const savingCadence = ref(false)
async function saveCadence(next: SetupState['cadence']) {
  const previous = cadence.value
  cadence.value = next
  savingCadence.value = true
  // Monthly entries are calendar months, so a monthly campaign starts on the 1st.
  const start = props.campaign.start_mode === 'date' ? props.campaign.start_date : null
  const firstOfMonth = next === 'monthly' && start && !start.endsWith('-01') ? monthlyStartDate(start, todayIn(props.campaign.timezone)) : null
  try {
    await $fetch(`/api/pt/campaigns/${props.campaign.id}`, { method: 'PATCH', body: firstOfMonth ? { cadence: next, start_date: firstOfMonth } : { cadence: next } })
    if (firstOfMonth) {
      startDate.value = firstOfMonth
      toast.ok('Start date moved to the 1st', `Monthly campaigns start on the 1st of a month, so this one now starts ${ptFormatDate(firstOfMonth)}.`)
    }
    emit('changed')
  } catch (err) {
    cadence.value = previous
    toast.fail(err)
  } finally {
    savingCadence.value = false
  }
}
// A shared-calendar monthly campaign picks the month it starts in.
const startDate = ref(props.campaign.start_date)
watch(() => props.campaign.start_date, (d) => {
  startDate.value = d
})
const pickMonth = computed(() => cadence.value === 'monthly' && props.campaign.start_mode === 'date' && !!startDate.value)
const startMonthItems = computed(() => ptStartMonthItems(startDate.value, todayIn(props.campaign.timezone)))
async function saveStartMonth(start: string) {
  const previous = startDate.value
  startDate.value = start
  savingCadence.value = true
  try {
    await $fetch(`/api/pt/campaigns/${props.campaign.id}`, { method: 'PATCH', body: { start_date: start } })
    emit('changed')
  } catch (err) {
    startDate.value = previous
    toast.fail(err)
  } finally {
    savingCadence.value = false
  }
}
// Personal-start campaigns without a length go through all of their content.
const contentEntries = computed(() => Math.max(0, ...(content.value?.libraries ?? []).map(l => l.entryCount)))
const lengthOpen = computed(() => props.campaign.start_mode === 'join' && props.campaign.end_mode === 'days')
async function saveLength(length: number | null | undefined) {
  try {
    await $fetch(`/api/pt/campaigns/${props.campaign.id}`, { method: 'PATCH', body: { length_days: length ?? null } })
    emit('changed')
  } catch (err) {
    toast.fail(err)
  }
}
const writeUrl = computed(() => `/site/content?campaign=${props.campaign.id}`)
const hasOwn = computed(() => (content.value?.libraries ?? []).some(l => !l.libraryId))
// Writing one's own comes first; a campaign without content of its own opens
// on the catalog when it already uses a library or its template suggests some.
const hasLibrary = computed(() => (content.value?.libraries ?? []).some(l => l.libraryId))
// The catalog suggests by the campaign's content template: its own, or Ramadan for a campaign whose dates fall in it.
const catalogTemplate = computed(() => contentTemplateKey({ ...props.campaign, template_key: props.templateKey }))
const suggestsLibraries = computed(() => !!meta.value?.templates.find(x => x.key === catalogTemplate.value)?.topics.length)
const source = ref<'existing' | 'own'>('own')
watch([hasOwn, hasLibrary, suggestsLibraries], ([own, library, suggests]) => {
  if (!own && (library || suggests)) source.value = 'existing'
}, { immediate: true })
async function save(): Promise<boolean> {
  if (source.value !== 'own' || hasOwn.value) return true
  try {
    await $fetch('/api/pt/content/libraries', { method: 'POST', body: { campaignId: props.campaign.id } })
    await refreshContent()
    return true
  } catch (err) {
    toast.fail(err)
    return false
  }
}
defineExpose({ save })
</script>

<template>
  <div class="divide-y divide-(--ui-border-accented)">
    <div class="space-y-4 py-6 first:pt-0 last:pb-0">
      <UFormField
        description="How often do your intercessors get new prayer content?"
        :help="!cadenceOpen ? 'Set by the template.' : ptCadenceShortHelp(campaign) ?? (campaign.goal === 'coverage' ? 'Monthly content isn\'t offered on 24/7 coverage campaigns.' : undefined)"
        :ui="{ label: 'text-base font-semibold' }"
      >
        <template #label>
          Cadence <InfoTip text="Each day, week or month, intercessors get the next entry of prayer content. You can add it all ahead of time." />
        </template>
        <URadioGroup
          :model-value="cadence"
          :items="cadenceItems"
          orientation="horizontal"
          variant="table"
          indicator="hidden"
          :ui="{ item: 'px-5 py-2 has-disabled:opacity-50' }"
          :disabled="!cadenceOpen || savingCadence"
          @update:model-value="(v) => saveCadence(v as SetupState['cadence'])"
        />
      </UFormField>
      <UFormField v-if="pickMonth">
        <template #label>
          Starts in <InfoTip text="A monthly campaign starts on the 1st, and each calendar month has its own prayer content." />
        </template>
        <USelect
          :model-value="startDate ?? undefined"
          :items="startMonthItems"
          :disabled="savingCadence"
          class="w-56"
          @update:model-value="(v) => saveStartMonth(String(v))"
        />
      </UFormField>
    </div>
    <UFormField
      v-if="lengthOpen"
      :label="`How many ${ptUnit(cadence)}s does each person go through? (optional)`"
      :help="contentEntries ? `Leave empty to go through all ${contentEntries} entries.` : 'Leave empty to go through all of the prayer content.'"
      :ui="{ label: 'text-base font-semibold' }"
      class="py-6 first:pt-0 last:pb-0"
    >
      <UInputNumber
        :model-value="campaign.length_days"
        :min="1"
        :max="contentEntries || 3650"
        placeholder="All"
        @update:model-value="saveLength"
      />
    </UFormField>
    <section
      v-if="content?.libraries.length"
      class="space-y-2 py-6 first:pt-0 last:pb-0"
    >
      <h3 class="text-base font-semibold">
        In your campaign
      </h3>
      <div
        v-for="l in content.libraries"
        :key="l.siteLibraryId"
        class="flex items-center justify-between gap-2 rounded-md border border-(--ui-border) px-3 py-2 text-sm"
      >
        <span class="me-auto">{{ l.libraryId ? l.title : 'Your own content' }} · {{ l.entryCount }} entries</span>
        <div
          v-if="!l.entryCount"
          class="flex items-center gap-2"
        >
          <UBadge
            color="warning"
            variant="soft"
            label="Not written yet"
          />
          <UButton
            :to="writeUrl"
            size="xs"
            variant="link"
            label="Write entries"
          />
        </div>
        <UBadge
          v-else-if="l.missingLanguages.length"
          color="warning"
          variant="soft"
          :label="`Missing: ${l.missingLanguages.map(x => languageName(meta, x)).join(', ')}`"
        />
        <UButton
          size="xs"
          color="neutral"
          variant="ghost"
          icon="i-lucide-x"
          aria-label="Remove from your campaign"
          title="Remove from your campaign"
          @click="l.libraryId ? removeLibrary(l.libraryId) : removeOwn(l)"
        />
      </div>
    </section>
    <slot name="after-libraries" />
    <section class="space-y-4 py-6 first:pt-0 last:pb-0">
      <h3 class="text-base font-semibold">
        Add prayer content
      </h3>
      <URadioGroup
        v-model="source"
        :items="[
          { label: 'Write my own content', value: 'own' },
          { label: 'Choose from existing content', description: 'Use a prayer guide from the library.', value: 'existing' }
        ]"
        orientation="horizontal"
        variant="card"
        :ui="{ description: 'text-xs mt-0.5' }"
      />
      <PtLibraryCatalog
        v-if="source === 'existing'"
        :template="catalogTemplate"
        :cadence="cadence"
        :length="ptCampaignEntries({ ...campaign, cadence })"
        :site-languages="site?.site.languages ?? []"
        :used-ids="(content?.libraries ?? []).map(l => l.libraryId).filter(Boolean) as string[]"
        removable
        @use="useLibrary"
        @remove="removeLibrary"
      />
      <p
        v-else
        class="text-sm text-(--ui-text-muted)"
      >
        You will create the campaign content after setting up the campaign.
      </p>
    </section>
  </div>
</template>
