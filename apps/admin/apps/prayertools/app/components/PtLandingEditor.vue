<script setup lang="ts">
// The landing page editor: the standard sections and the champion's custom
// sections, one row each, in the order the page shows them. The champion
// writes the "why" and about texts and custom sections, hides sections they don't need,
// moves any section below the top one up or down,
// and chooses whether stories show and, on a side campaign, which ones. Section headings and standard
// text can be reworded per language; the preview beside the editor shows
// changes as they are made, and they save on their own. With `continueLabel`
// (the setup wizard), one section is open at a time and the rest show as their
// headings: Done ticks the open one and opens the next, and a button saves
// what is still waiting and moves on. In the wizard the top section is two
// stops, the header image and the subtitle, and the wizard's own `stops` (such
// as the campaign name or the color) sit among the sections, each written in
// the slot `stop-<target>`; a stop named for a section, such as the signup
// section, adds its questions to it. `previewExtra` adds the wizard's unsaved answers to the preview,
// and the preview outlines the part of the page the open stop changes.
// It edits one campaign's landing page and hero image;
// section headings and standard text are the site's, shared by all campaigns.
// The color, logo, link-preview description and the About page's text about
// praying together are edited in PtLookEditor; saving here keeps that text.
import { languageFlag } from '@prayertools/shared/languages'
import type { CampaignBranding, CampaignLanding, ImageCrop, TiptapDoc, TranslatableText } from '@prayertools/shared/db/schema'
import { heroImage } from '@prayertools/shared/hero-images'
import { isEmptyDoc } from '@prayertools/shared/tiptap'
import { isTemplateDoc, templateDoc, type TemplateText } from '@prayertools/shared/i18n/landing'
import { LANDING_STORY_LIMIT, customSectionId, customSectionKey, expandHiddenCustom, isSectionHidden, landingOrder, storedLandingOrder } from '@prayertools/shared/landing'
import { videoEmbed } from '@prayertools/shared/video'
import { campaignSegment, campaignUrl } from '@prayertools/shared/campaigns'
import type { PtLandingStop } from '../utils/pt-landing-ui'

const props = defineProps<{
  campaignId: string
  continueLabel?: string
  focus?: string
  stops?: PtLandingStop[]
  previewExtra?: Record<string, unknown>
  // Stops that start ticked, such as the site's color on its second campaign.
  doneTargets?: string[]
  // Why the wizard can't move on yet.
  continueBlocked?: string
}>()
const emit = defineEmits<{ continue: [], open: [target: string], done: [targets: string[]] }>()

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

const { data: site, can } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()

interface Campaign { id: string, slug: string, name: string, kind: 'side' | null, template_key: string | null, landing: CampaignLanding | null, branding: CampaignBranding | null, description: TranslatableText | null, series: string[] }
const { data: campaignData } = useFetch<{ campaign: Campaign }>(() => `/api/pt/campaigns/${props.campaignId}`, { key: `pt-campaign-${props.campaignId}` })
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
const languageItems = computed(() => textLanguages.value.map(l => ({ label: languageName(meta.value, l), value: l, icon: languageFlag(l) })))
// Fields follow the language switcher; their labels name the language while the page has several.
function inLang(label: string) {
  return textLanguages.value.length > 1 ? `${label} (${languageName(meta.value, lang.value)})` : label
}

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
// The About page's hidden sections, edited in PtLookEditor and kept as they are here.
const aboutHidden = ref<string[] | undefined>()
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
  aboutHidden.value = src.landing.about_hidden
  openIds.value = custom.value.filter(c => !c.heading.values[s.site.default_language]).map(c => c.id)
}, { immediate: true })

