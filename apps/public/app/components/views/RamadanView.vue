<script setup lang="ts">
import type { RamadanYearView } from '~~/shared/view'

const props = defineProps<{ ramadan: RamadanYearView, years: number[], nextStart: string | null, adminUrl: string, donateUrl: string }>()
const themeStyle = usePlatformTheme()
useHead({
  title: () => `Ramadan ${props.ramadan.year} · Prayer.Tools`,
  meta: [{ name: 'description', content: () => props.ramadan.intro[0]! }]
})

const next = computed(() => {
  if (!props.nextStart) return null
  const date = new Date(`${props.nextStart}T00:00:00Z`)
  return { year: date.getUTCFullYear(), day: new Intl.DateTimeFormat('en-US', { month: 'long', day: 'numeric', timeZone: 'UTC' }).format(date) }
})
</script>

<template>
  <div class="platform-page min-h-dvh flex flex-col bg-[#fffaf5] text-[#202833] dark:text-slate-100" :style="themeStyle">
    <PlatformHeader />
    <main id="main" class="flex-1 max-w-4xl w-full mx-auto px-4 sm:px-6 py-12 sm:py-16 space-y-8">
      <div class="space-y-4">
        <div class="h-1 w-12 rounded-full bg-[#f58220]" aria-hidden="true" />
        <h1 class="text-3xl sm:text-4xl font-semibold tracking-tight">Praying through Ramadan {{ ramadan.year }}</h1>
        <p v-for="p in ramadan.intro" :key="p" class="max-w-2xl text-lg leading-relaxed text-stone-700 text-pretty">{{ p }}</p>
        <nav aria-label="Ramadan by year" class="flex flex-wrap gap-2 pt-2">
          <UButton v-for="y in years" :key="y" :to="`/ramadan-${y}`" external :variant="y === ramadan.year ? 'soft' : 'outline'" :color="y === ramadan.year ? 'primary' : 'neutral'" :label="String(y)" :aria-current="y === ramadan.year ? 'page' : undefined" class="min-h-11 px-4" />
        </nav>
      </div>

      <SectionCard v-if="next" :title="`Ramadan ${next.year}`" title-id="ramadan-next">
        <div class="flex flex-col items-start gap-4 py-5 sm:flex-row sm:items-center sm:justify-between">
          <p class="text-stone-700">Ramadan is expected to begin around {{ next.day }}. Gather people to pray for a city, country or people group on your heart.</p>
          <UButton :to="`${adminUrl}/orgs/new`" external icon="i-lucide-plus" size="lg" class="shrink-0" label="Start a campaign" />
        </div>
      </SectionCard>

      <div v-if="ramadan.video" class="aspect-video overflow-hidden rounded-xl border border-stone-200 bg-stone-200">
        <iframe :src="`https://player.vimeo.com/video/${ramadan.video}?dnt=1`" :title="`Ramadan ${ramadan.year} video`" loading="lazy" allow="fullscreen; picture-in-picture" class="h-full w-full" />
      </div>

      <SectionCard title="Prayer stats" title-id="ramadan-stats">
        <dl class="grid gap-x-6 gap-y-5 py-5 sm:grid-cols-2">
          <div v-for="[label, value] in ramadan.stats" :key="label">
            <dt class="text-sm text-stone-600">{{ label }}</dt>
            <dd class="mt-1 text-2xl font-semibold tracking-tight tabular-nums">{{ value }}</dd>
          </div>
        </dl>
      </SectionCard>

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
            <tr v-for="(c, i) in ramadan.campaigns" :key="i" class="border-t border-stone-200">
              <th scope="row" class="py-3 pe-3 text-start font-medium wrap-anywhere">
                <a v-if="c.url" :href="c.url" dir="auto" class="underline underline-offset-4">{{ c.name }}</a>
                <span v-else dir="auto">{{ c.name }}</span>
                <span v-if="c.flags" class="ms-2 font-normal">{{ c.flags }}</span>
              </th>
              <td class="px-3 py-3 text-end tabular-nums text-stone-700">{{ c.coverage }}%</td>
              <td class="py-3 ps-3 text-end tabular-nums text-stone-700">{{ c.time }}</td>
            </tr>
          </tbody>
        </table>
      </SectionCard>
    </main>
    <PlatformFooter :donate-url="donateUrl" />
  </div>
</template>
