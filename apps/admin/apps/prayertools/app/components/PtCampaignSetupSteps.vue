<script setup lang="ts">
// The setup wizard for a campaign, the same in site onboarding and for a
// campaign of a live site: the campaign (template, setup answers, place and
// timezone), the site's languages, prayer content (with the place's wording
// once the content names the place), the look and link previews, landing page, then the checklist, a
// preview link and Publish. `onboarding`
// creates the campaign when the site has none yet and makes its timezone the
// site's. The page publishes (the site or the campaign) on `publish` and
// calls `refreshChecklist` when that fails; `reload` refetches the campaign.
// Each step saves on its own once the campaign exists; moving to another step
// saves what is still waiting and reloads the campaign and site first.
import { campaignUrl } from '@prayertools/shared/campaigns'
import type { SitePlaceWording } from '@prayertools/shared/place'
import { PT_PEOPLE_GROUP_HELP, type PtCampaign, type PtSetupStep } from '../utils/pt-campaign-ui'
import type { PtChecklist } from './PtLaunchChecklist.vue'

const props = defineProps<{
  campaign: PtCampaign | null
  reload: () => Promise<unknown>
  onboarding?: boolean
  publishLabel: string
  // Shows the Publish button.
  mayPublish: boolean
  publishing?: boolean
  checklistTitle?: string
}>()
const step = defineModel<PtSetupStep>('step', { required: true })
const emit = defineEmits<{ publish: [] }>()

const { data: site, refresh: refreshSite, slug } = usePtSite()
const toast = usePtToast()

const tabs = computed(() => [
  { label: 'Campaign', value: 'setup', icon: 'i-lucide-calendar-range' },
  { label: 'Languages', value: 'languages', icon: 'i-lucide-languages' },
  { label: 'Content', value: 'content', icon: 'i-lucide-book-open', disabled: !props.campaign },
  { label: 'Look and sharing', value: 'look', icon: 'i-lucide-palette', disabled: !props.campaign },
  { label: 'Landing page', value: 'landing', icon: 'i-lucide-panels-top-left', disabled: !props.campaign },
  { label: 'Publish', value: 'publish', icon: 'i-lucide-rocket', disabled: !props.campaign }
])

async function reloadAll() {
  await Promise.all([props.reload(), refreshSite(), refreshNuxtData(ptCampaignsKey(slug.value))])
}

// ── Step: the campaign ──────────────────────────────────────────────────
const { draft, fillFrom, chooseTemplate, toBody } = usePtCampaignDraft({ fallbackName: () => props.onboarding ? site.value?.org.name ?? '' : '' })
watch(site, (s) => {
  if (s && !props.campaign) draft.value.timezone = s.site.timezone
}, { immediate: true })
watch(() => props.campaign?.id, () => {
  if (props.campaign) fillFrom(props.campaign)
}, { immediate: true })

// The place wording and people group are edited with the prayer content.
function campaignBody() {
  const { place_wording: _wording, people_group: _group, ...answers } = toBody()
  return { ...answers, name: draft.value.name.trim() || site.value?.org.name }
}
async function persistCampaign() {
  if (props.onboarding) await $fetch('/api/pt/site', { method: 'PATCH', body: { timezone: draft.value.timezone } })
  await $fetch(`/api/pt/campaigns/${props.campaign!.id}`, { method: 'PATCH', body: campaignBody() })
}
// Saving the first time creates the campaign; after that its answers save on their own.
const campaignSave = reactive(usePtAutosave(campaignBody, persistCampaign, { enabled: () => !!props.campaign && !!draft.value.setup.goal }))
watch(() => props.campaign?.id, () => nextTick(campaignSave.reset), { immediate: true })
const creatingCampaign = ref(false)
async function createCampaign() {
  creatingCampaign.value = true
  try {
    if (props.onboarding) await $fetch('/api/pt/site', { method: 'PATCH', body: { timezone: draft.value.timezone } })
    await $fetch('/api/pt/campaigns', { method: 'POST', body: campaignBody() })
    await reloadAll()
    step.value = 'languages'
  } catch (err) {
    toast.fail(err)
  } finally {
    creatingCampaign.value = false
  }
}

