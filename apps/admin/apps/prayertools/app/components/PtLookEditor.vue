<script setup lang="ts">
// The site's look and how one campaign's links show when shared: the color and
// logo (shared by all campaigns), and the campaign's search and link-preview
// description and share image, and the About page's texts: the campaign's own
// section at the top (offered first) and the text about praying together. Each
// is a row that opens on its own. Beside them, the live site
// shows the color and logo, a search result and a shared link show the
// description and image, and the About page shows its text: whichever card was
// last clicked or has the open row. `guided` (the setup wizard) shows one card
// at a time with all its rows open and the other cards as chips: Done saves the
// card, shrinks it to its chip and opens the next one, and a chip opens its
// card again. Once every card is done, a button labelled `saveLabel` leaves the
// editor (`saved`). Leaving the editor saves what is open too.
import type { CampaignBranding, CampaignLanding, ImageCrop, SiteBranding, TiptapDoc, TranslatableText } from '@prayertools/shared/db/schema'
import { DEFAULT_BRAND_COLOR } from '@prayertools/shared/colors'
import { campaignSegment, campaignUrl } from '@prayertools/shared/campaigns'
import { textIn } from '@prayertools/shared/translatable'
import { isEmptyDoc } from '@prayertools/shared/tiptap'
import { isTemplateDoc, templateDoc } from '@prayertools/shared/i18n/landing'
import { languageFlag } from '@prayertools/shared/languages'

const props = withDefaults(defineProps<{ campaignId: string, guided?: boolean, saveLabel?: string, focus?: string }>(), { guided: false, saveLabel: 'Save and continue', focus: undefined })
const emit = defineEmits<{ saved: [] }>()

const { data: site, refresh: refreshSite, can } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()

interface Campaign { id: string, slug: string, kind: 'side' | null, template_key: string | null, landing: CampaignLanding | null, branding: CampaignBranding | null, description: TranslatableText | null }
const { data: campaignData, refresh: refreshCampaign } = useFetch<{ campaign: Campaign }>(() => `/api/pt/campaigns/${props.campaignId}`, { key: `pt-campaign-${props.campaignId}` })
const campaign = computed(() => campaignData.value?.campaign ?? null)
const canWrite = computed(() => can('pt.site.write'))
const canTranslate = computed(() => can('pt.content.translate'))

type Part = 'color' | 'logo' | 'description' | 'image' | 'aboutText' | 'together'
type Card = 'site' | 'link' | 'about'
const CARDS: Card[] = ['site', 'link', 'about']
const CARD_PARTS: Record<Card, Part[]> = { site: ['color', 'logo'], link: ['description', 'image'], about: ['aboutText', 'together'] }
const cardOf = (part: Part): Card => CARDS.find(c => CARD_PARTS[c].includes(part))!
// `focus` opens that row (or its card in the wizard), e.g. from the publish checklist.
const focusPart = CARDS.flatMap(c => CARD_PARTS[c]).find(p => p === props.focus) ?? null
// Outside the wizard one row opens at a time; `done` marks the rows saved since.
const open = ref<Part | null>(props.guided ? null : focusPart)
const done = ref<Part[]>([])
// In the wizard one card is open, the others are chips.
const activeCard = ref<Card | null>(props.guided ? (focusPart ? cardOf(focusPart) : 'site') : null)
const doneCards = ref<Card[]>([])
const allDone = computed(() => CARDS.every(c => doneCards.value.includes(c)))
const rowOpen = (part: Part) => props.guided ? activeCard.value === cardOf(part) : open.value === part

