<script setup lang="ts">
// The landing page editor: the standard sections and the champion's custom
// sections, one row each, in the order the page shows them. The champion
// writes the "why" and about texts and custom sections, hides sections they don't need,
// moves any section below the top one up or down,
// and chooses whether stories show and, on a side campaign, which ones. Section headings and standard
// text can be reworded per language; the preview beside the editor shows
// unsaved changes. It edits one campaign's landing page, short description
// and hero image; section headings, standard text, color and logo are the
// site's, shared by all campaigns.
import { languageFlag } from '@prayertools/shared/languages'
import type { CampaignBranding, CampaignLanding, SiteBranding, TiptapDoc, TranslatableText } from '@prayertools/shared/db/schema'
import { DEFAULT_BRAND_COLOR } from '@prayertools/shared/colors'
import { heroImage } from '@prayertools/shared/hero-images'
import { isEmptyDoc } from '@prayertools/shared/tiptap'
import { isTemplateDoc, templateDoc, type TemplateText } from '@prayertools/shared/i18n/landing'
import { LANDING_STORY_LIMIT, customSectionId, customSectionKey, expandHiddenCustom, isSectionHidden, landingOrder, storedLandingOrder } from '@prayertools/shared/landing'
import { videoEmbed } from '@prayertools/shared/video'
import { campaignSegment, campaignUrl } from '@prayertools/shared/campaigns'

const props = withDefaults(defineProps<{ saveLabel?: string, campaignId: string }>(), { saveLabel: 'Save landing page' })
const emit = defineEmits<{ saved: [] }>()

interface CustomSection {
  id: string
  heading: TranslatableText
  body: Record<string, Record<string, any>>
  image_url?: string
  image_alt?: TranslatableText
  video_url?: string
  button_label?: TranslatableText
  button_url?: string
}
interface Story { id: string, name: string | null, body: string, use_name: boolean, published: boolean, may_publish: boolean, campaign_id: string | null, campaign_name: string | null }

const { data: site, refresh: refreshSite, can } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()

interface Campaign { id: string, slug: string, name: string, kind: 'side' | null, template_key: string | null, landing: CampaignLanding | null, branding: CampaignBranding | null, description: TranslatableText | null, series: string[] }
const { data: campaignData, refresh: refreshCampaign } = useFetch<{ campaign: Campaign }>(() => `/api/pt/campaigns/${props.campaignId}`, { key: `pt-campaign-${props.campaignId}` })
const campaign = computed(() => campaignData.value?.campaign ?? null)
const side = computed(() => campaign.value?.kind === 'side')
// The campaign on the site's root address is previewed there; others at their own path.
const segment = computed(() => campaign.value ? campaignSegment(campaign.value, site.value?.currentCampaign?.id) : null)
const source = computed(() => {
  const s = site.value
  const c = campaign.value
  if (!s || !c) return null
  return {
    landing: c.landing ?? {},
    description: c.description,
    templateKey: c.template_key,
    url: campaignUrl(s.url, c, s.currentCampaign?.id)
  }
})
const refresh = () => Promise.all([refreshCampaign(), refreshSite()])

// The page's texts are written in the interface-translated languages; content-only ones show the interface in English.
const textLanguages = computed(() => (site.value?.site.languages ?? []).filter(l => l === site.value?.site.default_language || !!meta.value?.uiLanguages.includes(l)))
const lang = ref('en')
watch([site, textLanguages], ([s, langs]) => {
  if (s && !langs.includes(lang.value)) lang.value = s.site.default_language
}, { immediate: true })
const isSource = computed(() => lang.value === site.value?.site.default_language)
const canWrite = computed(() => can('pt.site.write'))
const canEditLang = computed(() => isSource.value ? canWrite.value : can('pt.content.translate'))
const aiTranslate = usePtAiTranslate()
const dir = computed(() => meta.value?.languages.find(l => l.code === lang.value)?.dir ?? 'ltr')

const why = ref<Record<string, Record<string, any> | null>>({})
const about = ref<typeof why.value>({})
const together = ref<typeof why.value>({})
const hidden = ref<string[]>([])
// The champion's own section order; absent while the page uses the default order.
const order = ref<string[] | undefined>()
const stories = ref(true)
const storyIds = ref<string[] | undefined>()
const custom = ref<CustomSection[]>([])
const subtitle = ref<TranslatableText | null>(null)
const description = ref<TranslatableText | null>(null)
const openIds = ref<string[]>([])
watch(source, (src) => {
  const s = site.value
  if (!s || !src) return
  why.value = withTemplateText('why', (src.landing.why ?? {}) as Record<string, TiptapDoc>, src.templateKey, s.site.languages, s.site.default_language)
  about.value = withTemplateText('about', (src.landing.about ?? {}) as Record<string, TiptapDoc>, src.templateKey, s.site.languages, s.site.default_language)
  together.value = withTemplateText('together', (src.landing.together ?? {}) as Record<string, TiptapDoc>, src.templateKey, s.site.languages, s.site.default_language)
  hidden.value = [...(src.landing.hidden ?? meta.value?.templates.find(t => t.key === src.templateKey)?.hiddenSections ?? [])]
  order.value = src.landing.order ? [...src.landing.order] : undefined
  stories.value = src.landing.stories !== false
  storyIds.value = src.landing.story_ids ? [...src.landing.story_ids] : undefined
  custom.value = JSON.parse(JSON.stringify(src.landing.custom ?? []))
  subtitle.value = src.landing.subtitle ?? null
  description.value = src.description
  openIds.value = custom.value.filter(c => !c.heading.values[s.site.default_language]).map(c => c.id)
}, { immediate: true })

