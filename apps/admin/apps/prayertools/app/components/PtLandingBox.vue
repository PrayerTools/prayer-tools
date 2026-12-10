<script setup lang="ts">
// One landing page section in the editor: heading, what it shows, a handle to
// drag it and arrows that move it up or down the page, a show switch (or
// "Always shown"), and its fields. Clicking or focusing it selects the
// section, which the preview mirrors; a click also emits `activate`. A section
// that collapses grows and shrinks smoothly and, once `done`, is ticked.
const props = withDefaults(defineProps<{
  section: string
  title: string
  description?: string
  icon: string
  selected: boolean
  // null for sections that always show; undefined for a question that isn't a section.
  shown?: boolean | null
  canToggle: boolean
  // Which ways the section can move; absent for a section that stays in place.
  move?: { up: boolean, down: boolean }
  // Whether the fields show, for a section that collapses.
  open?: boolean
  // Hides the fields of any section, as while a section is dragged.
  collapsed?: boolean
  done?: boolean
}>(), { shown: undefined, open: undefined, collapsed: false, done: false })
const emit = defineEmits<{ 'select': [], 'activate': [], 'update:shown': [value: boolean], 'update:open': [value: boolean], 'move': [by: -1 | 1], 'drag-start': [], 'drag-end': [] }>()

const collapsible = computed(() => props.open !== undefined)
// The fields clip only while shut or moving, so their outlines and popovers show once open.
const moving = ref(false)
watch(() => props.open, () => {
  moving.value = true
})
function settled(e: TransitionEvent) {
  if (e.target === e.currentTarget) moving.value = false
}

// Moving the row can drop keyboard focus, so it returns to the arrow used, or
// to the other one at the end of the list.
async function moveBy(by: -1 | 1) {
  emit('move', by)
  await nextTick()
  const row = document.getElementById(`pt-ed-${props.section}`)
  const arrow = (d: number) => row?.querySelector<HTMLButtonElement>(`[data-pt-move="${d}"]:not(:disabled)`)
  ;(arrow(by) ?? arrow(-by))?.focus()
}

function onDragStart(e: DragEvent) {
  if (!e.dataTransfer) return
  e.dataTransfer.effectAllowed = 'move'
  e.dataTransfer.setData('text/plain', props.section)
  const row = document.getElementById(`pt-ed-${props.section}`)
  if (row) e.dataTransfer.setDragImage(row, 16, 16)
  emit('drag-start')
}
</script>

<template>
  <UCard
    :id="`pt-ed-${section}`"
    class="scroll-mt-20 transition-[box-shadow,background-color]"
    :class="selected ? PT_LANDING_SELECTED : ''"
    :ui="collapsible ? { header: open ? undefined : 'border-b-0', body: 'p-0 sm:p-0' } : undefined"
    @click="emit('select'); emit('activate')"
    @focusin="emit('select')"
  >
    <template #header>
      <div class="flex flex-wrap items-start gap-3">
        <span
          v-if="move"
          draggable="true"
          role="img"
          aria-label="Drag to move"
          class="-ms-1 mt-0.5 shrink-0 cursor-grab text-(--ui-text-dimmed) hover:text-(--ui-text) active:cursor-grabbing"
          @dragstart="onDragStart"
          @dragend="emit('drag-end')"
          @click.stop
        >
          <UIcon
            name="i-lucide-grip-vertical"
            class="size-5"
          />
        </span>
        <UButton
          v-if="collapsible"
          size="xs"
          variant="ghost"
          color="neutral"
          :icon="open ? 'i-lucide-chevron-down' : 'i-lucide-chevron-right'"
          :aria-label="open ? 'Collapse' : 'Expand'"
          :aria-expanded="open"
          @click.stop="emit('update:open', !open)"
        />
        <UIcon
          v-if="done && collapsible && !open"
          name="i-lucide-circle-check"
          class="size-5 shrink-0 mt-0.5 text-(--ui-success)"
        />
        <UIcon
          v-else
          :name="icon"
          class="size-5 shrink-0 mt-0.5"
          :class="shown === false ? 'text-(--ui-text-dimmed)' : 'text-(--ui-primary)'"
        />
        <div class="min-w-0 flex-1 basis-40">
          <p
            class="font-medium"
            :class="{ 'text-(--ui-text-muted)': shown === false }"
          >
            {{ title }}
          </p>
          <p
            v-if="description || $slots.description"
            class="text-sm text-(--ui-text-muted)"
          >
            <slot name="description">
              {{ description }}
            </slot>
          </p>
        </div>
        <div class="flex items-center gap-3 ms-auto">
          <slot name="actions" />
          <div
            v-if="move"
            class="flex shrink-0"
            @click.stop
          >
            <UButton
              size="xs"
              variant="ghost"
              color="neutral"
              icon="i-lucide-arrow-up"
              aria-label="Move up"
              data-pt-move="-1"
              :disabled="!move.up"
              @click="moveBy(-1)"
            />
            <UButton
              size="xs"
              variant="ghost"
              color="neutral"
              icon="i-lucide-arrow-down"
              aria-label="Move down"
              data-pt-move="1"
              :disabled="!move.down"
              @click="moveBy(1)"
            />
          </div>
          <UBadge
            v-if="props.shown === null"
            variant="subtle"
            color="neutral"
            label="Always shown"
          />
          <USwitch
            v-else-if="props.shown !== undefined"
            :model-value="props.shown"
            :disabled="!canToggle"
            label="Show"
            @click.stop
            @update:model-value="v => emit('update:shown', v)"
          />
        </div>
      </div>
    </template>
    <template
      v-if="$slots.default && !collapsed"
      #default
    >
      <div
        v-if="!collapsible"
        class="space-y-4"
        :class="{ 'opacity-60': shown === false }"
      >
        <slot />
      </div>
      <div
        v-else
        class="grid grid-cols-[minmax(0,1fr)] transition-[grid-template-rows,opacity] duration-300 ease-out"
        :class="open ? 'grid-rows-[1fr] opacity-100' : 'grid-rows-[0fr] opacity-0'"
        :inert="!open"
        @transitionend="settled"
      >
        <div
          class="min-h-0 min-w-0"
          :class="!open || moving ? 'overflow-hidden' : ''"
        >
          <div
            class="space-y-4 p-4 sm:p-6"
            :class="{ 'opacity-60': shown === false }"
          >
            <slot />
          </div>
        </div>
      </div>
    </template>
  </UCard>
</template>
