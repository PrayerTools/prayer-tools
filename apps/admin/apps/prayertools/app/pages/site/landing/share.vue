<script setup lang="ts">
// Share, for the campaign chosen in the switcher: its live link, QR code (PNG
// and SVG), share messages per language with a WhatsApp preview, the
// description and share image for link previews, and the Give line. The Embed
// tab gives the code for the signup widget on other websites.
import { languageFlag } from '@prayertools/shared/languages'
import type { ImageCrop, TranslatableText } from '@prayertools/shared/db/schema'
import { textIn } from '@prayertools/shared/translatable'

definePageMeta({ middleware: 'auth' })

const { data: site, can } = usePtSite()
const canEditMessages = computed(() => can('pt.messages.write') || can('pt.campaigns.write'))
const canEditDescription = computed(() => can('pt.campaigns.write') && can('pt.site.write'))
const { data: meta } = usePtMeta()
const toast = usePtToast()
const { id: campaignId, campaign } = usePtCampaign()
const route = useRoute()
const router = useRouter()
const tabs = [
  { label: 'Link and message', value: 'link', icon: 'i-lucide-link' },
  { label: 'Embed', value: 'embed', icon: 'i-lucide-code' }
]
const tab = computed({
  get: () => route.query.tab === 'embed' ? 'embed' : 'link',
  set: v => router.replace({ query: { ...route.query, tab: v } })
})
const { data, refresh } = useFetch<{ url: string, siteUrl: string, campaignSegment: string | null, qrPng: string, qrSvg: string, share: { messages?: TranslatableText }, shareImageUrl: string | null, shareImageSourceUrl: string | null, shareImageCrop: ImageCrop | null, heroImageUrl: string | null, description: TranslatableText | null, languages: string[], defaultLanguage: string, donateUrl: string }>('/api/pt/share', {
  query: computed(() => ({ campaign: campaignId.value })),
  key: computed(() => `pt-share-${campaignId.value}`),
  immediate: false,
  watch: [campaignId]
})
watch(campaignId, (id) => {
  if (id) refresh()
}, { immediate: true })

const messages = ref<TranslatableText | null>(null)
const description = ref<TranslatableText | null>(null)
watch(data, (d) => {
  messages.value = d?.share.messages ?? null
  description.value = d?.description ?? null
}, { immediate: true })
const lang = ref('en')
watch(data, (d) => {
  if (d) lang.value = d.defaultLanguage
}, { immediate: true })

const activeDomain = computed(() => site.value?.domains.some(d => d.status === 'active') ?? false)
const message = computed(() => messages.value?.values[lang.value] || `Pray with us: ${site.value?.org.name}`)
const shareText = computed(() => [message.value.trim(), data.value?.url ?? ''].filter(Boolean).join('\n'))
const whatsapp = computed(() => `https://wa.me/?text=${encodeURIComponent(shareText.value)}`)
// The link card WhatsApp builds from the page's title, description and image.
const linkDescription = computed(() => textIn(description.value, lang.value, data.value?.defaultLanguage))
const linkHost = computed(() => data.value ? new URL(data.value.url).host : '')
// The public site uses the hero image when the campaign has no share image.
const linkImage = computed(() => data.value?.shareImageUrl ?? data.value?.heroImageUrl ?? null)
// Apps show the link image wide above the text, or as a small square cut from its middle.
const previewLayouts = [{ value: 'large', label: 'Large image' }, { value: 'small', label: 'Small image' }] as const
const langItems = computed(() => (site.value?.site.languages ?? []).map(l => ({ label: languageName(meta.value, l), value: l, icon: languageFlag(l) })))
const langDir = computed(() => meta.value?.languages.find(l => l.code === lang.value)?.dir ?? 'ltr')

async function copy(text: string, what = 'Link') {
  await navigator.clipboard.writeText(text)
  toast.ok(`${what} copied`)
}
function download(href: string, filename: string) {
  const a = document.createElement('a')
  a.href = href
  a.download = filename
  document.body.appendChild(a)
  a.click()
  a.remove()
}
function downloadPng() {
  if (data.value) download(data.value.qrPng, `${site.value?.org.slug}-qr.png`)
}
function downloadSvg() {
  const href = URL.createObjectURL(new Blob([data.value?.qrSvg ?? ''], { type: 'image/svg+xml' }))
  download(href, `${site.value?.org.slug}-qr.svg`)
  setTimeout(() => URL.revokeObjectURL(href), 1000)
}

