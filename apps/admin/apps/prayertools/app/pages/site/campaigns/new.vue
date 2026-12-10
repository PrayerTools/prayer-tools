<script setup lang="ts">
// New campaign, or a relaunch: a new campaign on the same site that starts
// from the previous one's answers and content, offering the newest edition of
// each library that has one in place of the previous run's. A main campaign shows at the
// site's address, one at a time; a side campaign runs beside it on fixed
// dates at its own address. Its place and people group start as the current
// campaign's (or, for a relaunch, the previous one's). A new campaign is
// "How do you want to start?" (a template, one of the champion's own, or
// blank) and then the setup wizard, which asks the rest; its dates are the
// template's, or start tomorrow, and are asked here only when they would
// overlap another main campaign. A relaunch asks its answers here.
import { applyTemplate, offeredTemplates, overlappingCampaign } from '@prayertools/shared/setup'
import { todayIn } from '@prayertools/shared/dates'
import type { PtCampaign } from '../../../utils/pt-campaign-ui'
import type { PtPersonalTemplateOption } from '../../../composables/usePtCampaignDraft'

definePageMeta({ middleware: 'auth' })

const route = useRoute()
const relaunchOf = computed(() => (typeof route.query.relaunch === 'string' ? route.query.relaunch : null))
const { data: site, slug } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()
const { data: previous } = useFetch<{ campaign: PtCampaign }>(() => `/api/pt/campaigns/${relaunchOf.value}`, { immediate: !!relaunchOf.value, key: `pt-relaunch-${relaunchOf.value}` })

const kind = ref<'side' | null>(route.query.kind === 'side' ? 'side' : null)
const { draft, fillFrom, chooseTemplate, choosePersonalTemplate, fillStartingDates, toBody } = usePtCampaignDraft({ relaunch: () => !!relaunchOf.value })
// Each template choice starts from that template's dates, not the last one's.
function startFrom(key: string) {
  draft.value.setup = { ...draft.value.setup, start_date: null, end_date: null }
  chooseTemplate(key)
  datedForSide()
  fillStartingDates()
}
function startFromPersonal(t: PtPersonalTemplateOption) {
  choosePersonalTemplate(t)
  datedForSide()
  fillStartingDates()
}
// A side campaign runs on dates, so one that would start when each person joins gets dates.
function datedForSide() {
  if (relaunchOf.value || kind.value !== 'side' || draft.value.setup.start_mode === 'date') return
  draft.value.setup = { ...draft.value.setup, start_mode: 'date', end_mode: 'date', start_date: null, end_date: null, length_days: null }
  fillStartingDates()
}
watch(previous, (p) => {
  const c = p?.campaign
  if (!c) return
  fillFrom(c, { dates: false })
  kind.value = c.kind
  draft.value.name = c.name.replace(/\d{4}/, (y: string) => String(Number(y) + 1))
}, { immediate: true })

// Libraries of the previous run with a newer edition. Each starts on the
// newest one; KEEP_EDITION stays with the previous run's.
interface EditionOffer {
  siteLibraryId: string
  library: { id: string, title: string, edition: string | null }
  edited: boolean
  newer: { id: string, title: string, edition: string | null }[]
}
const KEEP_EDITION = 'keep'
const { data: editions } = useFetch<{ libraries: EditionOffer[] }>(() => `/api/pt/campaigns/${relaunchOf.value}/editions`, { immediate: !!relaunchOf.value, key: `pt-relaunch-editions-${relaunchOf.value}` })
const offers = computed(() => (relaunchOf.value ? editions.value?.libraries ?? [] : []).map(o => ({ ...o, newest: o.newer[0]! })))
type Offer = typeof offers.value[number]
const editionChoice = ref<Record<string, string>>({})
watch(offers, (list) => {
  editionChoice.value = Object.fromEntries(list.map(o => [o.siteLibraryId, editionChoice.value[o.siteLibraryId] ?? o.newest.id]))
}, { immediate: true })
function editionLabel(lib: { title: string, edition: string | null }): string {
  return lib.edition ? `${lib.title} · ${lib.edition} edition` : lib.title
}
function editionName(lib: { title: string, edition: string | null }): string {
  return lib.edition ? `the ${lib.edition} edition` : lib.title
}
function editionItems(o: Offer) {
  return [
    { value: o.newest.id, label: editionLabel(o.newest), description: `Newer edition, used in place of ${editionName(o.library)}.` },
    { value: KEEP_EDITION, label: editionLabel(o.library), description: 'Keep the previous campaign\'s content.' }
  ]
}

