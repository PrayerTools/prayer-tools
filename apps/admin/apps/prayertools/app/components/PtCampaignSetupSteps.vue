<script setup lang="ts">
// The setup wizard for a campaign, the same in site onboarding and for a new
// campaign of a live site. Its stages: how to start (a template, one of the
// champion's own, or blank; in onboarding, until the campaign exists), the
// landing page from the top down, the prayer content with the place it names,
// the About page, then the checklist, a preview link and Publish. The landing page walk-through asks one question at a time beside
// the live page, outlining what the answer changes: the campaign name, header
// image, color, logo and languages, the subtitle, then each section, with the
// campaign type, dates, timezone and goal at the signup section. `stop` is the
// walk-through's open question. `onboarding` creates the campaign and makes
// its timezone the site's. The page publishes (the site or the campaign) on
// `publish` and calls `refreshChecklist` when that fails; `reload` refetches
// the campaign. Each answer saves on its own once the campaign exists; moving
// to another stage saves what is still waiting and reloads the campaign and
// site first.
import { campaignUrl } from '@prayertools/shared/campaigns'
import { DEFAULT_BRAND_COLOR } from '@prayertools/shared/colors'
import { offeredTemplates } from '@prayertools/shared/setup'
import { todayIn } from '@prayertools/shared/dates'
import type { ImageCrop, SiteBranding } from '@prayertools/shared/db/schema'
import type { SitePlaceWording } from '@prayertools/shared/place'
import { PT_PEOPLE_GROUP_HELP, ptTitleLengthHelp, type PtCampaign, type PtSetupStep } from '../utils/pt-campaign-ui'
import type { PtLandingStop } from '../utils/pt-landing-ui'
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
const stop = defineModel<string | null>('stop', { default: null })
const emit = defineEmits<{ publish: [] }>()

const { data: site, refresh: refreshSite, slug, can } = usePtSite()
const toast = usePtToast()
const canWrite = computed(() => can('pt.site.write'))

const STAGES: { value: PtSetupStep, title: string, icon: string }[] = [
  { value: 'start', title: 'Start', icon: 'i-lucide-sparkles' },
  { value: 'landing', title: 'Landing page', icon: 'i-lucide-panels-top-left' },
  { value: 'content', title: 'Prayer content', icon: 'i-lucide-book-open' },
  { value: 'about', title: 'About page', icon: 'i-lucide-info' },
  { value: 'publish', title: 'Publish', icon: 'i-lucide-rocket' }
]
// Start shows only while a site is being set up, and only until its campaign exists.
const stages = computed(() => STAGES
  .filter(s => s.value !== 'start' || props.onboarding)
  .map(s => ({ ...s, disabled: s.value === 'start' ? !!props.campaign : !props.campaign })))

async function reloadAll() {
  await Promise.all([props.reload(), refreshSite(), refreshNuxtData(ptCampaignsKey(slug.value))])
}

// ── Start ───────────────────────────────────────────────────────────────
const { draft, fillFrom, chooseTemplate, choosePersonalTemplate, fillStartingDates, toBody } = usePtCampaignDraft({ fallbackName: () => props.onboarding ? site.value?.org.name ?? '' : '' })
watch(site, (s) => {
  if (s && !props.campaign) draft.value.timezone = s.site.timezone
}, { immediate: true })
// With only the blank campaign on offer there is nothing to choose.
watch(() => draft.value.timezone, (tz) => {
  if (!props.campaign && !draft.value.templateChosen && offeredTemplates(todayIn(tz)).length <= 1) chooseTemplate('generic')
}, { immediate: true })
// Each template choice starts from that template's dates, not the last one's.
function startFrom(key: string) {
  draft.value.setup = { ...draft.value.setup, start_date: null, end_date: null }
  chooseTemplate(key)
}
const creatingCampaign = ref(false)
// The campaign starts with the template's answers, and the goal it suggests
// until the champion chooses one at the signup section.
async function createCampaign() {
  creatingCampaign.value = true
  try {
    fillStartingDates()
    const { goal, place_wording: _wording, people_group: _group, ...body } = toBody()
    if (props.onboarding) await $fetch('/api/pt/site', { method: 'PATCH', body: { timezone: draft.value.timezone } })
    await $fetch('/api/pt/campaigns', { method: 'POST', body: { ...body, ...(goal ? { goal } : {}), name: draft.value.name.trim() || site.value?.org.name } })
    await reloadAll()
    stop.value = null
    step.value = 'landing'
  } catch (err) {
    toast.fail(err)
  } finally {
    creatingCampaign.value = false
  }
}

