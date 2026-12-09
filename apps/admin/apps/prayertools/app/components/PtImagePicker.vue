<script setup lang="ts">
// Picks an image from the champion's personal library, or uploads one.
// Uploads always go to the personal library so they can be reused on any site.
// With `heroFor`, it also offers the built-in hero images, the template's first.
// With `cropNext`, it says the chosen image opens in the cropper.
// With `altOptional`, an upload may skip its description (headers, logos and share
// images, which are decoration or have no alt text on the page).
// Unless `site` is false, it also offers the images used on the current site, so
// the site's team can reuse each other's images; those have no library `id`.
import { HERO_IMAGES, heroImagesFor, type HeroImage } from '@prayertools/shared/hero-images'

interface Asset {
  id: string | null
  url: string
  url_small: string | null
  alt: { source: string, values: Record<string, string> } | null
  credit: string | null
  focal_x: number
  focal_y: number
}

const open = defineModel<boolean>('open', { default: false })
const emit = defineEmits<{ select: [{ url: string, alt: string, credit: string | null, asset: Asset }], hero: [url: string] }>()
const props = withDefaults(defineProps<{ language?: string, heroFor?: string | null, cropNext?: boolean, altOptional?: boolean, site?: boolean }>(), { language: 'en', heroFor: undefined, cropNext: false, altOptional: false, site: true })
const description = computed(() => [
  props.heroFor === undefined ? 'Your image library. Images you upload can be reused on any of your sites.' : 'A photo of your own of the place or people you pray for works best. Images you upload can be reused on any of your sites.',
  props.cropNext ? 'You can crop the image in the next step.' : ''
].filter(Boolean).join(' '))

const heroSuggested = computed(() => props.heroFor === undefined ? [] : heroImagesFor(props.heroFor))
const heroMore = computed(() => props.heroFor === undefined ? [] : HERO_IMAGES.filter(i => !heroSuggested.value.includes(i)))
const heroGroups = computed(() => [
  { label: `Suggested for ${PT_LABELS.template[props.heroFor ?? ''] ?? 'this template'}`, images: heroSuggested.value },
  { label: heroSuggested.value.length ? 'More images' : 'Image library', images: heroMore.value }
].filter(g => g.images.length) as { label: string, images: HeroImage[] }[])

const { data, refresh, status } = useFetch<{ assets: Asset[] }>('/api/pt/assets', { immediate: false, key: 'pt-assets' })
const { data: siteData, refresh: refreshSite } = useFetch<{ images: Pick<Asset, 'url' | 'alt' | 'credit'>[] }>('/api/pt/site/images', { immediate: false, key: 'pt-site-images' })
watch(open, (o) => {
  if (!o) return
  refresh()
  if (props.site) refreshSite().catch(() => {})
})

const siteAssets = computed<Asset[]>(() => {
  if (!props.site) return []
  const mine = new Set((data.value?.assets ?? []).map(a => a.url))
  return (siteData.value?.images ?? []).filter(i => !mine.has(i.url))
    .map(i => ({ ...i, id: null, url_small: null, focal_x: 0.5, focal_y: 0.5 }))
})
const groups = computed(() => [
  { key: 'mine', label: siteAssets.value.length ? 'Your images' : '', assets: data.value?.assets ?? [] },
  { key: 'site', label: 'Images on this site', assets: siteAssets.value }
].filter(g => g.key === 'mine' || g.assets.length))

const file = ref<File | null>(null)
const alt = ref('')
const credit = ref('')
const uploading = ref(false)
const toast = usePtToast()

function altOf(a: Asset): string {
  return a.alt?.values[props.language] || a.alt?.values[a.alt?.source ?? ''] || ''
}

