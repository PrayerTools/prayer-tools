<script setup lang="ts">
import type { RamadanYearView } from '~~/shared/view'

const props = defineProps<{ ramadan: RamadanYearView, years: number[], adminUrl: string, donateUrl: string }>()
useHead({
  title: () => `Ramadan ${props.ramadan.year} · Prayer.Tools`,
  meta: [{ name: 'description', content: () => props.ramadan.intro[0]! }]
})
</script>

<template>
  <PlatformPage :title="`Praying through Ramadan ${ramadan.year}`" :intro="ramadan.intro" :admin-url="adminUrl" :donate-url="donateUrl">
    <template #heading>
      <RamadanYears :years="years" :current="ramadan.year" />
      <div class="flex flex-wrap gap-3 pt-1">
        <UButton :to="`/ramadan-${years[0]}`" external size="lg" icon="i-lucide-moon-star" :label="`Join us for Ramadan ${years[0]}`" />
        <UButton to="#ramadan-map" external size="lg" variant="outline" icon="i-lucide-map" label="See the map" />
      </div>
    </template>
    <div v-if="ramadan.video" class="aspect-video overflow-hidden rounded-xl border border-stone-200 bg-stone-200">
      <iframe :src="`https://player.vimeo.com/video/${ramadan.video}?dnt=1`" :title="`Ramadan ${ramadan.year} video`" loading="lazy" allow="fullscreen; picture-in-picture" class="h-full w-full" />
    </div>
    <RamadanStats title="Prayer stats" :stats="ramadan.stats" />
    <RamadanCampaigns :campaigns="ramadan.campaigns" />
  </PlatformPage>
</template>