// ── Step: languages ─────────────────────────────────────────────────────
const languages = ref<string[]>(['en'])
const defaultLanguage = ref('en')
watch(site, (s) => {
  if (!s) return
  languages.value = [...s.site.languages]
  defaultLanguage.value = s.site.default_language
}, { immediate: true })
async function persistLanguages() {
  if (!languages.value.includes(defaultLanguage.value)) defaultLanguage.value = languages.value[0] ?? 'en'
  await $fetch('/api/pt/site', { method: 'PATCH', body: { languages: languages.value, default_language: defaultLanguage.value } })
}
const languagesSave = reactive(usePtAutosave(() => ({ languages: languages.value, defaultLanguage: defaultLanguage.value }), persistLanguages, { enabled: () => languages.value.length > 0 }))
watch(site, () => nextTick(languagesSave.reset), { immediate: true })

// ── Steps: content, landing page and publish ────────────────────────────
const contentSetup = ref<{ save: () => Promise<boolean> } | null>(null)
async function continueFromContent() {
  if (await contentSetup.value?.save() === false) return
  await goTo('look')
}

// The place's wording and the people group, each shown only when the campaign's content uses it.
const placeWording = ref<SitePlaceWording>({})
const peopleGroup = ref('')
watch(() => props.campaign?.id, () => {
  placeWording.value = { ...props.campaign?.place_wording }
  peopleGroup.value = props.campaign?.people_group ?? ''
}, { immediate: true })
const usesPlaceWording = ref(false)
const usesPeopleGroup = ref(false)
async function checkContentFields() {
  if (!props.campaign) return
  try {
    const res = await $fetch<{ campaign: { usesPlaceWording: boolean, usesPeopleGroup: boolean } }>(`/api/pt/campaigns/${props.campaign.id}`)
    usesPlaceWording.value = !!props.campaign.place_name && res.campaign.usesPlaceWording
    usesPeopleGroup.value = res.campaign.usesPeopleGroup
  } catch (err) {
    toast.fail(err)
  }
}
watch([step, () => props.campaign?.id], ([s]) => {
  if (s === 'content') checkContentFields()
}, { immediate: true })
async function persistContentFields() {
  const body: Record<string, unknown> = {}
  if (usesPlaceWording.value) body.place_wording = placeWording.value
  if (usesPeopleGroup.value) body.people_group = peopleGroup.value.trim() || null
  if (Object.keys(body).length) await $fetch(`/api/pt/campaigns/${props.campaign!.id}`, { method: 'PATCH', body })
}
const contentFieldsSave = reactive(usePtAutosave(() => ({ placeWording: placeWording.value, peopleGroup: peopleGroup.value }), persistContentFields, { enabled: () => !!props.campaign }))
watch(() => props.campaign?.id, () => nextTick(contentFieldsSave.reset), { immediate: true })

// The campaign on the site's root address previews there; others at their own path.
const previewKey = usePtPreviewKey()
const preview = computed(() => props.campaign && site.value && previewKey.value
  ? ptPreviewUrl(campaignUrl(site.value.url, props.campaign, site.value.currentCampaign?.id), previewKey.value)
  : null)

// Moving to another step saves what is still waiting in this one, then reloads
// the campaign and site so the next step starts from what was saved.
const lookEditor = ref<{ flush: () => Promise<boolean> } | null>(null)
const landingEditor = ref<{ flush: () => Promise<boolean> } | null>(null)
async function flushStep(): Promise<boolean> {
  if (step.value === 'setup') return await campaignSave.flush()
  if (step.value === 'languages') return await languagesSave.flush()
  if (step.value === 'content') return await contentFieldsSave.flush()
  if (step.value === 'look') return await lookEditor.value?.flush() ?? true
  if (step.value === 'landing') return await landingEditor.value?.flush() ?? true
  return true
}
const moving = ref(false)
// The section or row the next step opens on, e.g. what a checklist item's Fix points at.
const focus = ref<string | null>(null)
async function goTo(next: PtSetupStep, focusOn: string | null = null) {
  if (next === step.value || moving.value) return
  moving.value = true
  try {
    if (!await flushStep()) return
    await reloadAll()
    focus.value = focusOn
    step.value = next
  } finally {
    moving.value = false
  }
}