// The campaign's hero image, and the site's color and logo.
const hero = ref<CampaignBranding>({})
watch(campaign, (c) => {
  hero.value = { ...(c?.branding ?? {}) }
}, { immediate: true })
const brand = ref<SiteBranding>({})
watch(site, (s) => {
  if (s) brand.value = { ...(s.site.branding as SiteBranding) }
}, { immediate: true })
const brandColor = computed({
  get: () => brand.value.color ?? DEFAULT_BRAND_COLOR,
  // The default color is not stored, so choosing it clears the override.
  set: (v: string) => { brand.value = { ...brand.value, color: v.toLowerCase() === DEFAULT_BRAND_COLOR ? undefined : v } }
})
const heroPicker = ref<'image' | 'logo' | null>(null)
function clearHero() {
  hero.value = { ...hero.value, image_url: undefined, image_asset_id: undefined, image_alt: undefined, image_credit: undefined, focal_x: undefined, focal_y: undefined, tint: undefined }
}
function pickedHero(a: { url: string, credit: string | null, asset: { id: string, alt: TranslatableText | null, focal_x: number, focal_y: number } }) {
  if (heroPicker.value === 'logo') brand.value = { ...brand.value, logo_url: a.url, logo_asset_id: a.asset.id }
  else hero.value = { ...hero.value, image_url: a.url, image_asset_id: a.asset.id, image_alt: a.asset.alt ?? undefined, image_credit: a.credit ?? undefined, focal_x: a.asset.focal_x, focal_y: a.asset.focal_y }
  heroPicker.value = null
}
function pickedLibraryHero(url: string) {
  hero.value = { ...hero.value, image_url: url, image_asset_id: undefined, image_alt: undefined, image_credit: undefined, focal_x: undefined, focal_y: undefined }
  heroPicker.value = null
}
function comparable(o: object | null | undefined) {
  const r = (o ?? {}) as Record<string, unknown>
  return JSON.stringify(Object.keys(r).sort().filter(k => r[k] !== undefined && r[k] !== null && r[k] !== '').map(k => [k, r[k]]))
}
const brandDirty = computed(() => comparable(brand.value) !== comparable(site.value?.site.branding))

// Until the site writes its own "why" or about text in its default language,
// each language without its own text starts from the template's standard text.
function withTemplateText(kind: TemplateText, own: Record<string, TiptapDoc>, templateKey: string | null, languages: string[], defaultLanguage: string) {
  const out = { ...own }
  if (own[defaultLanguage] && !isEmptyDoc(own[defaultLanguage])) return out
  for (const l of languages) {
    const standard = templateDoc(kind, templateKey, l)
    if (standard && (!out[l] || isEmptyDoc(out[l]))) out[l] = standard
  }
  return out
}
const whyIsStandard = computed(() => isTemplateDoc('why', why.value[lang.value] as TiptapDoc | null | undefined, source.value?.templateKey, lang.value))
const aboutIsStandard = computed(() => isTemplateDoc('about', about.value[lang.value] as TiptapDoc | null | undefined, source.value?.templateKey, lang.value))
const togetherIsStandard = computed(() => isTemplateDoc('together', together.value[lang.value] as TiptapDoc | null | undefined, source.value?.templateKey, lang.value))

const whyDoc = computed({
  get: () => why.value[lang.value] ?? null,
  set: (v) => { why.value = { ...why.value, [lang.value]: v } }
})
const aboutDoc = computed({
  get: () => about.value[lang.value] ?? null,
  set: (v) => { about.value = { ...about.value, [lang.value]: v } }
})
const togetherDoc = computed({
  get: () => together.value[lang.value] ?? null,
  set: (v) => { together.value = { ...together.value, [lang.value]: v } }
})
const aboutPageUrl = computed(() => source.value ? `${source.value.url.replace(/\/$/, '')}/about` : null)
const whyGuidance = computed(() => ptLandingGuidance('why', source.value?.templateKey))
const aboutGuidance = computed(() => ptLandingGuidance('about', source.value?.templateKey))