// A site runs one main campaign at a time: the dates other main campaigns hold, and the one these dates would overlap.
const { data: existing } = usePtCampaignList()
const booked = computed(() => kind.value === 'side' ? [] : (existing.value?.campaigns ?? []).filter(c => c.status !== 'ended' && c.kind !== 'side'))
const clash = computed(() => {
  const d = draft.value
  const answers = applyTemplate(d.templateKey, { ...d.setup, goal: d.setup.goal ?? undefined, end_date: d.setup.end_date ?? undefined })
  return overlappingCampaign({ ...answers, timezone: d.timezone }, kind.value, existing.value?.campaigns ?? [])
})
// While a main campaign is running or upcoming, a new campaign starts as a
// side campaign from scratch; otherwise as a main campaign on the current
// campaign's template, when that template is on offer. Either way it starts
// with the current campaign's timezone, place and people group.
const prefilled = ref(false)
watch([site, meta, existing], ([s, m, e]) => {
  if (prefilled.value || relaunchOf.value || !s || !m || !e) return
  prefilled.value = true
  if (!route.query.kind && e.campaigns.some(c => c.kind !== 'side' && c.status !== 'ended')) kind.value = 'side'
  const current = s.currentCampaign as PtCampaign | null
  draft.value.timezone = current?.timezone ?? s.site.timezone
  draft.value.location = current?.place_name ? { name: current.place_name, country: current.place_country, latitude: current.latitude, longitude: current.longitude } : null
  draft.value.peopleGroup = current?.people_group ?? ''
  draft.value.placeWording = { ...current?.place_wording }
  const template = current?.template_key && offeredTemplates(todayIn(s.site.timezone)).includes(current.template_key) ? current.template_key : 'generic'
  startFrom(kind.value === 'side' ? 'generic' : template)
}, { immediate: true })
watch(kind, datedForSide)
const kindItems = [
  { value: 'main', label: 'Main campaign', description: 'Shows at your site\'s address. A site runs one main campaign at a time.' },
  { value: 'side', label: 'Side campaign', description: 'Runs alongside your main campaign at its own address, with its own landing page and dates. Your home page links to it while it runs.' }
]
const kindValue = computed({
  get: () => kind.value ?? 'main',
  set: (v: string) => { kind.value = v === 'side' ? 'side' : null }
})