const brand = ref<SiteBranding>({})
const description = ref<TranslatableText | null>(null)
// The cropped share image, with the source image and crop it was made from.
const share = ref<{ url?: string, sourceUrl?: string, crop?: ImageCrop }>({})
const shareImage = computed(() => share.value.url)
function resetBrand() {
  brand.value = { ...(site.value?.site.branding as SiteBranding | undefined) }
}
// The About page's texts, per language: the campaign's own section at the top
// (also the landing page's About section) and the text about praying together.
type Docs = Record<string, TiptapDoc | null>
const texts = ref<{ about: Docs, together: Docs }>({ about: {}, together: {} })
function resetCampaign() {
  const c = campaign.value
  const b = c?.branding
  description.value = c?.description ?? null
  share.value = { url: b?.share_image_url, sourceUrl: b?.share_image_source_url, crop: b?.share_image_crop }
  texts.value = {
    about: withTemplateText('about', (c?.landing?.about ?? {}) as Record<string, TiptapDoc>, c?.template_key ?? null),
    together: withTemplateText('together', (c?.landing?.together ?? {}) as Record<string, TiptapDoc>, c?.template_key ?? null)
  }
}
// Until the site writes its own text in its default language, each language
// without its own text starts from the template's standard text.
function withTemplateText(kind: 'about' | 'together', own: Record<string, TiptapDoc>, templateKey: string | null) {
  const s = site.value?.site
  const out: Docs = { ...own }
  if (!s || (own[s.default_language] && !isEmptyDoc(own[s.default_language]))) return out
  for (const l of s.languages) {
    const standard = templateDoc(kind, templateKey, l)
    if (standard && (!out[l] || isEmptyDoc(out[l]!))) out[l] = standard
  }
  return out
}
watch(site, (s) => {
  if (s) resetBrand()
}, { immediate: true })
watch([campaign, () => !!site.value], resetCampaign, { immediate: true })

const brandColor = computed({
  get: () => brand.value.color ?? DEFAULT_BRAND_COLOR,
  // The default color is not stored, so choosing it clears the override.
  set: (v: string) => { brand.value = { ...brand.value, color: v.toLowerCase() === DEFAULT_BRAND_COLOR ? undefined : v } }
})

// A chosen image opens in the cropper; the logo and share image are the cropped files.
const picker = ref<'logo' | 'image' | null>(null)
const cropping = ref<{ use: 'logo' | 'share', src: string, crop: ImageCrop | null, assetId?: string } | null>(null)
const cropOpen = computed({
  get: () => !!cropping.value,
  set: (v: boolean) => { if (!v) cropping.value = null }
})
function picked(a: { url: string, asset: { id: string | null } }) {
  cropping.value = { use: picker.value === 'logo' ? 'logo' : 'share', src: a.url, crop: null, assetId: a.asset.id ?? undefined }
  picker.value = null
}
function recrop(use: 'logo' | 'share') {
  const src = use === 'logo' ? brand.value.logo_source_url ?? brand.value.logo_url : share.value.sourceUrl ?? share.value.url
  if (src) cropping.value = { use, src, crop: (use === 'logo' ? brand.value.logo_crop : share.value.crop) ?? null }
}
function cropped(r: { url: string, sourceUrl: string, crop: ImageCrop }) {
  if (cropping.value?.use === 'logo') {
    brand.value = { ...brand.value, logo_url: r.url, logo_source_url: r.sourceUrl, logo_crop: r.crop, ...(cropping.value.assetId ? { logo_asset_id: cropping.value.assetId } : {}) }
  } else {
    share.value = { url: r.url, sourceUrl: r.sourceUrl, crop: r.crop }
  }
}

