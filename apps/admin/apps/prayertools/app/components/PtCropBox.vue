<script setup lang="ts">
// Picks the part of an image to keep: a box over the image, dragged to move and
// by its corners to resize, kept to `aspect` (width ÷ height) when given. The
// crop is in fractions of the image; it starts as the largest centred box.
import type { ImageCrop } from '@prayertools/shared/db/schema'

const props = defineProps<{ src: string, aspect?: number }>()
const crop = defineModel<ImageCrop | null>({ default: null })

const MIN = 0.05
const img = ref<HTMLImageElement>()
const natural = ref<{ w: number, h: number } | null>(null)

// Height of the box per unit of width, in fractions of the image.
const heightPerWidth = computed(() => props.aspect && natural.value ? natural.value.w / (props.aspect * natural.value.h) : null)

function fullCrop(): ImageCrop {
  const k = heightPerWidth.value
  if (!k) return { x: 0, y: 0, w: 1, h: 1 }
  return k <= 1 ? { x: 0, y: (1 - k) / 2, w: 1, h: k } : { x: (1 - 1 / k) / 2, y: 0, w: 1 / k, h: 1 }
}
function onLoad() {
  if (!img.value) return
  natural.value = { w: img.value.naturalWidth, h: img.value.naturalHeight }
  if (!crop.value) crop.value = fullCrop()
}

const clamp = (v: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, v))
const boxStyle = computed(() => {
  const c = crop.value
  return c ? { left: `${c.x * 100}%`, top: `${c.y * 100}%`, width: `${c.w * 100}%`, height: `${c.h * 100}%` } : { display: 'none' }
})

type Handle = 'move' | 'nw' | 'ne' | 'sw' | 'se'
const HANDLES: Exclude<Handle, 'move'>[] = ['nw', 'ne', 'sw', 'se']
let drag: { handle: Handle, start: { x: number, y: number }, from: ImageCrop, rect: DOMRect } | null = null

function onDown(handle: Handle, e: PointerEvent) {
  if (!crop.value || !img.value) return
  drag = { handle, start: { x: e.clientX, y: e.clientY }, from: { ...crop.value }, rect: img.value.getBoundingClientRect() }
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
}
function onMove(e: PointerEvent) {
  if (!drag) return
  const { handle, from, rect } = drag
  if (handle === 'move') {
    const dx = (e.clientX - drag.start.x) / rect.width
    const dy = (e.clientY - drag.start.y) / rect.height
    crop.value = { ...from, x: clamp(from.x + dx, 0, 1 - from.w), y: clamp(from.y + dy, 0, 1 - from.h) }
    return
  }
  // The corner opposite the dragged one stays put.
  const east = handle.endsWith('e')
  const south = handle.startsWith('s')
  const ax = east ? from.x : from.x + from.w
  const ay = south ? from.y : from.y + from.h
  const px = clamp((e.clientX - rect.left) / rect.width, 0, 1)
  const py = clamp((e.clientY - rect.top) / rect.height, 0, 1)
  const roomW = east ? 1 - ax : ax
  const roomH = south ? 1 - ay : ay
  let w = Math.abs(px - ax)
  let h = Math.abs(py - ay)
  const k = heightPerWidth.value
  if (k) {
    w = Math.max(w, h / k)
    w = clamp(w, MIN, Math.min(roomW, roomH / k))
    h = w * k
  } else {
    w = clamp(w, MIN, roomW)
    h = clamp(h, MIN, roomH)
  }
  crop.value = { x: east ? ax : ax - w, y: south ? ay : ay - h, w, h }
}
function onUp() {
  drag = null
}

// Arrow keys nudge the box by 1% of the image.
function onKey(e: KeyboardEvent) {
  const c = crop.value
  const step = { ArrowLeft: [-0.01, 0], ArrowRight: [0.01, 0], ArrowUp: [0, -0.01], ArrowDown: [0, 0.01] }[e.key]
  if (!c || !step) return
  e.preventDefault()
  crop.value = { ...c, x: clamp(c.x + step[0]!, 0, 1 - c.w), y: clamp(c.y + step[1]!, 0, 1 - c.h) }
}
</script>

<template>
  <div class="flex justify-center">
    <div class="relative inline-block overflow-hidden select-none touch-none">
      <img
        ref="img"
        :src="src"
        alt=""
        draggable="false"
        class="block max-w-full max-h-[60vh]"
        @load="onLoad"
      >
      <div
        role="slider"
        tabindex="0"
        aria-label="Part of the image to keep"
        class="absolute cursor-move outline-2 outline-white shadow-[0_0_0_9999px_rgb(0_0_0/0.55)] focus-visible:outline-(--ui-primary)"
        :style="boxStyle"
        @pointerdown="onDown('move', $event)"
        @pointermove="onMove"
        @pointerup="onUp"
        @pointercancel="onUp"
        @keydown="onKey"
      >
        <span
          v-for="h in HANDLES"
          :key="h"
          class="absolute size-4 rounded-full bg-white ring-2 ring-black/40"
          :class="[
            h.startsWith('n') ? '-top-2' : '-bottom-2',
            h.endsWith('w') ? '-left-2' : '-right-2',
            h === 'nw' || h === 'se' ? 'cursor-nwse-resize' : 'cursor-nesw-resize'
          ]"
          @pointerdown.stop="onDown(h, $event)"
          @pointermove="onMove"
          @pointerup="onUp"
          @pointercancel="onUp"
        />
      </div>
    </div>
  </div>
</template>