// ── Landing page: the campaign's name and setup answers ──────────────────
// The goal shows as chosen once the walk-through has passed the signup
// section, the wizard is past the landing page, or the campaign is live or a
// relaunch (whose goal was chosen when relaunching). Before that, the goal the
// template suggested waits for the champion's choice.
const goalChosen = ref(false)
watch(() => props.campaign?.id, () => {
  if (!props.campaign) return
  fillFrom(props.campaign)
  if (props.campaign.relaunch_of || (props.campaign.published_at && !props.onboarding)) goalChosen.value = true
  if (!goalChosen.value) draft.value.setup.goal = null
  nextTick(() => {
    nameSave.reset()
    setupSave.reset()
    locationSave.reset()
  })
}, { immediate: true })
function confirmGoal() {
  if (goalChosen.value || !props.campaign) return
  goalChosen.value = true
  if (!draft.value.setup.goal) draft.value.setup.goal = props.campaign.goal
  nextTick(() => setupSave.reset())
}
function onLandingDone(done: string[]) {
  if (done.includes('signup')) confirmGoal()
}
watch(step, (s) => {
  if (s !== 'start' && s !== 'landing') confirmGoal()
}, { immediate: true })

const nameSave = reactive(usePtAutosave(
  () => draft.value.name.trim(),
  async () => { await $fetch(`/api/pt/campaigns/${props.campaign!.id}`, { method: 'PATCH', body: { name: draft.value.name.trim() } }) },
  { enabled: () => !!props.campaign && draft.value.name.trim().length >= 2 }
))

function setupBody() {
  return { ...draft.value.setup, timezone: draft.value.timezone }
}
async function persistSetup() {
  if (props.onboarding) await $fetch('/api/pt/site', { method: 'PATCH', body: { timezone: draft.value.timezone } })
  await $fetch(`/api/pt/campaigns/${props.campaign!.id}`, { method: 'PATCH', body: setupBody() })
}
const setupSave = reactive(usePtAutosave(setupBody, persistSetup, { enabled: () => !!props.campaign && !!draft.value.setup.goal }))
async function finishSignup() {
  if (!draft.value.setup.goal) return false
  goalChosen.value = true
  return await setupSave.flush()
}

// ── Landing page: the site's color, logo and languages ───────────────────
const brand = ref<SiteBranding>({})
watch(() => JSON.stringify(site.value?.site.branding ?? {}), () => {
  brand.value = { ...(site.value?.site.branding as SiteBranding | undefined) }
  nextTick(() => brandSave.reset())
}, { immediate: true })
const brandColor = computed({
  get: () => brand.value.color ?? DEFAULT_BRAND_COLOR,
  // The default color is not stored, so choosing it clears the override.
  set: (v: string) => { brand.value = { ...brand.value, color: v.toLowerCase() === DEFAULT_BRAND_COLOR ? undefined : v } }
})
const brandSave = reactive(usePtAutosave(
  () => brand.value,
  async () => {
    await $fetch('/api/pt/site', { method: 'PATCH', body: { branding: brand.value } })
    await refreshSite()
  },
  { enabled: () => canWrite.value }
))
// A chosen logo opens in the cropper; the logo is the cropped file.
const logoPicker = ref(false)
const logoCrop = ref<{ src: string, crop: ImageCrop | null, assetId?: string } | null>(null)
const logoCropOpen = computed({
  get: () => !!logoCrop.value,
  set: (v: boolean) => { if (!v) logoCrop.value = null }
})
function pickedLogo(a: { url: string, asset: { id: string | null } }) {
  logoCrop.value = { src: a.url, crop: null, assetId: a.asset.id ?? undefined }
  logoPicker.value = false
}
function recropLogo() {
  const src = brand.value.logo_source_url ?? brand.value.logo_url
  if (src) logoCrop.value = { src, crop: brand.value.logo_crop ?? null }
}
function croppedLogo(r: { url: string, sourceUrl: string, crop: ImageCrop }) {
  brand.value = { ...brand.value, logo_url: r.url, logo_source_url: r.sourceUrl, logo_crop: r.crop, ...(logoCrop.value?.assetId ? { logo_asset_id: logoCrop.value.assetId } : {}) }
}
function clearLogo() {
  brand.value = { ...brand.value, logo_url: undefined, logo_asset_id: undefined, logo_source_url: undefined, logo_crop: undefined }
}

