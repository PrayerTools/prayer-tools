<script setup lang="ts">
// Chooses which part of the hero image shows: the whole image with a box for
// what a wide screen shows and one for what a phone shows. Dragging over the
// image moves the boxes to the pointer. The result is the focal point the site
// uses as the image's object-position (`x`, `y`, 0–1).
const props = defineProps<{ src: string, disabled?: boolean }>()
const x = defineModel<number>('x', { required: true })
const y = defineModel<number>('y', { required: true })

// Width ÷ height of the hero band on a wide screen and on a phone.
const FRAMES = [
  { key: 'wide', label: 'Wide screens', aspect: 2.5, cls: 'border-white', labelCls: 'top-0' },
  { key: 'phone', label: 'Phones', aspect: 0.8, cls: 'border-(--ui-primary) border-dashed', labelCls: 'bottom-0' }
] as const

const ratio = ref<number | null>(null)
function onLoad(e: Event) {
  const i = e.target as HTMLImageElement
  ratio.value = i.naturalWidth / i.naturalHeight
}

// The part of the image a frame shows, as fractions: object-fit cover leaves
// slack on one axis, and the focal point places the frame along it.
function visible(aspect: number) {
  const r = ratio.value ?? 1
  const w = r > aspect ? aspect / r : 1
  const h = r > aspect ? 1 : r / aspect
  return { w, h, left: x.value * (1 - w), top: y.value * (1 - h) }
}
const boxes = computed(() => FRAMES.map((f) => {
  const v = visible(f.aspect)
  return { ...f, style: { left: `${v.left * 100}%`, top: `${v.top * 100}%`, width: `${v.w * 100}%`, height: `${v.h * 100}%` } }
}))

const clamp = (v: number) => Math.min(1, Math.max(0, v))
const wrap = ref<HTMLElement>()
let dragging = false
function centreOn(e: PointerEvent) {
  const rect = wrap.value!.getBoundingClientRect()
  const px = (e.clientX - rect.left) / rect.width
  const py = (e.clientY - rect.top) / rect.height
  // The narrowest frame sets the left–right position, the widest the up–down one.
  const narrow = visible(Math.min(...FRAMES.map(f => f.aspect)))
  const wide = visible(Math.max(...FRAMES.map(f => f.aspect)))
  if (narrow.w < 1) x.value = Math.round(clamp((px - narrow.w / 2) / (1 - narrow.w)) * 100) / 100
  if (wide.h < 1) y.value = Math.round(clamp((py - wide.h / 2) / (1 - wide.h)) * 100) / 100
}
function onDown(e: PointerEvent) {
  if (props.disabled) return
  dragging = true
  wrap.value!.setPointerCapture(e.pointerId)
  centreOn(e)
}
function onMove(e: PointerEvent) {
  if (dragging) centreOn(e)
}
function onUp() {
  dragging = false
}
</script>

<template>
  <div
    ref="wrap"
    class="relative inline-block overflow-hidden rounded-md select-none touch-none"
    :class="disabled ? '' : 'cursor-move'"
    @pointerdown="onDown"
    @pointermove="onMove"
    @pointerup="onUp"
    @pointercancel="onUp"
  >
    <img
      :src="src"
      alt=""
      draggable="false"
      class="block max-w-full max-h-72"
      @load="onLoad"
    >
    <div
      v-for="b in boxes"
      :key="b.key"
      class="absolute border-2 pointer-events-none"
      :class="b.cls"
      :style="b.style"
    >
      <span
        class="absolute start-0 bg-black/60 px-1.5 py-0.5 text-xs text-white"
        :class="b.labelCls"
      >{{ b.label }}</span>
    </div>
  </div>
</template>