const defaultLanguage = computed(() => site.value?.site.default_language ?? 'en')
const descriptionText = computed(() => textIn(description.value, defaultLanguage.value, defaultLanguage.value))
const heroUrl = computed(() => campaign.value?.branding?.image_url)
// Links show the share image, or the hero image when there is none.
const linkImage = computed(() => shareImage.value ?? heroUrl.value)
const pageUrl = computed(() => site.value && campaign.value ? campaignUrl(site.value.url, campaign.value, site.value.currentCampaign?.id) : '')
const linkHost = computed(() => pageUrl.value ? new URL(pageUrl.value).host : '')
const dir = computed(() => meta.value?.languages.find(l => l.code === defaultLanguage.value)?.dir ?? 'ltr')
const segment = computed(() => campaign.value ? campaignSegment(campaign.value, site.value?.currentCampaign?.id) : null)
const draft = computed(() => ({ landing: { ...campaign.value?.landing, about: texts.value.about, together: texts.value.together }, description: description.value, branding: campaign.value?.branding ?? {}, brand: brand.value, strings: {} }))
const preview = ref<'site' | 'link' | 'about'>('site')
watch(open, (p) => {
  if (p) preview.value = p === 'description' || p === 'image' ? 'link' : p === 'aboutText' || p === 'together' ? 'about' : 'site'
}, { immediate: true })
watch(activeCard, (c) => {
  if (c) preview.value = c
}, { immediate: true })
const showsLink = computed(() => preview.value === 'link')

// The About text is written in the languages the site's interface is translated into.
const textLanguages = computed(() => (site.value?.site.languages ?? []).filter(l => l === defaultLanguage.value || !!meta.value?.uiLanguages.includes(l)))
const aboutLang = ref('en')
watch([site, textLanguages], ([s, langs]) => {
  if (s && !langs.includes(aboutLang.value)) aboutLang.value = s.site.default_language
}, { immediate: true })
const aboutIsSource = computed(() => aboutLang.value === defaultLanguage.value)
const canEditAbout = computed(() => aboutIsSource.value ? canWrite.value : canTranslate.value)
const aboutDir = computed(() => meta.value?.languages.find(l => l.code === aboutLang.value)?.dir ?? 'ltr')
function docModel(kind: 'about' | 'together') {
  return computed({
    get: () => texts.value[kind][aboutLang.value] ?? null,
    set: (v: Record<string, unknown> | null) => { texts.value = { ...texts.value, [kind]: { ...texts.value[kind], [aboutLang.value]: v as TiptapDoc | null } } }
  })
}
const aboutDoc = docModel('about')
const togetherDoc = docModel('together')
// What a text is in the shown language: the template's standard text, the site's own, or nothing yet.
function textState(kind: 'about' | 'together'): 'standard' | 'own' | 'empty' {
  const doc = texts.value[kind][aboutLang.value]
  if (!doc || isEmptyDoc(doc)) return 'empty'
  return isTemplateDoc(kind, doc, campaign.value?.template_key, aboutLang.value) ? 'standard' : 'own'
}
const TEXT_STATE = { standard: 'The standard text', own: 'Your own words', empty: 'Not written yet' }
// The About page's rows, top to bottom as the page shows them.
const ABOUT_ROWS = [
  { part: 'aboutText', kind: 'about', label: 'About this campaign', placeholder: 'Tell visitors about the people, place or event you pray for.', help: 'Your own section at the top of the About page, above Why we pray together. It is also the About section on your landing page.' },
  { part: 'together', kind: 'together', label: 'Why we pray together', placeholder: 'Why does praying together matter for this campaign?', help: 'The About page is a page of its own, linked from the top of the landing page. It shows your section, this text about praying together, and a short note about Prayer.Tools.' }
] as const
const previewKey = usePtPreviewKey()
const aboutPageUrl = computed(() => pageUrl.value ? ptPreviewUrl(`${pageUrl.value.replace(/\/$/, '')}/about`, previewKey.value) : null)
const aiTranslate = usePtAiTranslate()
const translating = ref(false)
async function translateText(kind: 'about' | 'together') {
  const src = texts.value[kind][defaultLanguage.value]
  if (!src) return
  translating.value = true
  try {
    const res = await $fetch<{ doc: TiptapDoc }>('/api/pt/translate', { method: 'POST', body: { doc: src, from: defaultLanguage.value, to: aboutLang.value } })
    texts.value = { ...texts.value, [kind]: { ...texts.value[kind], [aboutLang.value]: res.doc } }
  } catch (err) {
    toast.fail(err, 'Translation failed')
  } finally {
    translating.value = false
  }
}

