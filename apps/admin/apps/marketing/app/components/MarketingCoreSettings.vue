<script setup lang="ts">
// Settings for the editor's standard nodes that have any: images and columns.
const props = defineProps<{ type: string, attrs: Record<string, unknown> }>()
const emit = defineEmits<{ update: [patch: Record<string, unknown>] }>()

const SPLITS = [
  { label: 'Equal', value: 'equal' },
  { label: 'Narrow, then wide', value: '33,67' },
  { label: 'Wide, then narrow', value: '67,33' }
]

const split = computed(() => (Array.isArray(props.attrs.widths) ? props.attrs.widths.join(',') : 'equal'))
</script>

<template>
  <div
    v-if="props.type === 'image'"
    class="space-y-4"
  >
    <img
      v-if="props.attrs.src"
      :src="String(props.attrs.src)"
      alt=""
      class="max-h-28 w-full rounded-md object-cover"
    >
    <UFormField label="Alt text">
      <UInput
        :model-value="String(props.attrs.alt ?? '')"
        class="w-full"
        @update:model-value="(v: unknown) => emit('update', { alt: v })"
      />
    </UFormField>
    <UFormField label="Link">
      <UInput
        :model-value="String(props.attrs.href ?? '')"
        placeholder="https://"
        class="w-full"
        @update:model-value="(v: unknown) => emit('update', { href: v || null })"
      />
    </UFormField>
  </div>
  <div
    v-else-if="props.type === 'columns'"
    class="space-y-4"
  >
    <UFormField label="Column widths">
      <USelect
        :model-value="split"
        :items="SPLITS"
        class="w-full"
        @update:model-value="(v: unknown) => emit('update', { widths: v === 'equal' ? null : String(v).split(',').map(Number) })"
      />
    </UFormField>
  </div>
</template>
