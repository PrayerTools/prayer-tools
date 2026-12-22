<script setup lang="ts">
import type { RamadanCampaignView } from '~~/shared/view'
import world from '../utils/world-map.json'

// Countries shaded by how many campaigns prayed for them. Choosing one, on the
// map or in the list, shows its campaigns. Campaigns without a country are left out.
const props = defineProps<{ campaigns: RamadanCampaignView[] }>()

interface Shape { d: string, x: number, y: number, dot?: boolean }
const shapes = Object.entries(world.countries as Record<string, Shape>).map(([code, s]) => ({ code, ...s }))
const names = new Intl.DisplayNames(['en'], { type: 'region' })
const nameOf = (code: string) => names.of(code) ?? code

const byCountry = computed(() => {
  const out: Record<string, RamadanCampaignView[]> = {}
  for (const c of props.campaigns) for (const code of c.countries) (out[code] ??= []).push(c)
  return out
})
const count = (code: string) => byCountry.value[code]?.length ?? 0
const step = (n: number) => n >= 4 ? 3 : n >= 2 ? 2 : n
const LEGEND = [{ step: 1, label: '1 campaign' }, { step: 2, label: '2–3' }, { step: 3, label: '4 or more' }]

const options = computed(() => Object.keys(byCountry.value).map(code => ({ value: code, label: `${nameOf(code)} (${count(code)})` })).sort((a, b) => a.label.localeCompare(b.label)))
const selected = ref<string>()
const marks = computed(() => shapes.filter(s => s.dot && count(s.code)))

// Narrow screens start on Africa and Asia, where most campaigns are.
const narrow = useMediaQuery('(max-width: 639px)')
const REGION = { x: 440, y: 85, w: 420, h: 260 }
const inRegion = (code: string) => {
  const s = (world.countries as Record<string, Shape>)[code]
  return !s || (s.x > REGION.x && s.x < REGION.x + REGION.w && s.y > REGION.y && s.y < REGION.y + REGION.h)
}
const zoomed = computed(() => narrow.value && (!selected.value || inRegion(selected.value)))
const viewBox = computed(() => zoomed.value ? `${REGION.x} ${REGION.y} ${REGION.w} ${REGION.h}` : `0 0 ${world.width} ${world.height}`)

const tip = ref<{ code: string, x: number, y: number } | null>(null)
const box = useTemplateRef('box')
function hover(e: PointerEvent, code: string) {
  if (e.pointerType !== 'mouse' || !count(code)) return (tip.value = null)
  const r = box.value!.getBoundingClientRect()
  tip.value = { code, x: Math.min(Math.max(e.clientX - r.left, 90), r.width - 90), y: e.clientY - r.top }
}
function choose(code: string) {
  if (count(code)) selected.value = code
}

function useMediaQuery(query: string) {
  const list = window.matchMedia(query)
  const matches = ref(list.matches)
  const update = () => (matches.value = list.matches)
  onMounted(() => list.addEventListener('change', update))
  onBeforeUnmount(() => list.removeEventListener('change', update))
  return matches
}
</script>

<template>
  <div class="ramadan-map space-y-4 py-5">
    <div class="relative z-20 flex flex-wrap items-end justify-between gap-4">
      <UFormField label="Find a country" class="w-full sm:w-72">
        <USelect v-model="selected" :items="options" placeholder="Choose a country" :portal="false" :ui="{ item: 'outline-none! data-highlighted:not-data-disabled:before:bg-primary/20' }" size="lg" class="w-full" />
      </UFormField>
      <ul class="flex flex-wrap gap-x-4 gap-y-1 text-sm text-stone-600">
        <li v-for="l in LEGEND" :key="l.step" class="flex items-center gap-2"><span class="size-3 rounded-sm" :class="`map-${l.step}`" aria-hidden="true" />{{ l.label }}</li>
      </ul>
    </div>
    <div ref="box" class="relative" @pointerleave="tip = null">
      <svg :viewBox="viewBox" role="img" :aria-label="`World map: campaigns prayed for ${options.length} countries. Use the list above to choose one.`" class="block h-auto w-full rounded-lg">
        <path v-for="s in shapes" :key="s.code" :d="s.d" :class="[`map-${step(count(s.code))}`, count(s.code) && 'cursor-pointer', selected === s.code && 'map-selected']" @pointermove="hover($event, s.code)" @click="choose(s.code)" />
        <g v-for="s in marks" :key="`dot-${s.code}`" class="cursor-pointer" @pointermove="hover($event, s.code)" @click="choose(s.code)">
          <circle :cx="s.x" :cy="s.y" r="9" fill="transparent" />
          <circle :cx="s.x" :cy="s.y" :r="zoomed ? 3 : 4" :class="[`map-${step(count(s.code))}`, 'map-dot', selected === s.code && 'map-selected']" />
        </g>
      </svg>
      <div v-if="tip" class="pointer-events-none absolute z-10 -translate-x-1/2 -translate-y-full rounded-md border border-stone-200 bg-white px-3 py-1.5 text-sm whitespace-nowrap shadow-md" :style="{ left: `${tip.x}px`, top: `${tip.y - 10}px` }">
        <span class="font-semibold">{{ nameOf(tip.code) }}</span> · {{ count(tip.code) }} {{ count(tip.code) === 1 ? 'campaign' : 'campaigns' }}
      </div>
    </div>
    <div aria-live="polite">
      <div v-if="selected && byCountry[selected]" class="rounded-lg border border-stone-200 p-4">
        <h3 class="font-semibold">{{ nameOf(selected) }}</h3>
        <ul class="mt-2 space-y-2">
          <li v-for="(c, i) in byCountry[selected]" :key="i" class="flex flex-wrap items-baseline justify-between gap-x-4">
            <a v-if="c.url" :href="c.url" dir="auto" class="font-medium underline underline-offset-4 wrap-anywhere">{{ c.name }}</a>
            <span v-else dir="auto" class="font-medium wrap-anywhere">{{ c.name }}</span>
            <span class="text-sm text-stone-600 tabular-nums">{{ c.time }}</span>
          </li>
        </ul>
      </div>
      <p v-else class="text-sm text-stone-600">Choose a country on the map or in the list to see its campaigns.</p>
    </div>
  </div>
</template>

<style scoped>
/* One hue, light to dark (dark to light on the dark theme), checked for contrast against the card. */
.ramadan-map { --map-0: #e7e2dc; --map-1: #ea9a52; --map-2: #d0641f; --map-3: #8f3805; --map-line: #ffffff; --map-ink: #202833; }
.dark .ramadan-map { --map-0: #34465a; --map-1: #9c5424; --map-2: #d9803f; --map-3: #ffc08a; --map-line: #202c3a; --map-ink: #ffffff; }
.map-0 { fill: var(--map-0); background: var(--map-0); }
.map-1 { fill: var(--map-1); background: var(--map-1); }
.map-2 { fill: var(--map-2); background: var(--map-2); }
.map-3 { fill: var(--map-3); background: var(--map-3); }
path { stroke: var(--map-line); stroke-width: 0.5; }
.map-dot { stroke: var(--map-line); stroke-width: 1; }
.map-selected { stroke: var(--map-ink); stroke-width: 1.5; }
</style>