const saving = ref(false)
async function save(part: Part): Promise<boolean> {
  saving.value = true
  try {
    if (part === 'color' || part === 'logo') {
      if (canWrite.value) await $fetch('/api/pt/site', { method: 'PATCH', body: { branding: brand.value } })
      await refreshSite()
    } else if (part === 'aboutText' || part === 'together') {
      // The rest of the landing page is saved as it is; translators save each translation on its own.
      const kind = part === 'aboutText' ? 'about' : 'together'
      if (canWrite.value) {
        await $fetch(`/api/pt/campaigns/${props.campaignId}`, { method: 'PATCH', body: { landing: { ...campaign.value?.landing, about: texts.value.about, together: texts.value.together } } })
      } else if (canTranslate.value) {
        for (const [lang, value] of Object.entries(texts.value[kind])) {
          if (lang !== defaultLanguage.value && value) await $fetch('/api/pt/site/translation', { method: 'PUT', body: { lang, campaignId: props.campaignId, field: kind, value } })
        }
      }
      await refreshCampaign()
    } else if (canWrite.value) {
      await $fetch(`/api/pt/campaigns/${props.campaignId}`, { method: 'PATCH', body: part === 'description' ? { description: description.value } : { share_image_url: share.value.url ?? null, share_image_source_url: share.value.sourceUrl ?? null, share_image_crop: share.value.crop ?? null } })
      await refreshCampaign()
    } else if (part === 'description' && canTranslate.value) {
      // Translators save each translation of the description on its own.
      for (const [lang, value] of Object.entries(description.value?.values ?? {})) {
        if (lang !== defaultLanguage.value) await $fetch('/api/pt/site/translation', { method: 'PUT', body: { lang, campaignId: props.campaignId, field: 'description', value } })
      }
      await refreshCampaign()
    }
    return true
  } catch (err) {
    toast.fail(err)
    return false
  } finally {
    saving.value = false
  }
}