const languages = ref<string[]>(['en'])
const defaultLanguage = ref('en')
watch(() => JSON.stringify([site.value?.site.languages, site.value?.site.default_language]), () => {
  const s = site.value
  if (!s) return
  languages.value = [...s.site.languages]
  defaultLanguage.value = s.site.default_language
  nextTick(() => languagesSave.reset())
}, { immediate: true })
async function persistLanguages() {
  if (!languages.value.includes(defaultLanguage.value)) defaultLanguage.value = languages.value[0] ?? 'en'
  await $fetch('/api/pt/site', { method: 'PATCH', body: { languages: languages.value, default_language: defaultLanguage.value } })
  await refreshSite()
}
const languagesSave = reactive(usePtAutosave(() => ({ languages: languages.value, defaultLanguage: defaultLanguage.value }), persistLanguages, { enabled: () => languages.value.length > 0 }))

const stops = computed<PtLandingStop[]>(() => [
  {
    target: 'name',
    saving: nameSave,
    title: 'Campaign name',
    description: 'The title at the top of the page, and in emails.',
    icon: 'i-lucide-type',
    focus: { section: 'top', part: 'title' },
    done: () => nameSave.flush(),
    blocked: draft.value.name.trim().length < 2 ? 'Give the campaign a name.' : undefined
  },
  {
    target: 'color',
    saving: brandSave,
    after: 'top-image',
    title: 'Color',
    description: 'Your site\'s color, shared by all its campaigns.',
    icon: 'i-lucide-palette',
    focus: { section: 'top' },
    done: () => brandSave.flush()
  },
  {
    target: 'logo',
    saving: brandSave,
    after: 'color',
    title: 'Logo',
    description: 'Optional. Without one, the site name shows at the top.',
    icon: 'i-lucide-badge-check',
    focus: { section: 'top', part: 'logo' },
    done: () => brandSave.flush()
  },
  {
    target: 'languages',
    saving: languagesSave,
    after: 'logo',
    title: 'Languages',
    description: 'The languages your site runs in.',
    icon: 'i-lucide-languages',
    focus: { section: 'top', part: 'languages' },
    done: () => languagesSave.flush(),
    blocked: languages.value.length ? undefined : 'Choose at least one language.'
  },
  {
    target: 'signup',
    saving: setupSave,
    focus: { section: 'signup' },
    done: finishSignup,
    blocked: draft.value.setup.goal ? undefined : 'Choose a goal to continue.'
  }
])
// What the preview shows of the answers not saved yet.
const previewExtra = computed(() => {
  const { goal, ...setup } = draft.value.setup
  return {
    brand: brand.value,
    campaign: { ...setup, ...(goal ? { goal } : {}), ...(draft.value.name.trim().length >= 2 ? { name: draft.value.name.trim() } : {}) },
    languages: { languages: languages.value, default_language: defaultLanguage.value }
  }
})
// On a site that already has a campaign, its color, logo and languages are set.
const initiallyDone = computed(() => props.onboarding ? [] : ['color', 'logo', 'languages'])
const landingBlocked = computed(() => draft.value.setup.goal ? undefined : 'Choose a goal in the signup section to continue.')

// ── Prayer content and the place it names ───────────────────────────────
const contentSetup = ref<{ save: () => Promise<boolean> } | null>(null)
async function continueFromContent() {
  if (await contentSetup.value?.save() === false) return
  await goTo('about')
}

function locationBody() {
  const l = draft.value.location
  return { place_name: l?.name ?? null, place_country: l?.country ?? null, latitude: l?.latitude ?? null, longitude: l?.longitude ?? null }
}
const locationSave = reactive(usePtAutosave(locationBody, async () => {
  await $fetch(`/api/pt/campaigns/${props.campaign!.id}`, { method: 'PATCH', body: locationBody() })
  await props.reload()
  await checkContentFields()
}, { enabled: () => !!props.campaign }))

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