// The campaign's hero image.
const hero = ref<CampaignBranding>({})
watch(campaign, (c) => {
  hero.value = { ...(c?.branding ?? {}) }
}, { immediate: true })
const heroPicker = ref(false)
function clearHero() {
  hero.value = { ...hero.value, image_url: undefined, image_asset_id: undefined, image_alt: undefined, image_credit: undefined, image_source_url: undefined, image_crop: undefined, focal_x: undefined, focal_y: undefined, tint: undefined }
}
// A chosen image opens in the cropper and becomes the hero once cropped; the
// focus boxes then place it. The template's own hero images are used as they are.
const heroCrop = ref<{ src: string, crop: ImageCrop | null, picked?: Pick<CampaignBranding, 'image_asset_id' | 'image_alt' | 'image_credit'> } | null>(null)
const heroCropOpen = computed({
  get: () => !!heroCrop.value,
  set: (v: boolean) => { if (!v) heroCrop.value = null }
})
function pickedHero(a: { url: string, credit: string | null, asset: { id: string | null, alt: TranslatableText | null } }) {
  heroCrop.value = { src: a.url, crop: null, picked: { image_asset_id: a.asset.id ?? undefined, image_alt: a.asset.alt ?? undefined, image_credit: a.credit ?? undefined } }
  heroPicker.value = false
}
function recropHero() {
  const src = hero.value.image_source_url ?? hero.value.image_url
  if (src) heroCrop.value = { src, crop: hero.value.image_crop ?? null }
}
function croppedHero(r: { url: string, sourceUrl: string, crop: ImageCrop }) {
  hero.value = { ...hero.value, ...heroCrop.value?.picked, image_url: r.url, image_source_url: r.sourceUrl, image_crop: r.crop, focal_x: undefined, focal_y: undefined }
}
function pickedLibraryHero(url: string) {
  hero.value = { ...hero.value, image_url: url, image_asset_id: undefined, image_alt: undefined, image_credit: undefined, image_source_url: undefined, image_crop: undefined, focal_x: undefined, focal_y: undefined }
  heroPicker.value = false
}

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

const whyDoc = computed({
  get: () => why.value[lang.value] ?? null,
  set: (v) => { why.value = { ...why.value, [lang.value]: v } }
})
const aboutDoc = computed({
  get: () => about.value[lang.value] ?? null,
  set: (v) => { about.value = { ...about.value, [lang.value]: v } }
})
const previewKey = usePtPreviewKey()
const whyGuidance = computed(() => ptLandingGuidance('why', source.value?.templateKey))
const aboutGuidance = computed(() => ptLandingGuidance('about', source.value?.templateKey))

// Section headings and standard text: the site's own wording per language
// over the standard wording, which the preview reports for each language it
// shows. Text left equal to the standard wording is not stored.
const { data: strings } = useFetch<{ strings: { key: string, language: string, value: string }[] }>('/api/pt/strings', { key: 'pt-strings' })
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
  onPreviewReady()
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
        savedWording[l] = { ...savedWording[l], [key]: value }
      }
    }
  }
}
const customIds = computed(() => custom.value.map(c => c.id))
const pageOrder = computed(() => landingOrder(order.value, customIds.value))
// The rows of the editor: the top section, then the page's order. A custom
// section's row is `custom:<id>` and carries the section.
interface Row {
  key: string
  // The id of the row's element and of the selection: 'why', 'custom-<id>', or a stop's target.
  target: string
  custom?: CustomSection
  stop?: PtLandingStop
  title: string
  description?: string
  icon: string
  required: boolean
  // A wizard question rather than a section of its own: no show switch.
  question?: boolean
  move?: { up: boolean, down: boolean }
  // What the preview outlines while the row is selected.
  focus: { section: string, id?: string, part?: string }
}
const sectionRows = computed<Row[]>(() => ['top', ...pageOrder.value].map((key, i, all) => {
  const id = customSectionId(key)
  const section = id === null ? undefined : custom.value.find(c => c.id === id)
  return {
    key,
    target: section ? `custom-${section.id}` : key,
    custom: section,
    ...ptLandingSectionInfo(section ? 'custom' : key),
    ...(key === 'stories' && side.value ? { description: 'Stories from people who prayed, ones you choose for this campaign.' } : {}),
    title: section ? section.heading.values[site.value?.site.default_language ?? ''] || 'New section' : sectionTitle(key),
    required: !section && !(meta.value?.landing.hideable ?? []).includes(key),
    move: key === 'top' || !canWrite.value ? undefined : { up: i > 1, down: i < all.length - 1 },
    focus: section ? { section: 'custom', id: section.id } : { section: key }
  }
}))
// The wizard asks the top section as two stops, and its own stops among the sections.
const sections = computed<Row[]>(() => {
  if (!wizard.value) return sectionRows.value
  const rows = sectionRows.value.flatMap((r): Row[] => r.key !== 'top'
    ? [r]
    : [
        { ...r, key: 'top-image', target: 'top-image', question: true, title: 'Header image', description: 'The picture at the top of the page, behind the campaign name.', icon: 'i-lucide-image' },
        { ...r, key: 'top-subtitle', target: 'top-subtitle', question: true, title: 'Subtitle', description: 'Optional. A sentence under the campaign name.', icon: 'i-lucide-text', focus: { section: 'top', part: 'subtitle' } }
      ])
  for (const stop of props.stops ?? []) {
    const section = rows.findIndex(r => r.target === stop.target)
    if (section >= 0) {
      rows[section] = { ...rows[section]!, stop }
      continue
    }
    const row: Row = { key: stop.target, target: stop.target, stop, question: true, title: stop.title ?? stop.target, description: stop.description, icon: stop.icon ?? 'i-lucide-circle-help', required: true, focus: stop.focus }
    const at = stop.after ? rows.findIndex(r => r.target === stop.after) + 1 : 0
    rows.splice(at, 0, row)
  }
  return rows
})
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