// Section headings and standard text: the site's own wording per language
// over the standard wording, which the preview reports for each language it
// shows. Text left equal to the standard wording is not stored.
const { data: strings, refresh: refreshStrings } = useFetch<{ strings: { key: string, language: string, value: string }[] }>('/api/pt/strings', { key: 'pt-strings' })
const wording = ref<Record<string, Record<string, string>>>({})
let savedWording: Record<string, Record<string, string>> = {}
watch([strings, site], () => {
  if (!site.value) return
  const out: Record<string, Record<string, string>> = Object.fromEntries(site.value.site.languages.map(l => [l, {}]))
  for (const row of strings.value?.strings ?? []) {
    if (out[row.language]) out[row.language]![row.key] = row.value
  }
  wording.value = out
  savedWording = JSON.parse(JSON.stringify(out))
}, { immediate: true })
const standardWording = ref<Record<string, Record<string, string>>>({})
function onPreviewDefaults(defaults: Record<string, string>) {
  standardWording.value = { ...standardWording.value, [lang.value]: defaults }
}
function textValue(key: string) {
  return wording.value[lang.value]?.[key] ?? standardWording.value[lang.value]?.[key] ?? ''
}
function setText(key: string, value: string) {
  wording.value = { ...wording.value, [lang.value]: { ...wording.value[lang.value], [key]: value } }
}
function isOwnText(key: string) {
  const own = wording.value[lang.value]?.[key]
  return own !== undefined && own.trim() !== (standardWording.value[lang.value]?.[key] ?? '').trim()
}
function resetText(key: string) {
  const { [key]: _removed, ...rest } = wording.value[lang.value] ?? {}
  wording.value = { ...wording.value, [lang.value]: rest }
}
function sectionTitle(key: string) {
  const titleKey = PT_LANDING_TEXT_FIELDS[key]?.[0]?.key
  return (titleKey && textValue(titleKey).trim()) || ptLandingSectionInfo(key).title
}
async function saveWording() {
  const s = site.value!
  for (const l of s.site.languages) {
    if (l === s.site.default_language ? !canWrite.value : !can('pt.content.translate')) continue
    const current = wording.value[l] ?? {}
    const saved = savedWording[l] ?? {}
    for (const key of new Set([...Object.keys(current), ...Object.keys(saved)])) {
      let value = (current[key] ?? '').trim()
      if (value === (standardWording.value[l]?.[key] ?? '').trim()) value = ''
      if (value !== (saved[key] ?? '').trim()) {
        await $fetch('/api/pt/strings', { method: 'PUT', body: { key, language: l, value } })
      }
    }
  }
  await refreshStrings()
}
const customIds = computed(() => custom.value.map(c => c.id))
const pageOrder = computed(() => landingOrder(order.value, customIds.value))
// The rows of the editor: the top section, then the page's order. A custom
// section's row is `custom:<id>` and carries the section.
const sections = computed(() => ['top', ...pageOrder.value].map((key, i, all) => {
  const id = customSectionId(key)
  const section = id === null ? undefined : custom.value.find(c => c.id === id)
  return {
    key,
    // The id of the row's element and of the selection: 'why', or 'custom-<id>'.
    target: section ? `custom-${section.id}` : key,
    custom: section,
    ...ptLandingSectionInfo(section ? 'custom' : key),
    ...(key === 'stories' && side.value ? { description: 'Stories from people who prayed, ones you choose for this campaign.' } : {}),
    title: section ? section.heading.values[site.value?.site.default_language ?? ''] || 'New section' : sectionTitle(key),
    required: !section && !(meta.value?.landing.hideable ?? []).includes(key),
    move: key === 'top' || !canWrite.value ? undefined : { up: i > 1, down: i < all.length - 1 }
  }
}))
// The stories section shows only when it is not hidden and the stories flag is on.
function isShown(key: string) {
  return !isSectionHidden(hidden.value, key) && (key !== 'stories' || stories.value)
}
function setShown(key: string, show: boolean) {
  // A switch on one custom section replaces a stored "every custom section" entry with one entry per section.
  const current = customSectionId(key) === null ? hidden.value : expandHiddenCustom(hidden.value, customIds.value)
  hidden.value = show ? current.filter(x => x !== key) : [...new Set([...current, key])]
  if (key === 'stories') stories.value = show
}
function moveSection(key: string, by: -1 | 1) {
  const list = [...pageOrder.value]
  const i = list.indexOf(key)
  const j = i + by
  if (i < 0 || j < 0 || j >= list.length) return
  ;[list[i], list[j]] = [list[j]!, list[i]!]
  order.value = storedLandingOrder(list, customIds.value)
}

const { data: storyData, execute: loadStories } = useFetch<{ stories: Story[] }>('/api/pt/stories', { key: 'pt-stories', immediate: false })
watch(() => can('pt.intercessors.read'), (ok) => {
  if (ok) loadStories()
}, { immediate: true })
// A side campaign shows the stories it chose, or until it chooses, the published ones from its series.
const pickableStories = computed(() => (storyData.value?.stories ?? []).filter(s => s.may_publish))
const chosenStoryIds = computed(() => storyIds.value
  ?? pickableStories.value.filter(s => s.published && s.campaign_id && campaign.value?.series.includes(s.campaign_id)).slice(0, LANDING_STORY_LIMIT).map(s => s.id))
const landingStories = computed(() => side.value
  ? pickableStories.value.filter(s => chosenStoryIds.value.includes(s.id))
  : (storyData.value?.stories ?? []).filter(s => s.published))
function chooseStory(id: string, on: boolean) {
  const ids = chosenStoryIds.value.filter(x => x !== id)
  storyIds.value = on ? [...ids, id] : ids
}

