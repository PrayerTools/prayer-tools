<script setup lang="ts">
// A PtLookEditor card's header: clicking it shows that card's preview beside
// the editor (on wide screens, where the preview shows).
defineProps<{ title: string, previewed: boolean }>()
const emit = defineEmits<{ select: [] }>()
</script>

<template>
  <div
    role="button"
    tabindex="0"
    :aria-pressed="previewed"
    class="flex items-center justify-between gap-3 cursor-pointer rounded-md focus-visible:outline-2 focus-visible:outline-(--ui-primary)"
    @click="emit('select')"
    @keydown.enter.prevent="emit('select')"
    @keydown.space.prevent="emit('select')"
  >
    <h2 class="text-xl font-semibold">
      {{ title }}
    </h2>
    <span
      class="hidden lg:flex items-center gap-1.5 text-sm"
      :class="previewed ? 'text-(--ui-primary)' : 'text-(--ui-text-muted) hover:text-(--ui-text-highlighted)'"
    >
      <UIcon
        name="i-lucide-eye"
        class="size-4"
      />
      {{ previewed ? 'Previewed' : 'Preview' }}
    </span>
  </div>
</template>