// ── Moving between stages ───────────────────────────────────────────────
// Moving to another stage saves what is still waiting in this one, then
// reloads the campaign and site so the next stage starts from what was saved.
const landingEditor = ref<{ flush: () => Promise<boolean> } | null>(null)
const lookEditor = ref<{ flush: () => Promise<boolean> } | null>(null)
async function flushStep(): Promise<boolean> {
  if (step.value === 'landing') {
    for (const save of [nameSave, brandSave, languagesSave, setupSave]) {
      if (!await save.flush()) return false
    }
    return await landingEditor.value?.flush() ?? true
  }
  if (step.value === 'content') return await locationSave.flush() && await contentFieldsSave.flush()
  if (step.value === 'about') return await lookEditor.value?.flush() ?? true
  return true
}
const moving = ref(false)
// `focusOn` is the landing page question to open, e.g. what a checklist item's Fix points at.
async function goTo(next: PtSetupStep, focusOn: string | null = null) {
  if (next === step.value || moving.value) return
  moving.value = true
  try {
    if (!await flushStep()) return
    await reloadAll()
    if (next === 'landing') stop.value = focusOn
    step.value = next
  } finally {
    moving.value = false
  }
}

const checklist = ref<{ refresh: () => Promise<void>, data: PtChecklist | null } | null>(null)
// The stage that fixes each checklist item, so fixing one stays in the wizard.
// Missing prayer content is written in the content editor, which its items link to.
const CHECKLIST_STEPS: Record<string, PtSetupStep> = {
  dates: 'landing',
  place_wording: 'content',
  why: 'landing',
  image: 'landing'
}
// Where in its stage each checklist item is fixed: a walk-through stop or a look row.
const CHECKLIST_FOCUS: Record<string, string> = { dates: 'signup', why: 'why', image: 'top-image' }
defineExpose({ refreshChecklist: () => checklist.value?.refresh() })
</script>