const checklist = ref<{ refresh: () => Promise<void>, data: PtChecklist | null } | null>(null)
// The wizard step that fixes each checklist item, so fixing one stays in the wizard.
const CHECKLIST_STEPS: Record<string, PtSetupStep> = {
  dates: 'setup',
  content: 'content',
  content_languages: 'content',
  place_wording: 'content',
  why: 'landing',
  description: 'look',
  image: 'landing'
}
// Where in its step each checklist item is fixed: a landing-page section or a look row.
const CHECKLIST_FOCUS: Record<string, string> = { why: 'why', image: 'top', description: 'description' }
defineExpose({ refreshChecklist: () => checklist.value?.refresh() })
</script>

<template>
  <div
    class="mx-auto space-y-6"
    :class="step === 'landing' || step === 'look' ? 'max-w-[96rem]' : 'max-w-3xl'"
  >
    <div class="max-w-3xl mx-auto space-y-6">
      <slot name="header" />
      <UTabs
        :model-value="step"
        :items="tabs"
        :content="false"
        class="w-full"
        @update:model-value="(v) => goTo(v as PtSetupStep)"
      />
    </div>

    <UCard v-if="step === 'setup'">
      <template #header>
        <h2 class="font-semibold">
          Your campaign <InfoTip text="You can change all of this later." />
        </h2>
      </template>
      <PtCampaignFields
        v-model="draft"
        with-template
        :lock-template="onboarding"
        :with-cadence="false"
        :with-length="false"
        :with-place-wording="false"
        :dated="campaign?.kind === 'side'"
        @choose="chooseTemplate"
      />
      <template #footer>
        <div class="flex items-center justify-end gap-3">
          <PtAutosaveStatus
            :status="campaignSave.status"
            :error="campaignSave.error"
            class="me-auto"
            @retry="campaignSave.retry"
          />
          <span
            v-if="!draft.setup.goal"
            class="text-sm text-(--ui-text-muted)"
          >{{ draft.purpose ? 'Choose a goal to continue.' : 'Choose what this campaign is for to continue.' }}</span>
          <UButton
            :label="campaign ? 'Continue' : 'Save and continue'"
            :loading="campaign ? moving : creatingCampaign"
            :disabled="!draft.setup.goal"
            @click="campaign ? goTo('languages') : createCampaign()"
          />
        </div>
      </template>
    </UCard>

    <UCard v-else-if="step === 'languages'">
      <template #header>
        <h2 class="font-semibold">
          Languages
        </h2>
      </template>
      <div class="divide-y divide-(--ui-border-accented)">
        <UFormField
          :ui="{ label: 'text-base font-semibold' }"
          class="py-6 first:pt-0 last:pb-0"
        >
          <template #label>
            Languages the site runs in <InfoTip text="Visitors see the site in their browser's language when it's one of these, and in the default language otherwise. They can switch between them, and your content should exist in each." />
          </template>
          <PtLanguagePicker
            v-model="languages"
            v-model:default="defaultLanguage"
            :suggested="['fr', 'es', 'pt', 'ar']"
          />
        </UFormField>
      </div>
      <template #footer>
        <div class="flex items-center justify-end gap-3">
          <PtAutosaveStatus
            :status="languagesSave.status"
            :error="languagesSave.error"
            class="me-auto"
            @retry="languagesSave.retry"
          />
          <UButton
            label="Continue"
            :loading="moving"
            :disabled="!languages.length"
            @click="goTo('content')"
          />
        </div>
      </template>
    </UCard>

    <template v-else-if="campaign">
      <UCard v-if="step === 'content'">
        <template #header>
          <h2 class="font-semibold">
            Prayer content
            <InfoTip text="Use a library as it is (fixes and new translations reach you automatically), change it to suit your site, or write your own." />
          </h2>
        </template>
        <PtCampaignContentSetup
          ref="contentSetup"
          :campaign="campaign"
          :template-key="campaign.template_key ?? 'generic'"
          @changed="reload"
          @added="checkContentFields"
        >
          <template #after-libraries>
            <UFormField
              v-if="campaign.place_name && usesPlaceWording"
              :ui="{ label: 'text-base font-semibold' }"
              class="py-6 first:pt-0 last:pb-0"
            >
              <template #label>
                How your place is written <InfoTip text="Its name in each language, and how to say “in” and “of” it. Prayer guides use these to name your place." />
              </template>
              <PtPlaceWording
                v-model="placeWording"
                :place-name="campaign.place_name"
                :languages="languages"
              />
            </UFormField>
            <UFormField
              v-if="usesPeopleGroup"
              :ui="{ label: 'text-base font-semibold' }"
              class="py-6 first:pt-0 last:pb-0"
            >
              <template #label>
                People group (optional) <InfoTip :text="PT_PEOPLE_GROUP_HELP" />
              </template>
              <UInput
                v-model="peopleGroup"
                class="w-full"
              />
            </UFormField>
          </template>
        </PtCampaignContentSetup>
        <template #footer>
          <div class="flex items-center justify-end gap-3">
            <PtAutosaveStatus
              :status="contentFieldsSave.status"
              :error="contentFieldsSave.error"
              class="me-auto"
              @retry="contentFieldsSave.retry"
            />
            <UButton
              label="Continue"
              :loading="moving"
              @click="continueFromContent"
            />
          </div>
        </template>
      </UCard>

      <PtLookEditor
        v-else-if="step === 'look'"
        ref="lookEditor"
        :campaign-id="campaign.id"
        :focus="focus ?? undefined"
        guided
        save-label="Next up: Landing page"
        @saved="goTo('landing')"
      >
        <template #heading>
          <h2 class="font-semibold">
            Look and sharing
            <InfoTip text="Your site's color and logo, and how this campaign shows in search results and shared links. The color and logo are shared by all campaigns." />
          </h2>
        </template>
      </PtLookEditor>

      <PtLandingEditor
        v-else-if="step === 'landing'"
        ref="landingEditor"
        :campaign-id="campaign.id"
        :focus="focus ?? undefined"
        continue-label="Next up: Publish"
        @continue="goTo('publish')"
      >
        <template #heading>
          <h2 class="font-semibold">
            Landing page
            <InfoTip text="Write the parts that are yours and hide what you don't need. The preview shows the page with its look as you edit." />
          </h2>
        </template>
      </PtLandingEditor>

      <div
        v-else-if="step === 'publish'"
        class="space-y-6"
      >
        <PtLaunchChecklist
          ref="checklist"
          :campaign-id="campaign.id"
          :title="checklistTitle"
          :step-for="CHECKLIST_STEPS"
          @fix="(s: string, item: string) => goTo(s as PtSetupStep, CHECKLIST_FOCUS[item] ?? null)"
        />

        <UCard v-if="preview">
          <template #header>
            <h3 class="font-semibold">
              Preview
            </h3>
          </template>
          <div class="flex flex-col sm:flex-row gap-6 items-start">
            <PtQrCode
              :value="preview"
              :size="150"
            />
            <div class="space-y-3 text-sm">
              <p class="text-(--ui-text-muted)">
                Scan the code to open the draft on your phone, or open it here. Only people with this link can
                see it.
              </p>
              <UButton
                :to="preview"
                target="_blank"
                icon="i-lucide-external-link"
                color="neutral"
                variant="outline"
                label="Open preview"
              />
            </div>
          </div>
        </UCard>

        <div
          v-if="mayPublish"
          class="flex items-center gap-3 flex-wrap"
        >
          <UButton
            size="xl"
            icon="i-lucide-rocket"
            :label="publishLabel"
            :loading="publishing"
            :disabled="!checklist?.data?.canPublish"
            @click="emit('publish')"
          />
          <span
            v-if="!checklist?.data?.canPublish"
            class="text-sm text-(--ui-text-muted)"
          >Finish the items marked “needed to publish” first.</span>
        </div>
      </div>
    </template>
  </div>
</template>