// Dragging a section by its handle collapses every section to its heading, so
// the whole list fits on screen. `dropAt` is where it would land in `pageOrder`.
const dragKey = ref<string | null>(null)
const dragging = ref(false)
const dropAt = ref<number | null>(null)
function rowOf(key: string) {
  const s = sections.value.find(x => x.key === key)
  return s ? document.getElementById(`pt-ed-${s.target}`) : null
}
// Keeps `key`'s row in the same place on screen while the rows around it change height.
function keepInPlace(key: string, change: () => void) {
  const before = rowOf(key)?.getBoundingClientRect().top
  change()
  nextTick(() => {
    const after = rowOf(key)?.getBoundingClientRect().top
    if (before !== undefined && after !== undefined) window.scrollBy(0, after - before)
  })
}
// The window scrolls while a dragged section is held near its top or bottom edge.
const SCROLL_EDGE = 120
let pointerY: number | null = null
let scrollFrame = 0
function trackPointer(e: DragEvent) {
  pointerY = e.clientY
}
function autoScroll() {
  if (pointerY !== null) {
    const above = pointerY - SCROLL_EDGE
    const below = pointerY - (window.innerHeight - SCROLL_EDGE)
    const step = above < 0 ? above : below > 0 ? below : 0
    if (step) window.scrollBy(0, Math.max(-24, Math.min(24, step / 3)))
  }
  scrollFrame = requestAnimationFrame(autoScroll)
}
function stopAutoScroll() {
  document.removeEventListener('dragover', trackPointer)
  cancelAnimationFrame(scrollFrame)
  pointerY = null
}
onBeforeUnmount(stopAutoScroll)
function onDragStart(key: string) {
  dragKey.value = key
  document.addEventListener('dragover', trackPointer)
  scrollFrame = requestAnimationFrame(autoScroll)
  // Changing the page during dragstart cancels the drag in Chrome.
  setTimeout(() => {
    if (dragKey.value !== key) return
    keepInPlace(key, () => {
      dragging.value = true
    })
  })
}
function onDragOver(e: DragEvent, key: string) {
  if (!dragKey.value) return
  e.preventDefault()
  const box = (e.currentTarget as HTMLElement).getBoundingClientRect()
  const i = pageOrder.value.indexOf(key)
  dropAt.value = e.clientY < box.top + box.height / 2 ? i : i + 1
}
// After a drop, the drop has already ended the drag.
function endDrag() {
  stopAutoScroll()
  const key = dragKey.value
  if (!key) return
  dragKey.value = null
  dropAt.value = null
  if (!dragging.value) return
  keepInPlace(key, () => {
    dragging.value = false
  })
}
function onDrop() {
  stopAutoScroll()
  const key = dragKey.value
  const at = dropAt.value
  if (!key || at === null) return endDrag()
  const from = pageOrder.value.indexOf(key)
  const list = pageOrder.value.filter(k => k !== key)
  list.splice(at > from ? at - 1 : at, 0, key)
  order.value = storedLandingOrder(list, customIds.value)
  dragKey.value = null
  dropAt.value = null
  nextTick(() => keepInPlace(key, () => {
    dragging.value = false
  }))
  // The preview scrolls to the section once it shows the new order.
  const id = customSectionId(key)
  selected.value = id === null ? key : `custom-${id}`
  preview.value?.focus(id === null ? key : 'custom', id ?? undefined, true)
}
// The line where the dragged section would land: before a row, or after the last one.
function dropLine(key: string): 'before' | 'after' | null {
  if (dropAt.value === null || !dragKey.value) return null
  const from = pageOrder.value.indexOf(dragKey.value)
  if (dropAt.value === from || dropAt.value === from + 1) return null
  const i = pageOrder.value.indexOf(key)
  if (dropAt.value === i) return 'before'
  if (dropAt.value === i + 1 && i === pageOrder.value.length - 1) return 'after'
  return null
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
// A story the champion writes here is published at once; a side campaign that chose its stories also gets it.
const storyForm = reactive({ open: false, body: '', name: '', useName: false, saving: false })
async function addStory() {
  storyForm.saving = true
  try {
    const res = await $fetch<{ id: string }>('/api/pt/stories', { method: 'POST', body: { body: storyForm.body, name: storyForm.name, use_name: storyForm.useName, campaign_id: props.campaignId } })
    await loadStories()
    if (side.value && storyIds.value) chooseStory(res.id, true)
    preview.value?.reload()
    Object.assign(storyForm, { open: false, body: '', name: '', useName: false })
    toast.ok('Story added')
  } catch (err) {
    toast.fail(err)
  } finally {
    storyForm.saving = false
  }
}
function chooseStory(id: string, on: boolean) {
  const ids = chosenStoryIds.value.filter(x => x !== id)
  storyIds.value = on ? [...ids, id] : ids
}

// A new section shows even when every custom section so far is hidden. It
// goes to the bottom of the page and opens for editing.
function addSection() {
  const l = site.value!.site.default_language
  const id = crypto.randomUUID()
  const list = [...pageOrder.value, customSectionKey(id)]
  hidden.value = expandHiddenCustom(hidden.value, customIds.value)
  custom.value.push({ id, heading: { source: l, values: { [l]: '' }, stale: [] }, body: {} })
  order.value = storedLandingOrder(list, customIds.value)
  openIds.value = [...openIds.value, id]
  if (wizard.value) activeTarget.value = `custom-${id}`
  select('custom', id)
  nextTick(() => document.getElementById(`pt-ed-custom-${id}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' }))
}
function setOpen(id: string, open: boolean) {
  openIds.value = open ? [...new Set([...openIds.value, id])] : openIds.value.filter(x => x !== id)
}

// In the wizard one row is open (by target: 'why', 'custom-<id>' or a stop's); Done ticks it and opens the next.
const wizard = computed(() => !!props.continueLabel)
// The wizard's rows for what the checklist or a click on the preview names: the top section is the header image.
const wizardTarget = (target: string) => target === 'top' || target === 'image' ? 'top-image' : target
const activeTarget = ref<string | null>(props.continueLabel ? wizardTarget(props.focus ?? props.stops?.[0]?.target ?? 'top') : null)
const doneTargets = ref<string[]>([...(props.doneTargets ?? [])])
watch(activeTarget, (t) => {
  if (t) emit('open', t)
})
watch(doneTargets, t => emit('done', t))
function selectTarget(target: string) {
  const row = sections.value.find(r => r.target === target)
  if (row) selectRow(row)
}
function openSection(target: string) {
  if (activeTarget.value === target) return
  activeTarget.value = target
  selectTarget(target)
  // Scrolls once the sections have finished growing and shrinking (300 ms), so it lands where the section ends up.
  setTimeout(() => document.getElementById(`pt-ed-${target}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' }), 320)
}
const finishing = ref<string | null>(null)
async function finishSection(target: string) {
  const stop = sections.value.find(r => r.target === target)?.stop
  if (stop?.done) {
    finishing.value = target
    try {
      if (!await stop.done()) return
    } finally {
      finishing.value = null
    }
  }
  if (!doneTargets.value.includes(target)) doneTargets.value = [...doneTargets.value, target]
  const targets = sections.value.map(x => x.target)
  const following = targets.slice(targets.indexOf(target) + 1).find(t => !doneTargets.value.includes(t)) ?? targets.find(t => !doneTargets.value.includes(t))
  activeTarget.value = null
  if (following) openSection(following)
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

const draft = computed(() => ({ ...props.previewExtra, landing: { subtitle: subtitle.value, why: why.value, about: about.value, together: together.value, hidden: hidden.value, order: order.value, stories: stories.value, story_ids: storyIds.value, custom: custom.value, about_hidden: aboutHidden.value }, description: source.value?.description ?? null, branding: hero.value, strings: wording.value[lang.value] ?? {} }))
const preview = ref<{ focus: (section: string, id?: string, afterRender?: boolean, part?: string) => void, reload: () => void }>()

// The selected section ('why', or 'custom-<id>' for one custom section) stays
// highlighted here and in the preview until another one is chosen.
const selected = ref<string | null>(null)
function select(section: string, id?: string) {
  const target = id ? `custom-${id}` : section
  if (selected.value === target) return
  selected.value = target
  preview.value?.focus(section, id)
}
function selectRow(row: Row) {
  if (selected.value === row.target) return
  selected.value = row.target
  preview.value?.focus(row.focus.section, row.focus.id, false, row.focus.part)
}
// `focus` names a section to select and scroll to once the page is loaded. In
// the wizard the rows before it count as done, as when setup is resumed.
watch(source, async (s, before) => {
  if (!s || before) return
  if (wizard.value && activeTarget.value) {
    const targets = sections.value.map(r => r.target)
    doneTargets.value = [...new Set([...doneTargets.value, ...targets.slice(0, Math.max(0, targets.indexOf(activeTarget.value)))])]
  }
  const target = wizard.value ? activeTarget.value : props.focus
  if (!target) return
  const row = sections.value.find(r => r.target === target)
  selected.value = target
  await nextTick()
  if (row) preview.value?.focus(row.focus.section, row.focus.id, true, row.focus.part)
  document.getElementById(`pt-ed-${target}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}, { immediate: true })
function onPreviewSelect(section: string, id?: string) {
  if (id && !openIds.value.includes(id)) openIds.value = [...openIds.value, id]
  selected.value = id ? `custom-${id}` : wizard.value ? wizardTarget(section) : section
  if (wizard.value) activeTarget.value = selected.value
  nextTick(() => document.getElementById(`pt-ed-${selected.value}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' }))
}
// A frame that has just loaded outlines the selected row again.
function onPreviewReady() {
  const row = sections.value.find(r => r.target === selected.value)
  if (row) preview.value?.focus(row.focus.section, row.focus.id, false, row.focus.part)
}

const landingValue = () => ({ subtitle: subtitle.value, why: why.value, about: about.value, together: together.value, hidden: hidden.value, order: order.value, stories: stories.value, story_ids: storyIds.value, custom: custom.value, about_hidden: aboutHidden.value })
// Saved without refetching, so what is typed while a save runs stays.
async function persist() {
  if (canWrite.value) await $fetch(`/api/pt/campaigns/${props.campaignId}`, { method: 'PATCH', body: { landing: landingValue(), branding: hero.value } })
  else await saveTranslation()
  await saveWording()
}
const { status: saveStatus, error: saveError, reset: markSaved, flush, retry } = usePtAutosave(() => ({ landing: landingValue(), branding: hero.value, wording: wording.value }), persist)
// What was loaded counts as saved.
watch([source, campaign, strings], () => nextTick(markSaved), { immediate: true })
defineExpose({ flush })
const continuing = ref(false)
async function next() {
  continuing.value = true
  try {
    if (await flush()) emit('continue')
  } finally {
    continuing.value = false
  }
}

// Translators save each translation field by field, in every language they write.
async function saveTranslation() {
  for (const l of textLanguages.value) {
    if (l === site.value!.site.default_language) continue
    const put = (body: Record<string, unknown>) => $fetch('/api/pt/site/translation', { method: 'PUT', body: { lang: l, campaignId: props.campaignId, ...body } })
    if (subtitle.value?.values[l] !== undefined) await put({ field: 'subtitle', value: subtitle.value.values[l] })
    if (why.value[l]) await put({ field: 'why', value: why.value[l] })
    if (about.value[l]) await put({ field: 'about', value: about.value[l] })
    if (together.value[l]) await put({ field: 'together', value: together.value[l] })
    for (const s of custom.value) {
      if (s.heading.values[l] !== undefined) await put({ field: 'custom', sectionId: s.id, part: 'heading', value: s.heading.values[l] })
      if (s.body[l]) await put({ field: 'custom', sectionId: s.id, part: 'body', value: s.body[l] })
      if (s.button_label?.values[l] !== undefined) await put({ field: 'custom', sectionId: s.id, part: 'button_label', value: s.button_label.values[l] })
    }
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
          :items="languageItems"
          :icon="languageFlag(lang)"
          class="w-44 lg:hidden"
        />
        <UButton
          :href="ptPreviewUrl(source?.url ?? site.url, previewKey)"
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
        <div
          v-for="s in sections"
          :key="s.key"
          class="relative"
          @dragover="s.move && onDragOver($event, s.key)"
          @drop.prevent="onDrop"
        >
          <div
            v-if="dropLine(s.key)"
            class="absolute inset-x-0 h-1 rounded-full bg-(--ui-primary)"
            :class="dropLine(s.key) === 'before' ? '-top-2.5' : '-bottom-2.5'"
          />
          <PtLandingBox
            :section="s.target"
            :title="s.title"
            :description="s.description"
            :icon="s.icon"
            :selected="selected === s.target"
            :shown="s.question ? undefined : s.required ? null : isShown(s.key)"
            :can-toggle="canWrite"
            :move="s.move"
            :open="wizard ? activeTarget === s.target : s.custom ? openIds.includes(s.custom.id) : undefined"
            :collapsed="dragging"
            :done="doneTargets.includes(s.target)"
            @select="selectRow(s)"
            @activate="wizard && openSection(s.target)"
            @update:shown="(v: boolean) => setShown(s.key, v)"
            @update:open="(v: boolean) => wizard ? (v ? openSection(s.target) : activeTarget = null) : s.custom && setOpen(s.custom.id, v)"
            @move="(by: -1 | 1) => moveSection(s.key, by)"
            @drag-start="onDragStart(s.key)"
            @drag-end="endDrag"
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
                v-if="s.stop"
                class="space-y-4"
              >
                <slot :name="`stop-${s.target}`" />
              </div>
              <div
                v-if="PT_LANDING_TEXT_FIELDS[s.key]"
                class="space-y-3"
              >
                <UFormField
                  v-for="f in PT_LANDING_TEXT_FIELDS[s.key]"
                  :key="f.key"
                  :label="inLang(f.label)"
                >
                  <template #hint>
                    <UButton
                      v-if="isOwnText(f.key) && canEditLang"
                      size="xs"
                      variant="link"
                      color="neutral"
                      label="Revert to default"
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
              </div>

              <template v-if="s.key === 'top' || s.key === 'top-image' || s.key === 'top-subtitle'">
                <div class="space-y-4">
                  <UFormField v-if="s.key !== 'top-subtitle'">
                    <template #label>
                      Hero image <InfoTip text="Shown behind the top of this campaign's page, tinted with your color. The boxes show what wide screens and phones show; drag over the picture to move them." />
                    </template>
                    <div class="space-y-2">
                      <PtHeroFrame
                        v-if="hero.image_url"
                        :src="hero.image_url"
                        :x="hero.focal_x ?? 0.5"
                        :y="hero.focal_y ?? 0.5"
                        :disabled="!canWrite"
                        @update:x="(v: number) => { hero = { ...hero, focal_x: v } }"
                        @update:y="(v: number) => { hero = { ...hero, focal_y: v } }"
                      />
                      <div
                        v-if="canWrite"
                        class="flex gap-2"
                      >
                        <UButton
                          size="sm"
                          variant="soft"
                          icon="i-lucide-image"
                          :label="hero.image_url ? 'Change image' : 'Choose an image'"
                          @click="heroPicker = true"
                        />
                        <UButton
                          v-if="hero.image_url && !heroImage(hero.image_url)"
                          size="sm"
                          variant="soft"
                          icon="i-lucide-crop"
                          label="Crop"
                          @click="recropHero"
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
                  <template v-if="hero.image_url && s.key !== 'top-subtitle'">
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
                        :language="lang"
                        :label="inLang('Image description (alt text)')"
                        help="Read aloud to people who can't see it. Leave it empty if the image is only decoration."
                        :disabled="!canEditLang"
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
                    v-if="s.key !== 'top-image'"
                    v-model="subtitle"
                    :languages="site.site.languages"
                    :default-language="site.site.default_language"
                    :language="lang"
                    :label="inLang('Subtitle')"
                    help="Optional. A sentence shown under the heading at the top of the page."
                    multiline
                    :disabled="!canEditLang"
                  />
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

              <p
                v-else-if="s.key === 'goal' && wizard"
                class="text-sm text-(--ui-text-muted)"
              >
                Shows your goal and how close you are to it. You choose the goal with the signup form, further down.
              </p>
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
                  :language="lang"
                  :label="inLang('Heading')"
                  :disabled="!canEditLang"
                />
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
                <UFormField :label="inLang('Text')">
                  <PtRichEditor
                    :model-value="s.custom.body[lang] ?? null"
                    :dir="dir"
                    :disabled="!canEditLang"
                    min-height="8rem"
                    @update:model-value="setBody(s.custom, $event)"
                  />
                </UFormField>
                <PtTranslatableInput
                  v-model="s.custom.button_label"
                  :languages="site.site.languages"
                  :default-language="site.site.default_language"
                  :language="lang"
                  :label="inLang('Button text')"
                  help="Optional. Shown when a link is set."
                  :disabled="!canEditLang"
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
                </template>
                <div class="flex flex-wrap items-center gap-x-3 gap-y-1">
                  <UButton
                    v-if="canWrite && can('pt.messages.write')"
                    size="sm"
                    variant="soft"
                    icon="i-lucide-plus"
                    label="Add a story"
                    @click="storyForm.open = true"
                  />
                  <UButton
                    v-if="!continueLabel && can('pt.intercessors.read')"
                    :to="`/@${site.org.slug}/site/landing/stories`"
                    variant="link"
                    icon="i-lucide-heart-handshake"
                    label="Stories"
                    class="px-0"
                  />
                </div>
              </div>

              <p
                v-else-if="s.key === 'signup' && continueLabel"
                class="text-sm text-(--ui-text-muted)"
              >
                You can add your own questions to the signup form once the campaign is published, under Landing page › Signup form.
              </p>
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
              <div
                v-if="wizard"
                class="flex items-center justify-end gap-3"
              >
                <PtAutosaveStatus
                  v-if="s.stop?.saving"
                  :status="s.stop.saving.status"
                  :error="s.stop.saving.error"
                  class="me-auto"
                  @retry="s.stop.saving.retry"
                />
                <span
                  v-if="s.stop?.blocked"
                  class="text-sm text-(--ui-text-muted)"
                >{{ s.stop.blocked }}</span>
                <UButton
                  label="Done"
                  :loading="finishing === s.target"
                  :disabled="!!s.stop?.blocked"
                  @click.stop="finishSection(s.target)"
                />
              </div>
            </template>
          </PtLandingBox>
        </div>

        <div class="flex items-center justify-end gap-2 sticky bottom-4 z-20">
          <PtAutosaveStatus
            :status="saveStatus"
            :error="saveError"
            class="rounded-md bg-(--ui-bg) px-2.5 py-1.5 ring ring-(--ui-border)"
            @retry="retry"
          />
          <UButton
            v-if="canWrite"
            color="neutral"
            variant="outline"
            size="lg"
            icon="i-lucide-plus"
            label="Add a section"
            @click="addSection"
          />
          <UButton
            v-if="continueLabel"
            :label="continueLabel"
            size="lg"
            trailing-icon="i-lucide-arrow-right"
            :loading="continuing"
            :disabled="!!continueBlocked"
            @click="next"
          />
        </div>
        <p
          v-if="continueLabel && continueBlocked"
          class="text-end text-sm text-(--ui-text-muted)"
        >
          {{ continueBlocked }}
        </p>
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
      >
        <template
          v-if="textLanguages.length > 1"
          #toolbar
        >
          <span class="shrink-0 text-xs text-(--ui-text-muted)">Editing</span>
          <USelect
            v-model="lang"
            :items="languageItems"
            :icon="languageFlag(lang)"
            size="xs"
            class="w-36"
            aria-label="Language you're editing"
          />
        </template>
      </PtLandingPreview>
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
      :open="heroPicker"
      :language="site!.site.default_language"
      :hero-for="source?.templateKey ?? null"
      crop-next
      alt-optional
      @update:open="(v) => { if (!v) heroPicker = false }"
      @hero="pickedLibraryHero"
      @select="pickedHero"
    />

    <UModal
      v-model:open="storyForm.open"
      title="Add a story"
    >
      <template #body>
        <form
          id="pt-add-story"
          class="space-y-5"
          @submit.prevent="addStory"
        >
          <UFormField
            label="Story"
            required
          >
            <UTextarea
              v-model="storyForm.body"
              :rows="5"
              autoresize
              class="w-full"
            />
          </UFormField>
          <UFormField label="Submitter's name (optional)">
            <UInput
              v-model="storyForm.name"
              class="w-full"
            />
          </UFormField>
          <UCheckbox
            v-model="storyForm.useName"
            :disabled="!storyForm.name.trim()"
            label="Show the submitter's name with the story"
          />
        </form>
      </template>
      <template #footer>
        <div class="flex w-full justify-end gap-2">
          <UButton
            label="Cancel"
            variant="ghost"
            color="neutral"
            @click="storyForm.open = false"
          />
          <UButton
            type="submit"
            form="pt-add-story"
            label="Add story"
            :loading="storyForm.saving"
            :disabled="!storyForm.body.trim()"
          />
        </div>
      </template>
    </UModal>

    <PtCropModal
      v-model:open="heroCropOpen"
      :src="heroCrop?.src ?? null"
      use="hero"
      :crop="heroCrop?.crop"
      @done="croppedHero"
    />

    <PtImagePicker
      :open="!!imagePickerFor"
      :language="site!.site.default_language"
      @update:open="(v) => { if (!v) imagePickerFor = null }"
      @select="(a) => { const s = custom.find(x => x.id === imagePickerFor); if (s) { s.image_url = a.url; s.image_alt = { source: site!.site.default_language, values: { [site!.site.default_language]: a.alt } } } imagePickerFor = null }"
    />
  </div>
</template>
