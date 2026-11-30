<script setup lang="ts">
// What an autosaving editor last did with its changes, with Retry after a save fails.
import type { PtAutosaveStatus } from '../composables/usePtAutosave'

defineProps<{ status: PtAutosaveStatus, error?: string | null }>()
const emit = defineEmits<{ retry: [] }>()
</script>

<template>
  <span
    v-if="status === 'saving'"
    class="inline-flex items-center gap-1.5 text-sm text-(--ui-text-muted)"
  >
    <UIcon
      name="i-lucide-loader-circle"
      class="size-4 animate-spin"
    />
    Saving…
  </span>
  <span
    v-else-if="status === 'saved'"
    class="inline-flex items-center gap-1.5 text-sm text-(--ui-text-muted)"
  >
    <UIcon
      name="i-lucide-check"
      class="size-4"
    />
    Saved
  </span>
  <span
    v-else-if="status === 'error'"
    class="inline-flex items-center gap-1.5 text-sm text-(--ui-error)"
    :title="error ?? undefined"
  >
    <UIcon
      name="i-lucide-circle-alert"
      class="size-4"
    />
    Not saved
    <UButton
      size="xs"
      variant="link"
      color="error"
      label="Retry"
      class="p-0"
      @click="emit('retry')"
    />
  </span>
</template>
