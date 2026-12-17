<script setup lang="ts">
// The settings form for a component block, built from its field definitions.
import type { BlockField } from '../../lib/blocks'

const props = defineProps<{
  fields: Record<string, BlockField>
  values: Record<string, unknown>
}>()
const emit = defineEmits<{ update: [key: string, value: string | number | null] }>()

const rows = computed(() => Object.entries(props.fields).map(([key, field]) => {
  const v = props.values[key] ?? field.default
  return { key, field, value: v === null ? undefined : v as string | number | undefined }
}))
</script>

<template>
  <div class="space-y-4">
    <UFormField
      v-for="row in rows"
      :key="row.key"
      :label="row.field.label"
    >
      <MarketingBlockField
        :field="row.field"
        :value="row.value"
        @update="emit('update', row.key, $event)"
      />
    </UFormField>
  </div>
</template>