async function upload() {
  if (!file.value || (!props.altOptional && !alt.value.trim())) return
  uploading.value = true
  try {
    const form = new FormData()
    form.append('file', file.value)
    if (alt.value.trim()) form.append('alt', JSON.stringify({ source: props.language, values: { [props.language]: alt.value.trim() } }))
    if (credit.value.trim()) form.append('credit', credit.value.trim())
    const res = await $fetch<{ asset: Asset }>('/api/pt/assets', { method: 'POST', body: form })
    file.value = null
    alt.value = ''
    credit.value = ''
    await refresh()
    choose(res.asset)
  } catch (err) {
    toast.fail(err, 'Upload failed')
  } finally {
    uploading.value = false
  }
}

function choose(a: Asset) {
  emit('select', { url: a.url, alt: altOf(a), credit: a.credit, asset: a })
}
</script>

<template>
  <UModal
    v-model:open="open"
    title="Images"
    :description="description"
    :ui="{ content: 'max-w-3xl' }"
  >
    <template #body>
      <div class="space-y-6">
        <div class="rounded-md border border-dashed border-(--ui-border-accented) p-4 space-y-3">
          <UFileUpload
            v-model="file"
            accept="image/*"
            label="Upload an image"
            description="JPEG, PNG, WebP or GIF up to 12 MB. It is resized for slow connections."
            class="w-full min-h-32"
          />
          <div class="grid sm:grid-cols-2 gap-3">
            <UFormField
              :label="altOptional ? 'Describe the image (optional)' : 'Describe the image'"
              :help="altOptional ? 'Read aloud to people who can\'t see it. Leave it empty if the image is only decoration.' : 'Read aloud to people who can\'t see it.'"
              :required="!altOptional"
            >
              <UInput
                v-model="alt"
                class="w-full"
              />
            </UFormField>
            <UFormField label="Credit (optional)">
              <UInput
                v-model="credit"
                placeholder="Photo: …"
                class="w-full"
              />
            </UFormField>
          </div>
          <UButton
            :label="cropNext ? 'Upload and crop' : 'Upload and use'"
            icon="i-lucide-upload"
            :loading="uploading"
            :disabled="!file || (!altOptional && !alt.trim())"
            @click="upload"
          />
        </div>
        <div
          v-for="g in groups"
          :key="g.key"
          class="space-y-2"
        >
          <h3
            v-if="g.label"
            class="text-sm font-semibold"
          >
            {{ g.label }}
            <InfoTip
              v-if="g.key === 'site'"
              text="Images used in this site's prayer content, pages and emails, by anyone on the team."
            />
          </h3>
          <div
            v-if="g.key === 'mine' && status === 'pending'"
            class="text-sm text-(--ui-text-muted)"
          >
            Loading…
          </div>
          <div
            v-else-if="!g.assets.length"
            class="text-sm text-(--ui-text-muted)"
          >
            No images yet.
          </div>
          <div
            v-else
            class="grid grid-cols-2 sm:grid-cols-4 gap-3"
          >
            <button
              v-for="a in g.assets"
              :key="a.id ?? a.url"
              type="button"
              class="group relative aspect-square overflow-hidden rounded-md border border-(--ui-border) focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
              :aria-label="`Use ${altOf(a) || 'image'}`"
              @click="choose(a)"
            >
              <img
                :src="a.url_small || a.url"
                :alt="altOf(a)"
                class="size-full object-cover"
                :style="{ objectPosition: `${a.focal_x * 100}% ${a.focal_y * 100}%` }"
                loading="lazy"
              >
            </button>
          </div>
        </div>
        <div
          v-for="g in heroGroups"
          :key="g.label"
          class="space-y-2"
        >
          <h3 class="text-sm font-semibold">
            {{ g.label }}
          </h3>
          <div class="grid grid-cols-2 sm:grid-cols-3 gap-3">
            <button
              v-for="h in g.images"
              :key="h.url"
              type="button"
              class="aspect-video overflow-hidden rounded-md border border-(--ui-border) focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
              :aria-label="`Use ${h.alt.en}`"
              @click="emit('hero', h.url)"
            >
              <img
                :src="h.url"
                :alt="h.alt.en"
                class="size-full object-cover"
                loading="lazy"
              >
            </button>
          </div>
        </div>
      </div>
    </template>
  </UModal>
</template>
