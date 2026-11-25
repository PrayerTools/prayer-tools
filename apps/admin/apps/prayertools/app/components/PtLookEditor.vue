<script setup lang="ts">
// The site's look and how one campaign's links show when shared: the color and
// logo (shared by all campaigns), and the campaign's search and link-preview
// description and share image. Each is a row that opens on its own. Beside
// them, the live site shows the color and logo, or a search result and a shared
// link show the description and image: whichever card was last clicked or has
// the open row. `guided` (the setup wizard)
// opens the rows one after another: Next saves the open row, folds it into its
// value and opens the following one.
import type { CampaignBranding, CampaignLanding, ImageCrop, SiteBranding, TranslatableText } from '@prayertools/shared/db/schema'
import { DEFAULT_BRAND_COLOR } from '@prayertools/shared/colors'
import { campaignSegment, campaignUrl } from '@prayertools/shared/campaigns'
import { textIn } from '@prayertools/shared/translatable'

const props = withDefaults(defineProps<{ campaignId: string, guided?: boolean, saveLabel?: string }>(), { guided: false, saveLabel: 'Save and continue' })
const emit = defineEmits<{ saved: [] }>()

const { data: site, refresh: refreshSite, can } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()

interface Campaign { id: string, slug: string, kind: 'side' | null, landing: CampaignLanding | null, branding: CampaignBranding | null, description: TranslatableText | null }
const { data: campaignData, refresh: refreshCampaign } = useFetch<{ campaign: Campaign }>(() => `/api/pt/campaigns/${props.campaignId}`, { key: `pt-campaign-${props.campaignId}` })
const campaign = computed(() => campaignData.value?.campaign ?? null)
const canWrite = computed(() => can('pt.site.write'))
const canTranslate = computed(() => can('pt.content.translate'))

type Part = 'color' | 'logo' | 'description' | 'image'
const ORDER: Part[] = ['color', 'logo', 'description', 'image']
const open = ref<Part | null>(props.guided ? 'color' : null)
const done = ref<Part[]>([])