const saving = ref(false)
async function save() {
  saving.value = true
  try {
    await $fetch(`/api/pt/campaigns/${campaignId.value}`, { method: 'PATCH', body: { share: { ...(data.value?.share ?? {}), messages: messages.value } } })
    await refresh()
    toast.ok('Saved')
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}

const savingDescription = ref(false)
async function saveDescription() {
  savingDescription.value = true
  try {
    await $fetch(`/api/pt/campaigns/${campaignId.value}`, { method: 'PATCH', body: { description: description.value } })
    await refresh()
    toast.ok('Saved')
  } catch (err) {
    toast.fail(err)
  } finally {
    savingDescription.value = false
  }
}

// A chosen image opens in the cropper; the share image is the cropped 1200 × 630 file.
const pickingImage = ref(false)
const cropping = ref<{ src: string, crop: ImageCrop | null } | null>(null)
const cropOpen = computed({
  get: () => !!cropping.value,
  set: (v: boolean) => { if (!v) cropping.value = null }
})
function recrop() {
  const src = data.value?.shareImageSourceUrl ?? data.value?.shareImageUrl
  if (src) cropping.value = { src, crop: data.value?.shareImageCrop ?? null }
}
async function setShareImage(image: { url: string, sourceUrl: string, crop: ImageCrop } | undefined) {
  try {
    const body = image ? { share_image_url: image.url, share_image_source_url: image.sourceUrl, share_image_crop: image.crop } : { share_image_url: null }
    await $fetch(`/api/pt/campaigns/${campaignId.value}`, { method: 'PATCH', body })
    await refresh()
    toast.ok(image ? 'Share image saved' : 'Share image removed')
  } catch (err) {
    toast.fail(err)
  }
}
</script>

<template>
  <div
    v-if="data && site"
    class="max-w-[96rem] mx-auto space-y-6"
  >
    <PtLandingTabs />
    <div class="max-w-4xl space-y-6">
      <header class="theme-page-header rounded-lg flex flex-wrap items-center gap-3">
        <h1 class="text-2xl font-bold">
          Share
          <InfoTip :text="`Invite people to pray with ${site.org.name}. Each campaign has its own link, message and image.`" />
        </h1>
        <PtCampaignSwitcher />
      </header>
      <UTabs
        v-model="tab"
        :items="tabs"
        :content="false"
        class="w-full"
      />

      <UAlert
        v-if="site.site.status !== 'published'"
        color="warning"
        variant="subtle"
        icon="i-lucide-info"
        :title="site.site.status === 'draft' ? 'This site isn\'t published yet' : 'This site is archived'"
        :description="site.site.status === 'draft' ? 'The link works once you publish. You can prepare your share message and image now.' : 'The link shows a short “this campaign has ended” page.'"
      />

      <PtShareEmbed
        v-if="tab === 'embed'"
        :site-url="data.siteUrl"
        :campaign-segment="data.campaignSegment"
        :languages="data.languages"
        :default-language="data.defaultLanguage"
        :live="site.site.status === 'published' && !!campaign?.published_at"
      />

      <div
        v-if="tab === 'link'"
        class="grid gap-4 md:grid-cols-2"
      >
        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Link
            </h2>
          </template>
          <div class="space-y-3">
            <div class="flex items-center gap-2">
              <UInput
                :model-value="data.url"
                readonly
                class="flex-1 font-mono"
              />
              <UButton
                icon="i-lucide-copy"
                aria-label="Copy link"
                @click="copy(data.url)"
              />
            </div>
            <p class="text-xs text-muted">
              <template v-if="activeDomain">
                Your own domain is active, so this is the address to share. The prayer.tools address redirects to it.
              </template>
              <template v-else-if="can('pt.site.manage')">
                You can use your own domain instead on the
                <ULink
                  to="/site/settings/domains"
                  class="underline"
                >Domains</ULink> page. Once it's active it becomes the main address.
              </template>
              <template v-else>
                When your own domain is active, it becomes the main address and the prayer.tools address redirects to it.
              </template>
            </p>
          </div>
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              QR code
            </h2>
          </template>
          <div class="flex items-center gap-4">
            <img
              :src="data.qrPng"
              alt="QR code for the site link"
              class="size-32 rounded border border-default bg-white"
            >
            <div class="space-y-2">
              <p class="text-sm text-muted">
                For posters, slides and bulletins.
              </p>
              <div class="flex gap-2">
                <UButton
                  size="sm"
                  variant="outline"
                  icon="i-lucide-download"
                  label="PNG"
                  @click="downloadPng"
                />
                <UButton
                  size="sm"
                  variant="outline"
                  icon="i-lucide-download"
                  label="SVG"
                  @click="downloadSvg"
                />
              </div>
            </div>
          </div>
        </UCard>
      </div>

      <UCard v-if="tab === 'link' && canEditDescription">
        <template #header>
          <h2 class="font-semibold">
            Search and link preview
          </h2>
        </template>
        <div class="space-y-3">
          <PtTranslatableInput
            v-model="description"
            :languages="site.site.languages"
            :default-language="site.site.default_language"
            label="Search and link-preview description"
            :help="campaign?.kind === 'side' ? 'Not shown on the page. Search engines and shared links show it for this campaign\'s page.' : 'Not shown on the page. Search engines, shared links and the Prayer.Tools directory show it while this campaign is on the site\'s address.'"
            multiline
          />
          <div class="flex justify-end">
            <UButton
              label="Save"
              :loading="savingDescription"
              @click="saveDescription"
            />
          </div>
        </div>
      </UCard>

      <UCard v-if="tab === 'link'">
        <template #header>
          <h2 class="font-semibold">
            Share message
          </h2>
        </template>
        <div class="space-y-6">
          <div class="space-y-3">
            <PtTranslatableInput
              v-model="messages"
              :languages="site.site.languages"
              :default-language="site.site.default_language"
              label="Message"
              help="Pre-filled when people share your site from their phone, in their language. The link is added after it."
              multiline
              :source-locked="!canEditMessages"
            />
            <div
              v-if="canEditMessages"
              class="flex justify-end"
            >
              <UButton
                label="Save"
                :loading="saving"
                @click="save"
              />
            </div>
          </div>
          <div class="space-y-2">
            <div class="flex items-center justify-between gap-2 flex-wrap">
              <h3 class="text-sm font-medium">
                WhatsApp preview
                <InfoTip text="Apps show the link's image wide above the text, or as a small square cut from the middle of the image." />
              </h3>
              <USelect
                v-if="langItems.length > 1"
                v-model="lang"
                :items="langItems"
                :icon="languageFlag(lang)"
                size="sm"
                class="w-44"
              />
            </div>
            <div class="grid gap-3 md:grid-cols-2">
              <div
                v-for="layout in previewLayouts"
                :key="layout.value"
                class="space-y-1.5"
              >
                <p class="text-xs text-muted">
                  {{ layout.label }}
                </p>
                <div class="rounded-lg bg-[#e5ddd5] dark:bg-neutral-800 p-4">
                  <div
                    class="max-w-sm rounded-lg bg-[#dcf8c6] dark:bg-emerald-900 text-neutral-900 dark:text-neutral-100 px-3 py-2 shadow-sm text-sm break-words"
                    :dir="langDir"
                  >
                    <div
                      class="mb-2 overflow-hidden rounded bg-black/5 dark:bg-black/20"
                      :class="{ flex: layout.value === 'small' }"
                    >
                      <img
                        v-if="linkImage"
                        :src="linkImage"
                        alt=""
                        :class="layout.value === 'small' ? 'size-20 shrink-0 object-cover' : 'w-full aspect-[1200/630] object-cover'"
                      >
                      <div class="px-2 py-1.5 min-w-0">
                        <p class="font-semibold truncate">
                          {{ site.org.name }}
                        </p>
                        <p
                          v-if="linkDescription"
                          class="text-xs opacity-70 line-clamp-2"
                        >
                          {{ linkDescription }}
                        </p>
                        <p
                          class="text-xs opacity-60"
                          dir="ltr"
                        >
                          {{ linkHost }}
                        </p>
                      </div>
                    </div>
                    <p class="whitespace-pre-wrap">
                      {{ shareText }}
                    </p>
                  </div>
                </div>
              </div>
            </div>
            <div class="flex flex-wrap gap-2">
              <UButton
                :href="whatsapp"
                target="_blank"
                icon="i-simple-icons-whatsapp"
                label="Share on WhatsApp"
                color="success"
              />
              <UButton
                variant="outline"
                color="neutral"
                icon="i-lucide-copy"
                label="Copy message"
                @click="copy(shareText, 'Message')"
              />
            </div>
          </div>
        </div>
      </UCard>

      <UCard v-if="tab === 'link' && canEditMessages">
        <template #header>
          <h2 class="font-semibold">
            Share image
          </h2>
        </template>
        <p class="text-sm text-muted mb-3">
          Shown in link previews on WhatsApp, Facebook and elsewhere. A wide image (1200 × 630) works best.
        </p>
        <div class="flex flex-wrap items-end gap-4">
          <div
            v-if="data.shareImageUrl"
            class="w-64 aspect-[1200/630] rounded-md overflow-hidden border border-default"
          >
            <img
              :src="data.shareImageUrl"
              alt=""
              class="size-full object-cover"
            >
          </div>
          <div class="flex gap-2">
            <UButton
              size="sm"
              variant="soft"
              icon="i-lucide-image"
              :label="data.shareImageUrl ? 'Change' : 'Choose an image'"
              @click="pickingImage = true"
            />
            <UButton
              v-if="data.shareImageUrl"
              size="sm"
              variant="soft"
              icon="i-lucide-crop"
              label="Crop"
              @click="recrop"
            />
            <UButton
              v-if="data.shareImageUrl"
              size="sm"
              variant="ghost"
              color="neutral"
              icon="i-lucide-x"
              label="Remove"
              @click="setShareImage(undefined)"
            />
          </div>
        </div>
      </UCard>

      <p
        v-if="tab === 'link'"
        class="text-sm text-muted flex items-center gap-2"
      >
        <UIcon
          name="i-lucide-hand-heart"
          class="text-primary"
        />
        Prayer.Tools is free for every site.
        <ULink
          :to="data.donateUrl"
          target="_blank"
          class="text-primary underline"
        >Support Prayer.Tools</ULink>
      </p>

      <PtImagePicker
        v-model:open="pickingImage"
        :language="site.site.default_language"
        crop-next
        @select="(a) => { pickingImage = false; cropping = { src: a.url, crop: null } }"
      />
      <PtCropModal
        v-model:open="cropOpen"
        :src="cropping?.src ?? null"
        use="share"
        :crop="cropping?.crop"
        @done="setShareImage"
      />
    </div>
  </div>
</template>
