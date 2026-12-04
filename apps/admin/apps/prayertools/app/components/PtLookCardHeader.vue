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
      class="hidden lg:flex items-center gap-1.5 rounded-md px-2.5 py-1.5 text-sm font-medium ring ring-inset transition-colors"
      :class="previewed ? 'bg-(--ui-primary)/10 text-(--ui-primary) ring-(--ui-primary)/25' : 'ring-(--ui-border-accented) text-(--ui-text) hover:bg-(--ui-bg-elevated)'"
    >
      <UIcon
        name="i-lucide-eye"
        class="size-4"
      />
      {{ previewed ? 'Previewed' : 'Preview' }}
    </span>
  </div>
</template>
