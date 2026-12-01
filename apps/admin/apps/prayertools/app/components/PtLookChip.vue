<script setup lang="ts">
// A PtLookEditor card that shows as a chip in the setup wizard while another
// card is open: the chip shows what is chosen (`summary` slot), is ticked once
// the card is `done`, and opens the card. Chip and card grow and shrink smoothly into each other.
const props = defineProps<{ title: string, collapsed: boolean, done?: boolean }>()
const emit = defineEmits<{ expand: [] }>()

// The card clips its content only while it is shut or moving, so its outline and popovers show once open.
const moving = ref(false)
watch(() => props.collapsed, () => {
  moving.value = true
})
function settled(e: TransitionEvent) {
  if (e.target === e.currentTarget) moving.value = false
}
</script>

<template>
  <div>
    <div
      class="grid grid-cols-[minmax(0,1fr)] transition-[grid-template-rows,opacity] duration-300 ease-out"
      :class="collapsed ? 'grid-rows-[1fr] opacity-100' : 'grid-rows-[0fr] opacity-0'"
      :inert="!collapsed"
    >
      <div class="min-h-0 min-w-0 overflow-hidden">
        <button
          type="button"
          class="flex w-full items-center gap-3 rounded-xl border border-(--ui-border) dark:border-(--ui-border-accented) bg-(--ui-bg-elevated)/50 hover:bg-(--ui-bg-elevated) px-4 py-3 text-start transition-colors"
          :aria-label="`${title}: open`"
          @click="emit('expand')"
        >
          <UIcon
            :name="done ? 'i-lucide-circle-check' : 'i-lucide-circle'"
            class="size-5 shrink-0"
            :class="done ? 'text-(--ui-success)' : 'text-(--ui-text-dimmed)'"
          />
          <span class="shrink-0 font-semibold">{{ title }}</span>
          <span class="flex min-w-0 flex-1 items-center gap-2 text-sm text-(--ui-text-muted)">
            <slot name="summary" />
          </span>
          <UIcon
            name="i-lucide-chevron-down"
            class="size-4 shrink-0 text-(--ui-text-muted)"
          />
        </button>
      </div>
    </div>
    <div
      class="grid grid-cols-[minmax(0,1fr)] transition-[grid-template-rows,opacity] duration-300 ease-out"
      :class="collapsed ? 'grid-rows-[0fr] opacity-0' : 'grid-rows-[1fr] opacity-100'"
      :inert="collapsed"
      @transitionend="settled"
    >
      <div
        class="min-h-0 min-w-0"
        :class="collapsed || moving ? 'overflow-hidden' : ''"
      >
        <slot />
      </div>
    </div>
  </div>
</template>
