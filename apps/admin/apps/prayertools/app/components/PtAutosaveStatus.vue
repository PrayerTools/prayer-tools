<script setup lang="ts">
// What an autosaving editor last did with its changes, with Retry after a save fails.
// "Saved" shows for a moment after each save and then fades, so it doesn't read as a button.
import type { PtAutosaveStatus } from '../composables/usePtAutosave'

const props = defineProps<{ status: PtAutosaveStatus, error?: string | null }>()
const emit = defineEmits<{ retry: [] }>()

const showSaved = ref(false)
let timer: ReturnType<typeof setTimeout> | undefined
watch(() => props.status, (s) => {
  clearTimeout(timer)
  showSaved.value = s === 'saved'
  if (showSaved.value) {
    timer = setTimeout(() => {
      showSaved.value = false
    }, 2500)
  }
})
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <Transition
    leave-active-class="transition-opacity duration-500"
    leave-to-class="opacity-0"
  >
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
      v-else-if="status === 'saved' && showSaved"
      class="inline-flex items-center gap-1.5 text-sm text-(--ui-success)"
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
  </Transition>
</template>