const saving = ref(false)
async function create() {
  saving.value = true
  try {
    const { goal, ...answers } = toBody()
    // A new campaign's goal is chosen in the setup wizard; until then it is the template's.
    const body: Record<string, unknown> = { ...answers, ...(goal ? { goal } : {}), kind: kind.value }
    if (!relaunchOf.value) {
      delete body.name
      if (draft.value.name.trim().length >= 2) body.name = draft.value.name.trim()
    }
    if (relaunchOf.value) body.relaunchOf = relaunchOf.value
    const replaced = offers.value.filter(o => editionChoice.value[o.siteLibraryId] !== KEEP_EDITION).map(o => [o.siteLibraryId, o.newest.id])
    if (replaced.length) body.editions = Object.fromEntries(replaced)
    const res = await $fetch<{ campaign: { id: string, published_at: string | null } }>('/api/pt/campaigns', { method: 'POST', body })
    await refreshNuxtData(ptCampaignsKey(slug.value))
    // A draft continues in the campaign's setup steps.
    await navigateTo(res.campaign.published_at ? `/site/campaigns/${res.campaign.id}` : `/site/campaigns/setup/${res.campaign.id}`)
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div class="max-w-3xl mx-auto space-y-6">
    <header class="theme-page-header rounded-lg">
      <UButton
        to="/site/campaigns"
        icon="i-lucide-arrow-left"
        variant="link"
        color="neutral"
        label="Campaigns"
        class="px-0"
      />
      <h1 class="text-2xl font-bold">
        {{ relaunchOf ? `Relaunch ${previous?.campaign?.name ?? ''}` : 'New campaign' }}
      </h1>
      <p class="text-sm text-muted">
        A site runs one main campaign at a time, so main campaign dates can't overlap. A side campaign can run alongside it.
      </p>
    </header>

    <UAlert
      v-if="booked.length"
      icon="i-lucide-calendar-range"
      variant="subtle"
      color="neutral"
      title="Dates already taken"
    >
      <template #description>
        <ul class="space-y-0.5">
          <li
            v-for="c in booked"
            :key="c.id"
          >
            {{ c.name }}: {{ ptCampaignDates(c) }}
          </li>
        </ul>
      </template>
    </UAlert>

    <UAlert
      v-if="relaunchOf"
      icon="i-lucide-rotate-ccw"
      variant="subtle"
      color="info"
      title="Starts from the previous campaign"
      :description="offers.length
        ? 'The new campaign reuses the same prayer content, except where you choose a newer edition of a library below. Of the libraries it keeps, those you follow pick up their latest version and content you edited carries over. You can invite people from the past campaign with a site email.'
        : 'The new campaign reuses the same prayer content. Libraries you follow pick up their latest version; content you edited carries over. You can invite people from the past campaign with a site email.'"
    />

    <UCard>
      <div class="space-y-8">
        <UFormField
          v-if="!relaunchOf"
          label="Where does it run?"
          :ui="{ label: 'font-semibold' }"
        >
          <URadioGroup
            v-model="kindValue"
            :items="kindItems"
            variant="card"
          />
        </UFormField>
        <UFormField
          v-if="offers.length"
          :ui="{ label: 'text-base font-semibold' }"
        >
          <template #label>
            Prayer content <InfoTip text="A library this campaign uses has a newer edition. Choose which one the new campaign starts with. The previous campaign keeps its content either way." />
          </template>
          <div class="space-y-4">
            <div
              v-for="o in offers"
              :key="o.siteLibraryId"
              class="space-y-2"
            >
              <URadioGroup
                v-model="editionChoice[o.siteLibraryId]"
                :items="editionItems(o)"
                variant="card"
              />
              <p
                v-if="o.edited"
                class="text-sm text-(--ui-warning)"
              >
                This site edited its copy of {{ editionName(o.library) }}. Those edits stay with it and are not copied to {{ editionName(o.newest) }}.
              </p>
            </div>
          </div>
        </UFormField>
        <PtCampaignFields
          v-if="relaunchOf"
          v-model="draft"
          :with-cadence="false"
          :with-length="false"
          :dated="kind === 'side'"
          :languages="site?.site.languages"
        />
        <template v-else>
          <PtTemplateChoice
            v-model="draft.templateKey"
            v-model:personal="draft.personalTemplateId"
            :timezone="draft.timezone"
            :chosen="draft.templateChosen"
            with-personal
            @choose="startFrom"
            @choose-personal="startFromPersonal"
          />
          <div
            v-if="clash && draft.setup.start_mode === 'date'"
            class="grid gap-4 sm:grid-cols-2"
          >
            <UFormField label="Start date">
              <UInput
                v-model="draft.setup.start_date"
                type="date"
                class="w-full"
              />
            </UFormField>
            <UFormField
              v-if="draft.setup.end_mode === 'date'"
              label="End date"
            >
              <UInput
                v-model="draft.setup.end_date"
                type="date"
                class="w-full"
              />
            </UFormField>
          </div>
        </template>
      </div>
      <template #footer>
        <div class="flex items-center justify-end gap-3 flex-wrap">
          <p
            v-if="clash"
            class="text-sm text-error"
          >
            These dates overlap {{ clash.name }} ({{ ptCampaignDates(clash) }}).
            <template v-if="clash.start_mode === 'join' || clash.end_mode !== 'date'">
              It has no end date, so it holds every date from its start until you end it on the Campaigns page. A side campaign can run alongside it.
            </template>
          </p>
          <UButton
            :icon="relaunchOf ? 'i-lucide-rotate-ccw' : undefined"
            :trailing-icon="relaunchOf ? undefined : 'i-lucide-arrow-right'"
            :label="relaunchOf ? 'Relaunch' : 'Continue'"
            size="lg"
            :loading="saving"
            :disabled="relaunchOf ? draft.name.trim().length < 2 || !draft.setup.goal || !!clash : !draft.templateChosen || !!clash"
            @click="create"
          />
        </div>
      </template>
    </UCard>
  </div>
</template>
