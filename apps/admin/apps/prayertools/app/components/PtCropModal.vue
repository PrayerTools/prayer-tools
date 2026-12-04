<script setup lang="ts">
// Crops an image for a logo or hero image (any shape) or a share image (1200 × 630) and saves
// the cropped file. `done` gives the new file's URL with the source and crop it
// was made from, so the crop can be changed later.
import type { ImageCrop } from '@prayertools/shared/db/schema'

const props = defineProps<{ src: string | null, use: 'logo' | 'share' | 'hero', crop?: ImageCrop | null }>()
const open = defineModel<boolean>('open', { required: true })
const emit = defineEmits<{ done: [{ url: string, sourceUrl: string, crop: ImageCrop }] }>()
const toast = usePtToast()

const value = ref<ImageCrop | null>(null)
watch(open, (o) => {
  if (o) value.value = props.crop ? { ...props.crop } : null
})

const saving = ref(false)
async function save() {
  if (!props.src || !value.value) return
  saving.value = true
  try {
    const res = await $fetch<{ url: string }>('/api/pt/images/crop', { method: 'POST', body: { source_url: props.src, crop: value.value, use: props.use } })
    emit('done', { url: res.url, sourceUrl: props.src, crop: value.value })
    open.value = false
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <UModal
    v-model:open="open"
    :title="use === 'logo' ? 'Crop the logo' : use === 'hero' ? 'Crop the hero image' : 'Crop the share image'"
    :ui="{ content: 'sm:max-w-3xl' }"
  >
    <template #body>
      <PtCropBox
        v-if="src && open"
        :key="src"
        v-model="value"
        :src="src"
        :aspect="use === 'share' ? 1200 / 630 : undefined"
      />
    </template>
    <template #footer>
      <div class="flex w-full justify-end gap-2">
        <UButton
          label="Cancel"
          variant="ghost"
          color="neutral"
          @click="open = false"
        />
        <UButton
          label="Use this part"
          :loading="saving"
          :disabled="!value"
          @click="save"
        />
      </div>
    </template>
  </UModal>
</template>