const brand = ref<SiteBranding>({})
const description = ref<TranslatableText | null>(null)
// The cropped share image, with the source image and crop it was made from.
const share = ref<{ url?: string, sourceUrl?: string, crop?: ImageCrop }>({})
const shareImage = computed(() => share.value.url)
function resetBrand() {
  brand.value = { ...(site.value?.site.branding as SiteBranding | undefined) }
}
function resetCampaign() {
  const b = campaign.value?.branding
  description.value = campaign.value?.description ?? null
  share.value = { url: b?.share_image_url, sourceUrl: b?.share_image_source_url, crop: b?.share_image_crop }
}
watch(site, (s) => {
  if (s) resetBrand()
}, { immediate: true })
watch(campaign, resetCampaign, { immediate: true })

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
function picked(a: { url: string, asset: { id: string } }) {
  cropping.value = { use: picker.value === 'logo' ? 'logo' : 'share', src: a.url, crop: null, assetId: a.asset.id }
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
const draft = computed(() => ({ landing: campaign.value?.landing ?? {}, description: description.value, branding: campaign.value?.branding ?? {}, brand: brand.value, strings: {} }))
const preview = ref<'site' | 'link'>('site')
watch(open, (p) => {
  if (p) preview.value = p === 'description' || p === 'image' ? 'link' : 'site'
})
const showsLink = computed(() => preview.value === 'link')

const saving = ref(false)
async function save(part: Part): Promise<boolean> {
  saving.value = true
  try {
    if (part === 'color' || part === 'logo') {
      if (canWrite.value) await $fetch('/api/pt/site', { method: 'PATCH', body: { branding: brand.value } })
      await refreshSite()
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
  if (!props.guided) {
    open.value = null
    toast.ok('Saved')
    return
  }
  const following = ORDER.slice(ORDER.indexOf(part) + 1).find(p => !done.value.includes(p))
  open.value = following ?? null
  if (!following) emit('saved')
}
function cancel(part: Part) {
  if (part === 'color' || part === 'logo') resetBrand()
  else resetCampaign()
  open.value = null
}
function primaryLabel(part: Part) {
  if (!props.guided) return 'Save'
  return ORDER.slice(ORDER.indexOf(part) + 1).some(p => !done.value.includes(p)) ? 'Next' : props.saveLabel
}
</script>

<template>
  <div
    v-if="site && campaign"
    class="space-y-6"
  >
    <slot name="heading" />
    <div class="grid gap-6 lg:grid-cols-[minmax(0,32rem)_minmax(0,1fr)] lg:items-start">
      <div class="min-w-0 space-y-6">
        <UCard>
          <template #header>
            <PtLookCardHeader
              title="Site look"
              :previewed="preview === 'site'"
              @select="preview = 'site'"
            />
          </template>
          <div class="divide-y divide-(--ui-border)">
            <SettingsRow
              label="Color"
              :value="brandColor.toUpperCase()"
              :open="open === 'color'"
            >
              <template #leading>
                <span
                  class="size-8 rounded-full ring-1 ring-(--ui-border) shrink-0"
                  :style="{ background: brandColor }"
                />
              </template>
              <template #actions>
                <UIcon
                  v-if="done.includes('color') && open !== 'color'"
                  name="i-lucide-circle-check"
                  class="size-5 text-(--ui-success)"
                />
                <UButton
                  v-if="open !== 'color'"
                  label="Change"
                  variant="link"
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
                    :label="primaryLabel('color')"
                    :loading="saving"
                    :guided="guided"
                    @primary="next('color')"
                    @cancel="cancel('color')"
                  />
                </fieldset>
              </template>
            </SettingsRow>
            <SettingsRow
              label="Logo"
              :value="brand.logo_url ? 'Shown at the top of the site and emails' : 'None: the site name is shown'"
              :open="open === 'logo'"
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
                  v-if="done.includes('logo') && open !== 'logo'"
                  name="i-lucide-circle-check"
                  class="size-5 text-(--ui-success)"
                />
                <UButton
                  v-if="open !== 'logo'"
                  label="Change"
                  variant="link"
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
                    :label="primaryLabel('logo')"
                    :loading="saving"
                    :guided="guided"
                    @primary="next('logo')"
                    @cancel="cancel('logo')"
                  />
                </fieldset>
              </template>
            </SettingsRow>
          </div>
        </UCard>

        <UCard>
          <template #header>
            <PtLookCardHeader
              title="Search and link preview"
              :previewed="preview === 'link'"
              @select="preview = 'link'"
            />
          </template>
          <div class="divide-y divide-(--ui-border)">
            <SettingsRow
              label="Description"
              :value="descriptionText || 'Not written'"
              :open="open === 'description'"
            >
              <template #actions>
                <UIcon
                  v-if="done.includes('description') && open !== 'description'"
                  name="i-lucide-circle-check"
                  class="size-5 text-(--ui-success)"
                />
                <UButton
                  v-if="open !== 'description'"
                  label="Change"
                  variant="link"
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
                    :label="primaryLabel('description')"
                    :loading="saving"
                    :guided="guided"
                    @primary="next('description')"
                    @cancel="cancel('description')"
                  />
                </div>
              </template>
            </SettingsRow>
            <SettingsRow
              label="Share image"
              :value="shareImage ? 'Shown when the link is shared' : heroUrl ? 'None: the hero image is used' : 'None'"
              :open="open === 'image'"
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
                  v-if="done.includes('image') && open !== 'image'"
                  name="i-lucide-circle-check"
                  class="size-5 text-(--ui-success)"
                />
                <UButton
                  v-if="open !== 'image'"
                  label="Change"
                  variant="link"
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
                    :label="primaryLabel('image')"
                    :loading="saving"
                    :guided="guided"
                    @primary="next('image')"
                    @cancel="cancel('image')"
                  />
                </fieldset>
              </template>
            </SettingsRow>
          </div>
        </UCard>
      </div>

      <div class="hidden lg:block sticky top-20">
        <PtLinkPreview
          v-if="showsLink"
          :title="site.org.name"
          :description="descriptionText"
          :image="linkImage"
          :host="linkHost"
          :url="pageUrl"
          :dir="dir"
        />
        <PtLandingPreview
          v-else
          :site-url="site.url"
          :campaign-slug="segment ?? undefined"
          :lang="site.site.default_language"
          :default-language="site.site.default_language"
          :draft="draft"
          class="flex h-[calc(100dvh-6rem)]"
        />
      </div>
    </div>

    <PtImagePicker
      :open="!!picker"
      :language="site.site.default_language"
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