async function next(part: Part) {
  if (!await save(part)) return
  if (!done.value.includes(part)) done.value = [...done.value, part]
  open.value = null
  toast.ok('Saved')
}
// Saving the color saves the whole site look, logo included; an editor's About save keeps both texts.
async function saveCard(card: Card): Promise<boolean> {
  const parts: Part[] = card === 'site' ? ['color'] : card === 'about' && canWrite.value ? ['aboutText'] : CARD_PARTS[card]
  for (const part of parts) {
    if (!await save(part)) return false
  }
  return true
}
async function finishCard(card: Card) {
  if (!await saveCard(card)) return
  if (!doneCards.value.includes(card)) doneCards.value = [...doneCards.value, card]
  activeCard.value = CARDS.slice(CARDS.indexOf(card) + 1).find(c => !doneCards.value.includes(c)) ?? CARDS.find(c => !doneCards.value.includes(c)) ?? null
}
async function openCard(card: Card) {
  if (activeCard.value && !await saveCard(activeCard.value)) return
  activeCard.value = card
}
function cancel(part: Part) {
  if (part === 'color' || part === 'logo') resetBrand()
  else resetCampaign()
  open.value = null
}
async function flush(): Promise<boolean> {
  if (props.guided) return activeCard.value ? await saveCard(activeCard.value) : true
  return open.value ? await save(open.value) : true
}
defineExpose({ flush })
onBeforeRouteLeave(flush)
watch(() => !!site.value && !!campaign.value, async (ready) => {
  if (!ready || !focusPart) return
  await nextTick()
  document.getElementById(`pt-look-${focusPart}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}, { immediate: true })
</script>

<template>
  <div
    v-if="site && campaign"
    class="space-y-6"
  >
    <slot name="heading" />
    <div class="grid gap-6 lg:grid-cols-[minmax(0,32rem)_minmax(0,1fr)] lg:items-start">
      <div class="min-w-0 space-y-6">
        <PtLookChip
          title="Site look"
          :collapsed="guided && activeCard !== 'site'"
          :done="doneCards.includes('site')"
          @expand="openCard('site')"
        >
          <template #summary>
            <span
              class="size-4 shrink-0 rounded-full ring-1 ring-(--ui-border)"
              :style="{ background: brandColor }"
            />
            <span class="shrink-0">{{ brandColor.toUpperCase() }}</span>
            <img
              v-if="brand.logo_url"
              :src="brand.logo_url"
              alt=""
              class="h-5 max-w-16 object-contain"
            >
            <span
              v-else
              class="truncate"
            >No logo</span>
          </template>
          <UCard>
            <template #header>
              <h2
                v-if="guided"
                class="text-xl font-semibold"
              >
                Site look
              </h2>
              <PtLookCardHeader
                v-else
                title="Site look"
                :previewed="preview === 'site'"
                @select="preview = 'site'"
              />
            </template>
            <div class="divide-y divide-(--ui-border)">
              <SettingsRow
                label="Color"
                :value="brandColor.toUpperCase()"
                :open="rowOpen('color')"
              >
                <template #leading>
                  <span
                    class="size-8 rounded-full ring-1 ring-(--ui-border) shrink-0"
                    :style="{ background: brandColor }"
                  />
                </template>
                <template #actions>
                  <UIcon
                    v-if="done.includes('color') && !rowOpen('color')"
                    name="i-lucide-circle-check"
                    class="size-5 text-(--ui-success)"
                  />
                  <UButton
                    v-if="!rowOpen('color')"
                    label="Change"
                    size="sm"
                    variant="outline"
                    color="neutral"
                    @click="open = 'color'"
                  />
                </template>
                <template #panel>
                  <fieldset
                    :disabled="!canWrite"
                    class="space-y-4"
                  >
                    <PtColorField v-model="brandColor" />
                    <PtLookButtons
                      v-if="!guided"
                      label="Save"
                      :loading="saving"
                      @primary="next('color')"
                      @cancel="cancel('color')"
                    />
                  </fieldset>
                </template>
              </SettingsRow>
              <SettingsRow
                label="Logo"
                :value="brand.logo_url ? 'Shown at the top of the site and emails' : 'None: the site name is shown'"
                :open="rowOpen('logo')"
              >
                <template #leading>
                  <span class="size-8 rounded-md ring-1 ring-(--ui-border) bg-(--ui-bg-elevated) shrink-0 flex items-center justify-center overflow-hidden">
                    <img
                      v-if="brand.logo_url"
                      :src="brand.logo_url"
                      alt=""
                      class="size-full object-contain"
                    >
                    <UIcon
                      v-else
                      name="i-lucide-image"
                      class="size-4 text-(--ui-text-dimmed)"
                    />
                  </span>
                </template>
                <template #actions>
                  <UIcon
                    v-if="done.includes('logo') && !rowOpen('logo')"
                    name="i-lucide-circle-check"
                    class="size-5 text-(--ui-success)"
                  />
                  <UButton
                    v-if="!rowOpen('logo')"
                    label="Change"
                    size="sm"
                    variant="outline"
                    color="neutral"
                    @click="open = 'logo'"
                  />
                </template>
                <template #panel>
                  <fieldset
                    :disabled="!canWrite"
                    class="space-y-4"
                  >
                    <UFormField>
                      <template #label>
                        Logo <InfoTip text="Shown at the top of your site and in emails. Without one, the site name is shown." />
                      </template>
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
                        <UButton
                          size="sm"
                          variant="soft"
                          icon="i-lucide-image"
                          :label="brand.logo_url ? 'Change logo' : 'Choose a logo'"
                          @click="picker = 'logo'"
                        />
                        <UButton
                          v-if="brand.logo_url"
                          size="sm"
                          variant="soft"
                          icon="i-lucide-crop"
                          label="Crop"
                          @click="recrop('logo')"
                        />
                        <UButton
                          v-if="brand.logo_url"
                          size="sm"
                          variant="ghost"
                          color="neutral"
                          icon="i-lucide-x"
                          label="Remove"
                          @click="brand = { ...brand, logo_url: undefined, logo_asset_id: undefined, logo_source_url: undefined, logo_crop: undefined }"
                        />
                      </div>
                    </UFormField>
                    <PtLookButtons
                      v-if="!guided"
                      label="Save"
                      :loading="saving"
                      @primary="next('logo')"
                      @cancel="cancel('logo')"
                    />
                  </fieldset>
                </template>
              </SettingsRow>
            </div>
            <template
              v-if="guided"
              #footer
            >
              <div class="flex justify-end">
                <UButton
                  label="Done"
                  :loading="saving"
                  @click="finishCard('site')"
                />
              </div>
            </template>
          </UCard>
        </PtLookChip>

        <PtLookChip
          title="Search and link preview"
          :collapsed="guided && activeCard !== 'link'"
          :done="doneCards.includes('link')"
          @expand="openCard('link')"
        >
          <template #summary>
            <img
              v-if="linkImage"
              :src="linkImage"
              alt=""
              class="h-5 aspect-[1200/630] shrink-0 rounded-sm object-cover"
            >
            <span class="truncate">{{ descriptionText || 'No description' }}</span>
          </template>
          <UCard>
            <template #header>
              <h2
                v-if="guided"
                class="text-xl font-semibold"
              >
                Search and link preview
              </h2>
              <PtLookCardHeader
                v-else
                title="Search and link preview"
                :previewed="preview === 'link'"
                @select="preview = 'link'"
              />
            </template>
            <div class="divide-y divide-(--ui-border)">
              <SettingsRow
                id="pt-look-description"
                label="Description"
                :value="descriptionText || 'Not written'"
                :open="rowOpen('description')"
              >
                <template #actions>
                  <UIcon
                    v-if="done.includes('description') && !rowOpen('description')"
                    name="i-lucide-circle-check"
                    class="size-5 text-(--ui-success)"
                  />
                  <UButton
                    v-if="!rowOpen('description')"
                    label="Change"
                    size="sm"
                    variant="outline"
                    color="neutral"
                    @click="open = 'description'"
                  />
                </template>
                <template #panel>
                  <div class="space-y-4">
                    <PtTranslatableInput
                      v-model="description"
                      :languages="site.site.languages"
                      :default-language="site.site.default_language"
                      label="Description"
                      :help="campaign.kind === 'side' ? 'Not shown on the page. Search engines and shared links show it for this campaign\'s page.' : 'Not shown on the page. Search engines, shared links and the Prayer.Tools directory show it while this campaign is on the site\'s address.'"
                      multiline
                      :source-locked="!canWrite"
                    />
                    <PtLinkPreview
                      class="lg:hidden"
                      :title="site.org.name"
                      :description="descriptionText"
                      :image="linkImage"
                      :host="linkHost"
                      :url="pageUrl"
                      :dir="dir"
                    />
                    <PtLookButtons
                      v-if="!guided"
                      label="Save"
                      :loading="saving"
                      @primary="next('description')"
                      @cancel="cancel('description')"
                    />
                  </div>
                </template>
              </SettingsRow>
              <SettingsRow
                label="Share image"
                :value="shareImage ? 'Shown when the link is shared' : heroUrl ? 'None: the hero image is used' : 'None'"
                :open="rowOpen('image')"
              >
                <template #leading>
                  <span class="h-8 aspect-[1200/630] rounded-md ring-1 ring-(--ui-border) bg-(--ui-bg-elevated) shrink-0 flex items-center justify-center overflow-hidden">
                    <img
                      v-if="linkImage"
                      :src="linkImage"
                      alt=""
                      class="size-full object-cover"
                    >
                    <UIcon
                      v-else
                      name="i-lucide-image"
                      class="size-4 text-(--ui-text-dimmed)"
                    />
                  </span>
                </template>
                <template #actions>
                  <UIcon
                    v-if="done.includes('image') && !rowOpen('image')"
                    name="i-lucide-circle-check"
                    class="size-5 text-(--ui-success)"
                  />
                  <UButton
                    v-if="!rowOpen('image')"
                    label="Change"
                    size="sm"
                    variant="outline"
                    color="neutral"
                    @click="open = 'image'"
                  />
                </template>
                <template #panel>
                  <fieldset
                    :disabled="!canWrite"
                    class="space-y-4"
                  >
                    <UFormField>
                      <template #label>
                        Share image <InfoTip text="Shown in link previews on WhatsApp, Facebook and elsewhere. A wide image (1200 × 630) works best. Without one, the hero image is used." />
                      </template>
                      <div class="flex flex-wrap items-end gap-3">
                        <div
                          v-if="shareImage"
                          class="w-48 aspect-[1200/630] rounded-md overflow-hidden border border-(--ui-border)"
                        >
                          <img
                            :src="shareImage"
                            alt=""
                            class="size-full object-cover"
                          >
                        </div>
                        <UButton
                          size="sm"
                          variant="soft"
                          icon="i-lucide-image"
                          :label="shareImage ? 'Change' : 'Choose an image'"
                          @click="picker = 'image'"
                        />
                        <UButton
                          v-if="shareImage"
                          size="sm"
                          variant="soft"
                          icon="i-lucide-crop"
                          label="Crop"
                          @click="recrop('share')"
                        />
                        <UButton
                          v-if="shareImage"
                          size="sm"
                          variant="ghost"
                          color="neutral"
                          icon="i-lucide-x"
                          label="Remove"
                          @click="share = {}"
                        />
                      </div>
                    </UFormField>
                    <PtLinkPreview
                      class="lg:hidden"
                      :title="site.org.name"
                      :description="descriptionText"
                      :image="linkImage"
                      :host="linkHost"
                      :url="pageUrl"
                      :dir="dir"
                    />
                    <PtLookButtons
                      v-if="!guided"
                      label="Save"
                      :loading="saving"
                      @primary="next('image')"
                      @cancel="cancel('image')"
                    />
                  </fieldset>
                </template>
              </SettingsRow>
            </div>
            <template
              v-if="guided"
              #footer
            >
              <div class="flex justify-end">
                <UButton
                  label="Done"
                  :loading="saving"
                  @click="finishCard('link')"
                />
              </div>
            </template>
          </UCard>
        </PtLookChip>

        <PtLookChip
          title="About page"
          :collapsed="guided && activeCard !== 'about'"
          :done="doneCards.includes('about')"
          @expand="openCard('about')"
        >
          <template #summary>
            <span class="truncate">{{ TEXT_STATE[textState('about')] }}</span>
          </template>
          <UCard>
            <template #header>
              <h2
                v-if="guided"
                class="text-xl font-semibold"
              >
                About page
              </h2>
              <PtLookCardHeader
                v-else
                title="About page"
                :previewed="preview === 'about'"
                @select="preview = 'about'"
              />
            </template>
            <div class="divide-y divide-(--ui-border)">
              <SettingsRow
                v-for="r in ABOUT_ROWS"
                :key="r.part"
                :label="r.label"
                :value="r.part === 'aboutText' && textState(r.kind) === 'empty' ? 'Not written yet: add your own section above Why we pray together' : TEXT_STATE[textState(r.kind)]"
                :open="rowOpen(r.part)"
              >
                <template #actions>
                  <UIcon
                    v-if="done.includes(r.part) && !rowOpen(r.part)"
                    name="i-lucide-circle-check"
                    class="size-5 text-(--ui-success)"
                  />
                  <UButton
                    v-if="!rowOpen(r.part) && r.part === 'aboutText' && textState(r.kind) === 'empty'"
                    label="Add a section"
                    icon="i-lucide-plus"
                    size="sm"
                    @click="open = r.part"
                  />
                  <UButton
                    v-else-if="!rowOpen(r.part)"
                    label="Change"
                    size="sm"
                    variant="outline"
                    color="neutral"
                    @click="open = r.part"
                  />
                </template>
                <template #panel>
                  <div class="space-y-3">
                    <div
                      v-if="textLanguages.length > 1 || (!aboutIsSource && canEditAbout && aiTranslate)"
                      class="flex flex-wrap items-center justify-between gap-2"
                    >
                      <USelect
                        v-if="textLanguages.length > 1"
                        v-model="aboutLang"
                        :items="textLanguages.map(l => ({ label: languageName(meta, l), value: l, icon: languageFlag(l) }))"
                        :icon="languageFlag(aboutLang)"
                        size="sm"
                        class="w-44"
                      />
                      <UButton
                        v-if="!aboutIsSource && canEditAbout && aiTranslate"
                        size="sm"
                        variant="soft"
                        icon="i-lucide-languages"
                        label="AI translate"
                        :loading="translating"
                        @click="translateText(r.kind)"
                      />
                    </div>
                    <UFormField>
                      <template #label>
                        {{ r.label }} <InfoTip :text="r.help" />
                      </template>
                      <PtRichEditor
                        v-if="r.kind === 'about'"
                        v-model="aboutDoc"
                        :dir="aboutDir"
                        :disabled="!canEditAbout"
                        :placeholder="r.placeholder"
                      />
                      <PtRichEditor
                        v-else
                        v-model="togetherDoc"
                        :dir="aboutDir"
                        :disabled="!canEditAbout"
                        :placeholder="r.placeholder"
                      />
                    </UFormField>
                    <p
                      v-if="textState(r.kind) === 'standard'"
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
                    <PtLookButtons
                      v-if="!guided"
                      label="Save"
                      :loading="saving"
                      @primary="next(r.part)"
                      @cancel="cancel(r.part)"
                    />
                  </div>
                </template>
              </SettingsRow>
            </div>
            <template
              v-if="guided"
              #footer
            >
              <div class="flex justify-end">
                <UButton
                  label="Done"
                  :loading="saving"
                  @click="finishCard('about')"
                />
              </div>
            </template>
          </UCard>
        </PtLookChip>
        <Transition
          enter-active-class="transition-opacity duration-300"
          enter-from-class="opacity-0"
        >
          <div
            v-if="guided && allDone"
            class="flex justify-end"
          >
            <UButton
              size="lg"
              trailing-icon="i-lucide-arrow-right"
              :label="saveLabel"
              @click="emit('saved')"
            />
          </div>
        </Transition>
      </div>

      <div class="hidden lg:block sticky top-20">
        <Transition
          mode="out-in"
          enter-active-class="transition duration-300 ease-out"
          enter-from-class="opacity-0 translate-y-3 scale-[0.98]"
          leave-active-class="transition duration-200 ease-in"
          leave-to-class="opacity-0 -translate-y-3 scale-[0.98]"
        >
          <PtLinkPreview
            v-if="showsLink"
            key="link"
            :title="site.org.name"
            :description="descriptionText"
            :image="linkImage"
            :host="linkHost"
            :url="pageUrl"
            :dir="dir"
          />
          <PtLandingPreview
            v-else
            :key="preview"
            :site-url="site.url"
            :campaign-slug="segment ?? undefined"
            :page="preview === 'about' ? 'about' : undefined"
            :lang="preview === 'about' ? aboutLang : site.site.default_language"
            :default-language="site.site.default_language"
            :draft="draft"
            class="flex h-[calc(100dvh-6rem)]"
          />
        </Transition>
      </div>
    </div>

    <PtImagePicker
      :open="!!picker"
      :language="site.site.default_language"
      crop-next
      alt-optional
      @update:open="(v) => { if (!v) picker = null }"
      @select="picked"
    />

    <PtCropModal
      v-model:open="cropOpen"
      :src="cropping?.src ?? null"
      :use="cropping?.use ?? 'logo'"
      :crop="cropping?.crop"
      @done="cropped"
    />
  </div>
</template>
