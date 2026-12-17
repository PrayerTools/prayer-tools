<script setup lang="ts">
// The input for one component block field, chosen by the field's type.
import type { BlockField } from '../../lib/blocks'
import { getMarketingImageUpload } from '../utils/marketing-inserters'

const props = defineProps<{ field: BlockField, value: string | number | undefined }>()
const emit = defineEmits<{ update: [value: string | number | null] }>()

const toast = useToast()
const imageUpload = getMarketingImageUpload()
const uploading = ref(false)
const text = computed(() => String(props.value ?? ''))

function setText(v: unknown) {
  emit('update', String(v ?? ''))
}

function setNumber(v: unknown) {
  emit('update', typeof v === 'number' ? v : null)
}

async function upload(e: Event) {
  const file = (e.target as HTMLInputElement).files?.[0]
  if (!file || !imageUpload) return
  uploading.value = true
  try {
    emit('update', (await imageUpload(file)).url)
  } catch (err) {
    toast.add({ title: 'The image could not be uploaded.', description: err instanceof Error ? err.message : undefined, color: 'error' })
  } finally {
    uploading.value = false
  }
}
</script>

<template>
  <UTextarea
    v-if="props.field.type === 'textarea'"
    :model-value="text"
    :rows="3"
    autoresize
    class="w-full"
    @update:model-value="setText"
  />
  <UInputNumber
    v-else-if="props.field.type === 'number'"
    :model-value="Number(props.value ?? 0)"
    :min="props.field.min"
    :max="props.field.max"
    :step="props.field.step"
    class="w-full"
    @update:model-value="setNumber"
  />
  <USelect
    v-else-if="props.field.type === 'select'"
    :model-value="text"
    :items="props.field.options ?? []"
    class="w-full"
    @update:model-value="setText"
  />
  <div
    v-else-if="props.field.type === 'color'"
    class="flex items-center gap-2"
  >
    <UPopover>
      <button
        type="button"
        class="size-8 shrink-0 rounded-md border border-(--ui-border-accented)"
        :style="{ background: text || '#ffffff' }"
        :aria-label="`Choose ${props.field.label.toLowerCase()}`"
      />
      <template #content>
        <UColorPicker
          :model-value="text || '#ffffff'"
          class="p-2"
          @update:model-value="setText"
        />
      </template>
    </UPopover>
    <UInput
      :model-value="text"
      class="w-full"
      @update:model-value="setText"
    />
  </div>
  <div
    v-else-if="props.field.type === 'image'"
    class="space-y-2"
  >
    <img
      v-if="text"
      :src="text"
      alt=""
      class="max-h-28 w-full rounded-md object-cover"
    >
    <div class="flex gap-2">
      <UInput
        :model-value="text"
        placeholder="https://"
        class="w-full"
        @update:model-value="setText"
      />
      <UButton
        v-if="imageUpload"
        as="label"
        icon="i-lucide-upload"
        color="neutral"
        variant="outline"
        :loading="uploading"
        aria-label="Upload an image"
      >
        <input
          type="file"
          accept="image/*"
          class="sr-only"
          @change="upload"
        >
      </UButton>
    </div>
  </div>
  <UInput
    v-else
    :model-value="text"
    :placeholder="props.field.type === 'url' ? 'https://' : undefined"
    :type="props.field.type === 'url' ? 'url' : 'text'"
    class="w-full"
    @update:model-value="setText"
  />
</template>
