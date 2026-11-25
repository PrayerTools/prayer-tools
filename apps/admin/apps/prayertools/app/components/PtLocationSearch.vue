<script setup lang="ts">
// Picks the site's location (the prayed-for place, its country and coordinates)
// with a place search that runs as the user types.
export interface PtLocation {
  name: string
  // ISO 3166-1 alpha-2 code.
  country: string | null
  latitude: number | null
  longitude: number | null
}

const model = defineModel<PtLocation | null>({ default: null })

interface Place { name: string, label: string, country: string | null, kind: string | null, latitude: number, longitude: number }

const regionNames = new Intl.DisplayNames(['en'], { type: 'region' })
// "Birmingham, United Kingdom", or just "France" when the place is the country.
const chosenLabel = computed(() => {
  if (!model.value) return ''
  const country = model.value.country ? regionNames.of(model.value.country) : undefined
  return country && country !== model.value.name ? `${model.value.name}, ${country}` : model.value.name
})

const query = ref(model.value?.name ?? '')
// The text of the chosen place; the input showing it doesn't trigger a search.
let chosen = query.value
watch(() => model.value?.name, (name) => {
  if (name) chosen = query.value = name
})
const places = ref<Place[]>([])
const searching = ref(false)
const searched = ref(false)
const error = ref('')

let timer: ReturnType<typeof setTimeout> | undefined
let latest = 0

function reset() {
  clearTimeout(timer)
  latest++
  places.value = []
  searched.value = false
  searching.value = false
}

watch(query, (q) => {
  clearTimeout(timer)
  if (q === chosen) return
  if (q.trim().length < 2) {
    reset()
    error.value = ''
    return
  }
  timer = setTimeout(search, 300)
})

async function search() {
  clearTimeout(timer)
  const q = query.value.trim()
  if (q.length < 2) return
  const id = ++latest
  searching.value = true
  error.value = ''
  try {
    const res = await $fetch<{ places: Place[] }>('/api/pt/sites/geocode', { query: { q } })
    if (id !== latest) return
    places.value = res.places
    searched.value = true
  } catch (err) {
    if (id !== latest) return
    error.value = ptErrorMessage(err)
  } finally {
    if (id === latest) searching.value = false
  }
}

function pick(p: Place) {
  model.value = { name: p.name, country: p.country, latitude: p.latitude, longitude: p.longitude }
  chosen = query.value = p.name
  reset()
}

function useTyped() {
  const name = query.value.trim()
  model.value = name ? { name, country: null, latitude: null, longitude: null } : null
  chosen = query.value
  reset()
}

function clear() {
  model.value = null
  chosen = query.value = ''
  reset()
}
</script>

<template>
  <div class="space-y-2">
    <UInput
      v-model="query"
      placeholder="Search for a city, region or country"
      icon="i-lucide-map-pin"
      :loading="searching"
      autocomplete="off"
      class="w-full"
      @keydown.enter.prevent="search"
    />
    <p
      v-if="error"
      class="text-sm text-(--ui-error)"
    >
      {{ error }}
    </p>
    <ul
      v-if="places.length"
      class="rounded-md border border-(--ui-border) divide-y divide-(--ui-border)"
    >
      <li
        v-for="p in places"
        :key="`${p.latitude},${p.longitude}`"
      >
        <button
          type="button"
          class="w-full text-start px-3 py-2 hover:bg-(--ui-bg-elevated)"
          @click="pick(p)"
        >
          <div class="font-medium text-sm">
            {{ p.name }}
          </div>
          <div class="text-xs text-(--ui-text-muted) truncate">
            {{ p.label }}
          </div>
        </button>
      </li>
    </ul>
    <div
      v-if="searched && !searching && !places.length"
      class="text-sm text-(--ui-text-muted)"
    >
      No places found.
      <UButton
        variant="link"
        size="sm"
        :label="`Use “${query}” without a map location`"
        @click="useTyped"
      />
    </div>
    <div
      v-if="model"
      class="flex items-center gap-2 text-sm"
    >
      <UIcon
        name="i-lucide-map-pin-check"
        class="text-(--ui-success)"
      />
      <span>{{ chosenLabel }}</span>
      <UButton
        variant="ghost"
        color="neutral"
        size="xs"
        icon="i-lucide-x"
        aria-label="Clear location"
        @click="clear"
      />
    </div>
  </div>
</template>
