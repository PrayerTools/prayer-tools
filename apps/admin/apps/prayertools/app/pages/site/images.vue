<script setup lang="ts">
// The site's image library: images the team picks from anywhere on the site.
// Owners and editors describe, credit, archive and restore them; archiving
// only takes an image out of the library, and content using it keeps working.
definePageMeta({ middleware: 'auth' })
useHead({ title: 'Images' })

const { data: site, slug } = usePtSite()
const toast = usePtToast()

const view = ref<'library' | 'archived'>('library')
const viewItems = [{ label: 'Library', value: 'library' }, { label: 'Archived', value: 'archived' }]
const { data, refresh, status } = useFetch<PtSiteImages>('/api/pt/site/images', {
  key: computed(() => `pt-site-images-page-${slug.value}-${view.value}`),
  query: computed(() => (view.value === 'archived' ? { archived: '1' } : {})),
  watch: [view]
})

function altOf(a: PtSiteImage): string {
  return a.alt?.values[a.alt.source] ?? ''
}

const upload = reactive({ open: false, file: null as File | null, alt: '', credit: '', busy: false })
async function uploadImage() {
  const lang = site.value?.site.default_language ?? 'en'
  if (!upload.file) return
  upload.busy = true
  try {
    await ptUploadImage(upload.file, {
      alt: upload.alt.trim() ? { source: lang, values: { [lang]: upload.alt.trim() } } : null,
      credit: upload.credit.trim() || null
    }, true)
    Object.assign(upload, { open: false, file: null, alt: '', credit: '' })
    view.value = 'library'
    await refresh()
  } catch (err) {
    toast.fail(err, 'Upload failed')
  } finally {
    upload.busy = false
  }
}

const editing = ref<PtSiteImage | null>(null)
const saving = ref(false)
async function save(changes: Record<string, unknown>, done: string) {
  const image = editing.value
  if (!image) return
  saving.value = true
  try {
    await $fetch(`/api/pt/site/images/${image.id}`, { method: 'PATCH', body: changes })
    editing.value = null
    await refresh()
    toast.ok(done)
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div class="max-w-5xl mx-auto space-y-6">
    <header class="theme-page-header rounded-lg flex flex-wrap items-start justify-between gap-4">
      <h1 class="text-2xl font-bold">
        Images <InfoTip text="Your team's images for this site. Anyone on the team can use them in content, pages and emails; images uploaded while working on the site are added here." />
      </h1>
      <UButton
        v-if="data?.canUpload"
        icon="i-lucide-upload"
        label="Upload"
        @click="upload.open = true"
      />
    </header>

    <UCard>
      <template #header>
        <UTabs
          v-model="view"
          :items="viewItems"
          :content="false"
          size="sm"
          class="w-fit"
        />
      </template>
      <p
        v-if="!data && status === 'pending'"
        class="text-sm text-(--ui-text-muted)"
      >
        Loading…
      </p>
      <p
        v-else-if="!data?.images.length"
        class="text-sm text-(--ui-text-muted)"
      >
        {{ view === 'archived' ? 'No archived images.' : 'No images yet.' }}
      </p>
      <div
        v-else
        class="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-6 gap-3"
      >
        <button
          v-for="a in data.images"
          :key="a.id"
          type="button"
          class="aspect-square rounded-md overflow-hidden border border-(--ui-border) focus-visible:ring-2 focus-visible:ring-(--ui-primary)"
          :aria-label="`Open ${altOf(a) || 'image'}`"
          @click="editing = JSON.parse(JSON.stringify(a))"
        >
          <img
            :src="a.url_small || a.url"
            :alt="altOf(a)"
            class="size-full object-cover"
            loading="lazy"
          >
        </button>
      </div>
    </UCard>

    <USlideover
      :open="!!editing"
      title="Image"
      @update:open="(v) => { if (!v) editing = null }"
    >
      <template #body>
        <div
          v-if="editing && site"
          class="space-y-5"
        >
          <img
            :src="editing.url"
            :alt="altOf(editing)"
            class="w-full rounded-md border border-(--ui-border)"
          >
          <p class="text-sm text-(--ui-text-muted)">
            Added{{ editing.added_by_name ? ` by ${editing.added_by_name}` : '' }} <RelativeTime :value="editing.created_at" />
          </p>
          <fieldset
            :disabled="!data?.canManage"
            class="space-y-5"
          >
            <PtTranslatableInput
              v-model="editing.alt"
              :languages="site.site.languages"
              :default-language="site.site.default_language"
              label="Description"
              help="Read aloud to people who can't see it."
              :disabled="!data?.canManage"
            />
            <UFormField label="Credit">
              <UInput
                v-model="editing.credit"
                placeholder="Photo: …"
                class="w-full"
              />
            </UFormField>
          </fieldset>
          <div
            v-if="data?.canManage"
            class="flex justify-between"
          >
            <UButton
              label="Save"
              :loading="saving"
              @click="save({ alt: editing.alt, credit: editing.credit }, 'Image saved')"
            />
            <UButton
              v-if="editing.archived_at"
              color="neutral"
              variant="outline"
              icon="i-lucide-archive-restore"
              label="Restore"
              :loading="saving"
              @click="save({ archived: false }, 'Image restored')"
            />
            <UButton
              v-else
              color="neutral"
              variant="outline"
              icon="i-lucide-archive"
              label="Archive"
              :loading="saving"
              @click="save({ archived: true }, 'Image archived')"
            />
          </div>
        </div>
      </template>
    </USlideover>

    <UModal
      v-model:open="upload.open"
      title="Upload an image"
    >
      <template #body>
        <div class="space-y-5">
          <UFileUpload
            v-model="upload.file"
            accept="image/*"
            label="Choose an image"
            description="JPEG, PNG, WebP or GIF up to 12 MB. It is resized for slow connections."
            class="w-full min-h-32"
          />
          <UFormField
            label="Describe the image"
            help="Read aloud to people who can't see it. Leave it empty if the image is only decoration."
          >
            <UInput
              v-model="upload.alt"
              class="w-full"
            />
          </UFormField>
          <UFormField label="Credit (optional)">
            <UInput
              v-model="upload.credit"
              placeholder="Photo: …"
              class="w-full"
            />
          </UFormField>
        </div>
      </template>
      <template #footer>
        <div class="flex justify-end gap-2 w-full">
          <UButton
            color="neutral"
            variant="ghost"
            label="Cancel"
            @click="upload.open = false"
          />
          <UButton
            icon="i-lucide-upload"
            label="Upload"
            :loading="upload.busy"
            :disabled="!upload.file"
            @click="uploadImage"
          />
        </div>
      </template>
    </UModal>
  </div>
</template>