// A new section shows even when every custom section so far is hidden. It
// takes its default place in the order and opens for editing.
function addSection() {
  const l = site.value!.site.default_language
  const id = crypto.randomUUID()
  hidden.value = expandHiddenCustom(hidden.value, customIds.value)
  custom.value.push({ id, heading: { source: l, values: { [l]: '' }, stale: [] }, body: {} })
  openIds.value = [...openIds.value, id]
  select('custom', id)
  nextTick(() => document.getElementById(`pt-ed-custom-${id}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' }))
}
function setOpen(id: string, open: boolean) {
  openIds.value = open ? [...new Set([...openIds.value, id])] : openIds.value.filter(x => x !== id)
}
const removeId = ref<string | null>(null)
const removeOpen = computed({
  get: () => !!removeId.value,
  set: (v: boolean) => { if (!v) removeId.value = null }
})
function removeSection() {
  const key = customSectionKey(removeId.value!)
  custom.value = custom.value.filter(s => s.id !== removeId.value)
  hidden.value = hidden.value.filter(x => x !== key)
  order.value = storedLandingOrder(order.value?.filter(x => x !== key), customIds.value)
  removeId.value = null
}
// Kept out of the template, where vue-tsc misreads "//" in an attribute value.
const LINK_PLACEHOLDER = 'https://'
function setBody(s: CustomSection, doc: unknown) {
  s.body = { ...s.body, [lang.value]: doc as CustomSection['body'][string] }
}
function clearImage(s: CustomSection) {
  s.image_url = undefined
  s.image_alt = undefined
}

const imagePickerFor = ref<string | null>(null)

const videoInput = ref<HTMLInputElement>()
const videoFor = ref<string | null>(null)
const uploadingVideo = ref<string | null>(null)
function videoError(s: CustomSection) {
  return s.video_url?.trim() && !videoEmbed(s.video_url) ? 'Use a YouTube or Vimeo link, or a link to an MP4, WebM or MOV file.' : undefined
}
function clearVideo(s: CustomSection) {
  s.video_url = undefined
}
function pickVideo(id: string) {
  videoFor.value = id
  videoInput.value?.click()
}
async function uploadVideo(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  const id = videoFor.value
  input.value = ''
  if (!file || !id) return
  uploadingVideo.value = id
  try {
    const form = new FormData()
    form.append('file', file)
    const res = await $fetch<{ url: string }>('/api/pt/videos', { method: 'POST', body: form })
    const s = custom.value.find(x => x.id === id)
    if (s) s.video_url = res.url
  } catch (err) {
    toast.fail(err, 'Upload failed')
  } finally {
    uploadingVideo.value = null
  }
}

const draft = computed(() => ({ landing: { subtitle: subtitle.value, why: why.value, about: about.value, together: together.value, hidden: hidden.value, order: order.value, stories: stories.value, story_ids: storyIds.value, custom: custom.value }, description: description.value, branding: hero.value, brand: brand.value, strings: wording.value[lang.value] ?? {} }))
const preview = ref<{ focus: (section: string, id?: string) => void }>()

// The selected section ('why', or 'custom-<id>' for one custom section) stays
// highlighted here and in the preview until another one is chosen.
const selected = ref<string | null>(null)
function select(section: string, id?: string) {
  const target = id ? `custom-${id}` : section
  if (selected.value === target) return
  selected.value = target
  preview.value?.focus(section, id)
}
function onPreviewSelect(section: string, id?: string) {
  if (id && !openIds.value.includes(id)) openIds.value = [...openIds.value, id]
  selected.value = id ? `custom-${id}` : section
  nextTick(() => document.getElementById(`pt-ed-${selected.value}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' }))
}

const saving = ref(false)
async function save() {
  saving.value = true
  try {
    if (!canWrite.value) {
      await saveTranslation()
      await saveWording()
      await refresh()
      toast.ok('Translation saved')
      return
    }
    const landing = { subtitle: subtitle.value, why: why.value, about: about.value, together: together.value, hidden: hidden.value, order: order.value, stories: stories.value, story_ids: storyIds.value, custom: custom.value }
    await $fetch(`/api/pt/campaigns/${props.campaignId}`, { method: 'PATCH', body: { landing, branding: hero.value, description: description.value } })
    if (brandDirty.value) await $fetch('/api/pt/site', { method: 'PATCH', body: { branding: brand.value } })
    await saveWording()
    await refresh()
    toast.ok('Landing page saved')
    emit('saved')
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}

// Translators save only the current language, one field at a time.
async function saveTranslation() {
  const l = lang.value
  const put = (body: Record<string, unknown>) => $fetch('/api/pt/site/translation', { method: 'PUT', body: { lang: l, campaignId: props.campaignId, ...body } })
  if (subtitle.value?.values[l] !== undefined) await put({ field: 'subtitle', value: subtitle.value.values[l] })
  if (description.value?.values[l] !== undefined) await put({ field: 'description', value: description.value.values[l] })
  if (why.value[l]) await put({ field: 'why', value: why.value[l] })
  if (about.value[l]) await put({ field: 'about', value: about.value[l] })
  if (together.value[l]) await put({ field: 'together', value: together.value[l] })
  for (const s of custom.value) {
    if (s.heading.values[l] !== undefined) await put({ field: 'custom', sectionId: s.id, part: 'heading', value: s.heading.values[l] })
    if (s.body[l]) await put({ field: 'custom', sectionId: s.id, part: 'body', value: s.body[l] })
    if (s.button_label?.values[l] !== undefined) await put({ field: 'custom', sectionId: s.id, part: 'button_label', value: s.button_label.values[l] })
  }
}

async function translateText(kind: TemplateText) {
  const s = site.value!
  const texts = { why, about, together }[kind]
  const src = texts.value[s.site.default_language]
  if (!src) return
  try {
    const res = await $fetch<{ doc: Record<string, any> }>('/api/pt/translate', { method: 'POST', body: { doc: src, from: s.site.default_language, to: lang.value } })
    texts.value = { ...texts.value, [lang.value]: res.doc }
  } catch (err) {
    toast.fail(err, 'Translation failed')
  }
}
</script>

<template>
  <div
    v-if="site && source"
    class="space-y-6"
  >
    <div class="flex flex-wrap items-start justify-between gap-4">
      <div>
        <slot name="heading" />
      </div>
      <div class="flex gap-2 items-center">
        <USelect
          v-if="textLanguages.length > 1"
          v-model="lang"
          :items="textLanguages.map(l => ({ label: languageName(meta, l), value: l, icon: languageFlag(l) }))"
          :icon="languageFlag(lang)"
          class="w-44"
        />
        <UButton
          :href="source?.url ?? site.url"
          target="_blank"
          variant="soft"
          icon="i-lucide-external-link"
          label="View page"
          class="lg:hidden"
        />
      </div>
    </div>

    <div class="grid gap-6 lg:grid-cols-[minmax(0,32rem)_minmax(0,1fr)] lg:items-start">
      <div class="min-w-0 space-y-4">
        <PtLandingBox
          v-for="s in sections"
          :key="s.key"
          :section="s.target"
          :title="s.title"
          :description="s.description"
          :icon="s.icon"
          :selected="selected === s.target"
          :shown="s.required ? null : isShown(s.key)"
          :can-toggle="canWrite"
          :move="s.move"
          :open="s.custom ? openIds.includes(s.custom.id) : undefined"
          @select="s.custom ? select('custom', s.custom.id) : select(s.key)"
          @update:shown="(v: boolean) => setShown(s.key, v)"
          @update:open="(v: boolean) => s.custom && setOpen(s.custom.id, v)"
          @move="(by: -1 | 1) => moveSection(s.key, by)"
        >
          <template #actions>
            <UButton
              v-if="(s.key === 'why' || s.key === 'about') && !isSource && canEditLang && aiTranslate"
              size="sm"
              variant="soft"
              icon="i-lucide-languages"
              label="AI translate"
              @click.stop="translateText(s.key as TemplateText)"
            />
            <UButton
              v-if="s.custom && canWrite"
              size="xs"
              variant="ghost"
              color="error"
              icon="i-lucide-trash-2"
              aria-label="Remove section"
              @click="removeId = s.custom.id"
            />
          </template>
          <template #default>
            <div
              v-if="PT_LANDING_TEXT_FIELDS[s.key]"
              class="space-y-3"
            >
              <UFormField
                v-for="f in PT_LANDING_TEXT_FIELDS[s.key]"
                :key="f.key"
                :label="f.label"
              >
                <template #hint>
                  <UButton
                    v-if="isOwnText(f.key) && canEditLang"
                    size="xs"
                    variant="link"
                    color="neutral"
                    label="Use standard wording"
                    class="p-0"
                    @click.stop="resetText(f.key)"
                  />
                </template>
                <UTextarea
                  v-if="f.multiline"
                  :model-value="textValue(f.key)"
                  :rows="2"
                  autoresize
                  :dir="dir"
                  :disabled="!canEditLang"
                  class="w-full"
                  @update:model-value="v => setText(f.key, String(v))"
                />
                <UInput
                  v-else
                  :model-value="textValue(f.key)"
                  :dir="dir"
                  :disabled="!canEditLang"
                  class="w-full"
                  @update:model-value="v => setText(f.key, String(v))"
                />
              </UFormField>
              <p
                v-if="PT_LANDING_TEXT_FIELDS[s.key]!.some(f => textValue(f.key).includes('{site}'))"
                class="text-xs text-(--ui-text-muted)"
              >
                {site} is replaced by the site name.
              </p>
            </div>

            <template v-if="s.key === 'top'">
              <div class="space-y-4">
                <UFormField>
                  <template #label>
                    Hero image <InfoTip text="Shown behind the top of this campaign's page, tinted with your color." />
                  </template>
                  <div class="space-y-2">
                    <div
                      v-if="hero.image_url"
                      class="aspect-video rounded-md overflow-hidden border border-(--ui-border)"
                    >
                      <img
                        :src="hero.image_url"
                        alt=""
                        class="size-full object-cover"
                        :style="{ objectPosition: `${(hero.focal_x ?? 0.5) * 100}% ${(hero.focal_y ?? 0.5) * 100}%` }"
                      >
                    </div>
                    <div
                      v-if="canWrite"
                      class="flex gap-2"
                    >
                      <UButton
                        size="sm"
                        variant="soft"
                        icon="i-lucide-image"
                        :label="hero.image_url ? 'Change image' : 'Choose an image'"
                        @click="heroPicker = 'image'"
                      />
                      <UButton
                        v-if="hero.image_url"
                        size="sm"
                        variant="ghost"
                        color="neutral"
                        icon="i-lucide-x"
                        label="Remove"
                        @click="clearHero"
                      />
                    </div>
                  </div>
                </UFormField>
                <template v-if="hero.image_url">
                  <UFormField>
                    <template #label>
                      Focal point <InfoTip text="Keeps the important part visible when phones crop the image." />
                    </template>
                    <div class="grid grid-cols-2 gap-4">
                      <USlider
                        :model-value="hero.focal_x ?? 0.5"
                        :min="0"
                        :max="1"
                        :step="0.05"
                        :disabled="!canWrite"
                        aria-label="Horizontal focal point"
                        @update:model-value="(v) => { hero = { ...hero, focal_x: v as number } }"
                      />
                      <USlider
                        :model-value="hero.focal_y ?? 0.5"
                        :min="0"
                        :max="1"
                        :step="0.05"
                        :disabled="!canWrite"
                        aria-label="Vertical focal point"
                        @update:model-value="(v) => { hero = { ...hero, focal_y: v as number } }"
                      />
                    </div>
                  </UFormField>
                  <USwitch
                    :model-value="hero.tint !== false"
                    :disabled="!canWrite"
                    label="Tint the image with your color"
                    description="Keeps the heading easy to read on a busy image. Switch it off to show the image as it is."
                    @update:model-value="(v) => { hero = { ...hero, tint: v ? undefined : false } }"
                  />
                  <template v-if="!heroImage(hero.image_url)">
                    <PtTranslatableInput
                      v-model="hero.image_alt"
                      :languages="site.site.languages"
                      :default-language="site.site.default_language"
                      label="Image description (alt text)"
                      required
                      :source-locked="!canWrite"
                    />
                    <UFormField label="Image credit (shown from an info icon on the image)">
                      <UInput
                        v-model="hero.image_credit"
                        class="w-full"
                        :disabled="!canWrite"
                      />
                    </UFormField>
                  </template>
                </template>
                <PtTranslatableInput
                  v-model="subtitle"
                  :languages="site.site.languages"
                  :default-language="site.site.default_language"
                  label="Subtitle"
                  help="Optional. A sentence shown under the heading at the top of the page."
                  multiline
                  :source-locked="!canWrite"
                />
                <PtTranslatableInput
                  v-model="description"
                  :languages="site.site.languages"
                  :default-language="site.site.default_language"
                  label="Search and link-preview description"
                  :help="side ? 'Not shown on the page. Search engines and shared links show it for this campaign\'s page.' : 'Not shown on the page. Search engines, shared links and the Prayer.Tools directory show it while this campaign is on the site\'s address.'"
                  multiline
                  :source-locked="!canWrite"
                />
                <USeparator label="Shared by all campaigns" />
                <fieldset
                  :disabled="!canWrite"
                  class="space-y-4"
                >
                  <PtColorField v-model="brandColor" />
                  <UFormField>
                    <template #label>
                      Logo <InfoTip text="Shown at the top of your site and emails. Without one, the site name is shown." />
                    </template>
                    <div class="flex flex-wrap items-center gap-3">
                      <div
                        v-if="brand.logo_url"
                        class="h-16 rounded-md border border-(--ui-border) bg-(--ui-bg-elevated) p-2"
                      >
                        <img
                          :src="brand.logo_url"
                          alt=""
                          class="h-full object-contain"
                        >
                      </div>
                      <UButton
                        size="sm"
                        variant="soft"
                        icon="i-lucide-image"
                        :label="brand.logo_url ? 'Change logo' : 'Choose a logo'"
                        @click="heroPicker = 'logo'"
                      />
                      <UButton
                        v-if="brand.logo_url"
                        size="sm"
                        variant="ghost"
                        color="neutral"
                        icon="i-lucide-x"
                        label="Remove"
                        @click="brand = { ...brand, logo_url: undefined, logo_asset_id: undefined }"
                      />
                    </div>
                  </UFormField>
                </fieldset>
              </div>
            </template>

            <div
              v-else-if="s.key === 'why'"
              class="space-y-3"
            >
              <UAlert
                v-if="whyGuidance && canEditLang"
                color="neutral"
                variant="subtle"
                icon="i-lucide-lightbulb"
                :description="whyGuidance"
              />
              <PtRichEditor
                v-model="whyDoc"
                :dir="dir"
                :disabled="!canEditLang"
                placeholder="Why should people pray? Who are you praying for?"
              />
              <p
                v-if="whyIsStandard"
                class="text-xs text-(--ui-text-muted)"
              >
                This is the {{ PT_LABELS.template[source?.templateKey ?? ''] ?? 'template' }} template's standard text. Visitors see it until you change it.
              </p>
            </div>

            <div
              v-else-if="s.key === 'about'"
              class="space-y-3"
            >
              <UAlert
                v-if="aboutGuidance && canEditLang"
                color="neutral"
                variant="subtle"
                icon="i-lucide-lightbulb"
                :description="aboutGuidance"
              />
              <PtRichEditor
                v-model="aboutDoc"
                :dir="dir"
                :disabled="!canEditLang"
                placeholder="What is this campaign about? What should people know about the people or place you pray for?"
              />
              <p
                v-if="aboutIsStandard"
                class="text-xs text-(--ui-text-muted)"
              >
                This is the {{ PT_LABELS.template[source?.templateKey ?? ''] ?? 'template' }} template's standard text. Visitors see it until you change it.
              </p>
            </div>

            <template v-else-if="s.custom">
              <PtTranslatableInput
                v-model="s.custom.heading"
                :languages="site.site.languages"
                :default-language="site.site.default_language"
                label="Heading"
                :source-locked="!canWrite"
              />
              <UFormField :label="textLanguages.length > 1 ? `Text (${languageName(meta, lang)})` : 'Text'">
                <PtRichEditor
                  :model-value="s.custom.body[lang] ?? null"
                  :dir="dir"
                  :disabled="!canEditLang"
                  min-height="8rem"
                  @update:model-value="setBody(s.custom, $event)"
                />
              </UFormField>
              <UFormField
                label="Image"
                description="Optional."
              >
                <div class="flex flex-wrap items-center gap-3">
                  <img
                    v-if="s.custom.image_url"
                    :src="s.custom.image_url"
                    alt=""
                    class="h-20 rounded-md object-cover"
                  >
                  <template v-if="canWrite">
                    <UButton
                      size="sm"
                      variant="soft"
                      icon="i-lucide-image"
                      :label="s.custom.image_url ? 'Change image' : 'Add image'"
                      @click="imagePickerFor = s.custom.id"
                    />
                    <UButton
                      v-if="s.custom.image_url"
                      size="sm"
                      variant="ghost"
                      color="neutral"
                      icon="i-lucide-x"
                      label="Remove"
                      @click="clearImage(s.custom)"
                    />
                  </template>
                </div>
              </UFormField>
              <UFormField
                label="Video"
                description="Optional. A YouTube or Vimeo link, or a video file you upload."
                :error="videoError(s.custom)"
              >
                <div class="space-y-2">
                  <UInput
                    v-model="s.custom.video_url"
                    type="url"
                    placeholder="YouTube or Vimeo link"
                    class="w-full"
                    :disabled="!canWrite"
                  />
                  <div
                    v-if="canWrite"
                    class="flex flex-wrap gap-2"
                  >
                    <UButton
                      size="sm"
                      variant="soft"
                      icon="i-lucide-upload"
                      label="Upload a video"
                      :loading="uploadingVideo === s.custom.id"
                      :disabled="!!uploadingVideo"
                      @click="pickVideo(s.custom.id)"
                    />
                    <UButton
                      v-if="s.custom.video_url"
                      size="sm"
                      variant="ghost"
                      color="neutral"
                      icon="i-lucide-x"
                      label="Remove"
                      @click="clearVideo(s.custom)"
                    />
                  </div>
                  <p
                    v-if="canWrite"
                    class="text-xs text-(--ui-text-muted)"
                  >
                    MP4, WebM or MOV up to 100 MB.
                  </p>
                </div>
              </UFormField>
              <PtTranslatableInput
                v-model="s.custom.button_label"
                :languages="site.site.languages"
                :default-language="site.site.default_language"
                label="Button text"
                help="Optional. Shown when a link is set."
                :source-locked="!canWrite"
              />
              <UFormField
                label="Button link"
                description="Web address the button opens."
              >
                <UInput
                  v-model="s.custom.button_url"
                  type="url"
                  :placeholder="LINK_PLACEHOLDER"
                  class="w-full"
                  :disabled="!canWrite"
                />
              </UFormField>
            </template>

            <div
              v-else-if="s.key === 'stories'"
              class="space-y-2"
            >
              <template v-if="side && can('pt.intercessors.read')">
                <p class="text-sm text-(--ui-text-muted)">
                  Choose up to {{ LANDING_STORY_LIMIT }} stories from any campaign on your site. Names show only when the writer allowed it.
                </p>
                <p
                  v-if="!pickableStories.length"
                  class="text-sm text-(--ui-text-muted)"
                >
                  No stories you may publish yet. The page shows the section once you choose one.
                </p>
                <div
                  v-else
                  class="max-h-96 space-y-2 overflow-y-auto"
                >
                  <div
                    v-for="st in pickableStories"
                    :key="st.id"
                    class="rounded-md bg-(--ui-bg-elevated) p-3 text-sm"
                  >
                    <UCheckbox
                      :model-value="chosenStoryIds.includes(st.id)"
                      :disabled="!canWrite || (!chosenStoryIds.includes(st.id) && chosenStoryIds.length >= LANDING_STORY_LIMIT)"
                      @update:model-value="(v) => chooseStory(st.id, !!v)"
                    >
                      <template #label>
                        <span class="line-clamp-3 whitespace-pre-line font-normal">{{ st.body }}</span>
                      </template>
                      <template #description>
                        {{ st.use_name && st.name ? st.name : 'Anonymous' }}<span v-if="st.campaign_name"> · {{ st.campaign_name }}</span>
                      </template>
                    </UCheckbox>
                  </div>
                </div>
                <UButton
                  :to="`/@${site.org.slug}/site/landing/stories`"
                  variant="link"
                  icon="i-lucide-heart-handshake"
                  label="Stories"
                  class="px-0"
                />
              </template>
              <p
                v-if="!side"
                class="text-sm text-(--ui-text-muted)"
              >
                Only stories you publish show, and names only when the writer allowed it.
              </p>
              <template v-if="!side && can('pt.intercessors.read')">
                <p
                  v-if="!landingStories.length"
                  class="text-sm text-(--ui-text-muted)"
                >
                  No stories published yet. The page shows the section once you publish one.
                </p>
                <div
                  v-for="st in landingStories"
                  :key="st.id"
                  class="rounded-md bg-(--ui-bg-elevated) p-3 text-sm"
                >
                  <p class="line-clamp-3 whitespace-pre-line">
                    {{ st.body }}
                  </p>
                  <p class="mt-1 text-xs text-(--ui-text-muted)">
                    {{ st.use_name && st.name ? st.name : 'Anonymous' }}
                  </p>
                </div>
                <UButton
                  :to="`/@${site.org.slug}/site/landing/stories`"
                  variant="link"
                  icon="i-lucide-heart-handshake"
                  label="Stories"
                  class="px-0"
                />
              </template>
            </div>

            <ULink
              v-else-if="s.key === 'signup'"
              :to="`/@${site.org.slug}/site/landing/signup-form`"
              class="inline-flex items-center gap-1 text-sm text-(--ui-primary)"
            >
              Edit the signup form
              <UIcon
                name="i-lucide-arrow-right"
                class="size-4"
              />
            </ULink>
          </template>
        </PtLandingBox>

        <UButton
          v-if="canWrite"
          variant="soft"
          icon="i-lucide-plus"
          label="Add a section"
          @click="addSection"
        />

        <PtLandingBox
          section="about-page"
          title="About page"
          description="A page of its own, linked from the top of the landing page. It shows the About section's text, this text about praying together, and a short note about Prayer.Tools."
          icon="i-lucide-book-open-text"
          :selected="selected === 'about-page'"
          :shown="null"
          :can-toggle="false"
          @select="selected = 'about-page'"
        >
          <template #actions>
            <UButton
              v-if="!isSource && canEditLang && aiTranslate"
              size="sm"
              variant="soft"
              icon="i-lucide-languages"
              label="AI translate"
              @click.stop="translateText('together')"
            />
          </template>
          <div class="space-y-3">
            <UFormField label="Why we pray together">
              <PtRichEditor
                v-model="togetherDoc"
                :dir="dir"
                :disabled="!canEditLang"
                placeholder="Why does praying together matter for this campaign?"
              />
            </UFormField>
            <p
              v-if="togetherIsStandard"
              class="text-xs text-(--ui-text-muted)"
            >
              This is the standard text every campaign starts with. Visitors see it until you change it.
            </p>
            <ULink
              v-if="aboutPageUrl"
              :to="aboutPageUrl"
              target="_blank"
              class="inline-flex items-center gap-1 text-sm"
            >
              Open the About page <UIcon
                name="i-lucide-external-link"
                class="size-3.5"
              />
            </ULink>
          </div>
        </PtLandingBox>

        <div class="flex justify-end sticky bottom-4">
          <UButton
            :label="canWrite ? props.saveLabel : 'Save translation'"
            size="lg"
            icon="i-lucide-save"
            :loading="saving"
            @click="save"
          />
        </div>
      </div>

      <PtLandingPreview
        ref="preview"
        :site-url="site!.url"
        :campaign-slug="segment ?? undefined"
        :lang="lang"
        :default-language="site!.site.default_language"
        :draft="draft"
        class="hidden lg:flex sticky top-20 h-[calc(100dvh-6rem)]"
        @select="onPreviewSelect"
        @defaults="onPreviewDefaults"
      />
    </div>

    <UModal
      v-model:open="removeOpen"
      title="Remove this section?"
      description="Its text in every language is removed when you save the landing page."
    >
      <template #footer>
        <div class="flex gap-2">
          <UButton
            color="error"
            label="Remove"
            @click="removeSection"
          />
          <UButton
            variant="ghost"
            color="neutral"
            label="Cancel"
            @click="removeId = null"
          />
        </div>
      </template>
    </UModal>

    <input
      ref="videoInput"
      type="file"
      accept="video/mp4,video/webm,video/quicktime"
      class="hidden"
      @change="uploadVideo"
    >

    <PtImagePicker
      :open="!!heroPicker"
      :language="site!.site.default_language"
      :hero-for="heroPicker === 'image' ? source?.templateKey ?? null : undefined"
      @update:open="(v) => { if (!v) heroPicker = null }"
      @hero="pickedLibraryHero"
      @select="pickedHero"
    />

    <PtImagePicker
      :open="!!imagePickerFor"
      :language="site!.site.default_language"
      @update:open="(v) => { if (!v) imagePickerFor = null }"
      @select="(a) => { const s = custom.find(x => x.id === imagePickerFor); if (s) { s.image_url = a.url; s.image_alt = { source: site!.site.default_language, values: { [site!.site.default_language]: a.alt } } } imagePickerFor = null }"
    />
  </div>
</template>
