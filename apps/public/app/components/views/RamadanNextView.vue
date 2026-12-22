<script setup lang="ts">
import type { RamadanCampaignView } from '~~/shared/view'
import { RAMADAN_NEXT_YEAR, ramadanDateRange } from '~~/shared/ramadan'

const props = defineProps<{ dates: { start: string, end: string }, campaigns: RamadanCampaignView[], years: number[], adminUrl: string, donateUrl: string }>()
const range = computed(() => ramadanDateRange(props.dates))
useHead({
  title: `Ramadan ${RAMADAN_NEXT_YEAR} · Prayer.Tools`,
  meta: [{ name: 'description', content: () => `Unite with thousands of people around the world in 30 days of prayer for Muslims, ${range.value}, ${RAMADAN_NEXT_YEAR}.` }]
})
</script>

<template>
  <PlatformPage :title="`Pray for Muslims during Ramadan ${RAMADAN_NEXT_YEAR}`" :intro="['Unite with thousands of people around the world in 30 days of prayer for Muslims.']" :admin-url="adminUrl" :donate-url="donateUrl">
    <template #heading>
      <p class="flex items-center gap-2 text-lg font-semibold"><UIcon name="i-lucide-calendar-days" class="size-5 text-(--ui-primary)" aria-hidden="true" />Around {{ range }}</p>
      <div class="flex flex-wrap gap-3 pt-1">
        <UButton :to="`${adminUrl}/orgs/new`" external size="lg" icon="i-lucide-plus" label="Start a campaign" />
        <UButton to="/ramadan-champions" external size="lg" variant="outline" icon="i-lucide-info" label="What a champion does" />
        <UButton v-if="campaigns.length" to="#ramadan-map" external size="lg" variant="outline" icon="i-lucide-map" label="See the map" />
      </div>
      <RamadanYears :years="years" :current="RAMADAN_NEXT_YEAR" />
    </template>
    <RamadanCampaigns v-if="campaigns.length" :campaigns="campaigns" />
    <RamadanAbout />
  </PlatformPage>
</template>
