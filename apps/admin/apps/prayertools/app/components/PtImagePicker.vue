<script setup lang="ts">
// Picks an image from the site's image library, which the site's team shares,
// or uploads one into it. On a page that isn't part of a site it only uploads:
// the image is stored and used, without joining a library.
// With `heroFor`, it also offers the built-in hero images, the template's first.
// With `cropNext`, it says the chosen image opens in the cropper.
// With `altOptional`, an upload may skip its description (headers, logos and share
// images, which are decoration or have no alt text on the page).
import { HERO_IMAGES, heroImagesFor, type HeroImage } from '@prayertools/shared/hero-images'

const open = defineModel<boolean>('open', { default: false })
const emit = defineEmits<{ select: [{ url: string, alt: string, credit: string | null, asset: PtImage }], hero: [url: string] }>()
const props = withDefaults(defineProps<{ language?: string, heroFor?: string | null, cropNext?: boolean, altOptional?: boolean }>(), { language: 'en', heroFor: undefined, cropNext: false, altOptional: false })

const route = useRoute()
const slug = computed(() => String(route.params.orgSlug ?? ''))
const { data: library, refresh, status } = useFetch<PtSiteImages>('/api/pt/site/images', { key: computed(() => `pt-site-images-${slug.value}`), immediate: false, watch: false })
watch(open, (o) => {
  if (o && slug.value) refresh()
})
const inSite = computed(() => !!slug.value && !!library.value)
const canUpload = computed(() => !inSite.value || library.value!.canUpload)

const description = computed(() => [
  props.heroFor === undefined ? '' : 'A photo of your own of the place or people you pray for works best.',
  inSite.value ? 'The site\'s image library, shared by your team.' : '',
  props.cropNext ? 'You can crop the image in the next step.' : ''
].filter(Boolean).join(' ') || undefined)

const heroSuggested = computed(() => props.heroFor === undefined ? [] : heroImagesFor(props.heroFor))
const heroMore = computed(() => props.heroFor === undefined ? [] : HERO_IMAGES.filter(i => !heroSuggested.value.includes(i)))
const heroGroups = computed(() => [
  { label: `Suggested for ${PT_LABELS.template[props.heroFor ?? ''] ?? 'this template'}`, images: heroSuggested.value },
  { label: heroSuggested.value.length ? 'More images' : 'Built-in images', images: heroMore.value }
].filter(g => g.images.length) as { label: string, images: HeroImage[] }[])

const file = ref<File | null>(null)
const alt = ref('')
const credit = ref('')
const uploading = ref(false)
const toast = usePtToast()

function altOf(a: PtImage): string {
  return a.alt?.values[props.language] || a.alt?.values[a.alt?.source ?? ''] || ''
}

async function upload() {
  if (!file.value || (!props.altOptional && !alt.value.trim())) return
  uploading.value = true
  try {
    const image = await ptUploadImage(file.value, {
      alt: alt.value.trim() ? { source: props.language, values: { [props.language]: alt.value.trim() } } : null,
      credit: credit.value.trim() || null
    }, inSite.value)
    file.value = null
    alt.value = ''
    credit.value = ''
    if (inSite.value) await refresh()
    choose(image)
  } catch (err) {
    toast.fail(err, 'Upload failed')
  } finally {
    uploading.value = false
  }
}

function choose(a: PtImage) {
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
        <div
          v-if="canUpload"
          class="rounded-md border border-dashed border-(--ui-border-accented) p-4 space-y-3"
        >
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
          v-if="slug && (inSite || status === 'pending')"
          class="space-y-2"
        >
          <h3
            v-if="heroGroups.length"
            class="text-sm font-semibold"
          >
            This site's images
          </h3>
          <div
            v-if="!library && status === 'pending'"
            class="text-sm text-(--ui-text-muted)"
          >
            Loading…
          </div>
          <div
            v-else-if="!library?.images.length"
            class="text-sm text-(--ui-text-muted)"
          >
            No images yet.
          </div>
          <div
            v-else
            class="grid grid-cols-2 sm:grid-cols-4 gap-3"
          >
            <button
              v-for="a in library.images"
              :key="a.id"
              type="button"
              class="aspect-square overflow-hidden rounded-md border border-(--ui-border) focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
              :aria-label="`Use ${altOf(a) || 'image'}`"
              @click="choose(a)"
            >
              <img
                :src="a.url_small || a.url"
                :alt="altOf(a)"
                class="size-full object-cover"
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
