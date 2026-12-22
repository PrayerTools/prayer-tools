<script setup lang="ts">
import type { RamadanCampaignView } from '~~/shared/view'

defineProps<{ campaigns: RamadanCampaignView[] }>()
</script>

<template>
  <SectionCard title="Campaigns" title-id="ramadan-campaigns">
    <table class="my-2 w-full text-start text-sm sm:text-base">
      <thead class="text-sm text-stone-600">
        <tr>
          <th scope="col" class="py-3 pe-3 text-start font-medium">Campaign</th>
          <th scope="col" class="px-3 py-3 text-end font-medium">Coverage</th>
          <th scope="col" class="py-3 ps-3 text-end font-medium">Time committed</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="(c, i) in campaigns" :key="i" class="border-t border-stone-200">
          <th scope="row" class="py-3 pe-3 text-start font-medium wrap-anywhere">
            <a v-if="c.url" :href="c.url" dir="auto" class="underline underline-offset-4">{{ c.name }}</a>
            <span v-else dir="auto">{{ c.name }}</span>
            <span v-if="c.flags" class="ms-2 font-normal">{{ c.flags }}</span>
          </th>
          <td class="px-3 py-3 text-end tabular-nums text-stone-700">{{ c.coverage === null ? '–' : `${c.coverage}%` }}</td>
          <td class="py-3 ps-3 text-end tabular-nums text-stone-700">{{ c.time }}</td>
        </tr>
      </tbody>
    </table>
  </SectionCard>
  <div id="ramadan-map" class="scroll-mt-6">
    <SectionCard title="Campaigns by country" title-id="ramadan-map-title">
      <LazyRamadanMap :campaigns="campaigns">
        <template #fallback><div class="aspect-[2/1]" /></template>
      </LazyRamadanMap>
    </SectionCard>
  </div>
</template>