<template>
  <div
    class="mx-auto space-y-6"
    :class="['landing', 'about'].includes(step) ? 'max-w-[96rem]' : 'max-w-3xl'"
  >
    <div class="max-w-3xl mx-auto space-y-6">
      <slot name="header" />
      <UStepper
        :model-value="step"
        :items="stages"
        :linear="false"
        size="sm"
        class="w-full"
        @update:model-value="(v) => goTo(v as PtSetupStep)"
      />
    </div>

    <UCard v-if="step === 'start'">
      <PtTemplateChoice
        v-model="draft.templateKey"
        v-model:personal="draft.personalTemplateId"
        :timezone="draft.timezone"
        :chosen="draft.templateChosen"
        with-personal
        @choose="startFrom"
        @choose-personal="choosePersonalTemplate"
      />
      <template #footer>
        <div class="flex items-center justify-end gap-3">
          <span
            v-if="!draft.templateChosen"
            class="text-sm text-(--ui-text-muted)"
          >Choose how to start.</span>
          <UButton
            label="Continue"
            trailing-icon="i-lucide-arrow-right"
            :loading="creatingCampaign"
            :disabled="!draft.templateChosen"
            @click="createCampaign"
          />
        </div>
      </template>
    </UCard>

    <template v-else-if="campaign">
      <PtLandingEditor
        v-if="step === 'landing'"
        ref="landingEditor"
        :campaign-id="campaign.id"
        :focus="stop ?? undefined"
        :stops="stops"
        :preview-extra="previewExtra"
        :done-targets="initiallyDone"
        :continue-blocked="landingBlocked"
        continue-label="Next up: Prayer content"
        @open="(t: string) => stop = t"
        @done="onLandingDone"
        @continue="goTo('content')"
      >
        <template #heading>
          <h2 class="font-semibold">
            Your landing page
            <InfoTip text="Answer one question at a time, from the top of the page down. The page beside the questions shows each answer as you give it." />
          </h2>
        </template>

        <template #stop-name>
          <UFormField
            label="Campaign name"
            :help="ptTitleLengthHelp(draft.name)"
          >
            <UInput
              v-model="draft.name"
              class="w-full"
              :disabled="!can('pt.campaigns.write')"
            />
          </UFormField>
        </template>

        <template #stop-color>
          <fieldset :disabled="!canWrite">
            <PtColorField v-model="brandColor" />
          </fieldset>
        </template>

        <template #stop-logo>
          <div class="flex flex-wrap items-center gap-3">
            <div
              v-if="brand.logo_url"
              class="h-16 rounded-md border border-(--ui-border) bg-(--ui-bg) p-2"
            >
              <img
                :src="brand.logo_url"
                alt=""
                class="h-full object-contain"
              >
            </div>
            <template v-if="canWrite">
              <UButton
                size="sm"
                variant="soft"
                icon="i-lucide-image"
                :label="brand.logo_url ? 'Change logo' : 'Choose a logo'"
                @click="logoPicker = true"
              />
              <UButton
                v-if="brand.logo_url"
                size="sm"
                variant="soft"
                icon="i-lucide-crop"
                label="Crop"
                @click="recropLogo"
              />
              <UButton
                v-if="brand.logo_url"
                size="sm"
                variant="ghost"
                color="neutral"
                icon="i-lucide-x"
                label="Remove"
                @click="clearLogo"
              />
            </template>
          </div>
        </template>

        <template #stop-languages>
          <UFormField>
            <template #label>
              Languages the site runs in <InfoTip text="Visitors see the site in their browser's language when it's one of these, and in the default language otherwise. They can switch between them, and your content should exist in each." />
            </template>
            <PtLanguagePicker
              v-model="languages"
              v-model:default="defaultLanguage"
              :suggested="['fr', 'es', 'pt', 'ar']"
              :disabled="!canWrite"
            />
          </UFormField>
        </template>

        <template #stop-signup>
          <fieldset :disabled="!can('pt.campaigns.write')">
            <PtSetupForm
              v-model="draft.setup"
              :template-key="campaign.template_key ?? 'generic'"
              :with-cadence="false"
              :with-length="false"
              :dated="campaign.kind === 'side'"
            >
              <template #after-dates>
                <UFormField :ui="{ label: 'text-base font-semibold' }">
                  <template #label>
                    Timezone <InfoTip text="Campaign days begin at midnight in this timezone." />
                  </template>
                  <USelectMenu
                    v-model="draft.timezone"
                    :items="ptTimezones()"
                    class="w-full sm:w-80"
                  />
                </UFormField>
              </template>
            </PtSetupForm>
          </fieldset>
        </template>
      </PtLandingEditor>

      <UCard v-else-if="step === 'content'">
        <template #header>
          <h2 class="font-semibold">
            Prayer content
            <InfoTip text="Use a library as it is (fixes and new translations reach you automatically), change it to suit your site, or write your own." />
          </h2>
        </template>
        <UFormField
          :ui="{ label: 'text-base font-semibold' }"
          class="pb-6"
        >
          <template #label>
            Location (optional) <InfoTip text="Where the people you pray for are. Libraries use its name." />
          </template>
          <PtLocationSearch v-model="draft.location" />
        </UFormField>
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
                How your place is written <InfoTip text="Its name in each language, and how to say “in” and “of” it. Libraries use these to name your place." />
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
              :status="locationSave.status === 'idle' ? contentFieldsSave.status : locationSave.status"
              :error="locationSave.error ?? contentFieldsSave.error"
              class="me-auto"
              @retry="locationSave.error ? locationSave.retry() : contentFieldsSave.retry()"
            />
            <UButton
              label="Next up: About page"
              trailing-icon="i-lucide-arrow-right"
              :loading="moving"
              @click="continueFromContent"
            />
          </div>
        </template>
      </UCard>

      <PtLookEditor
        v-else-if="step === 'about'"
        key="about"
        ref="lookEditor"
        :campaign-id="campaign.id"
        :cards="['about']"
        guided
        @saved="goTo('publish')"
      />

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

    <PtImagePicker
      :open="logoPicker"
      :language="site?.site.default_language ?? 'en'"
      crop-next
      alt-optional
      @update:open="(v) => { if (!v) logoPicker = false }"
      @select="pickedLogo"
    />
    <PtCropModal
      v-model:open="logoCropOpen"
      :src="logoCrop?.src ?? null"
      use="logo"
      :crop="logoCrop?.crop"
      @done="croppedLogo"
    />
  </div>
</template>
