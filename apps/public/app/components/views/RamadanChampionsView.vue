<script setup lang="ts">
import type { RamadanYearView } from '~~/shared/view'
import { RAMADAN_NEXT_YEAR, ramadanDateRange } from '~~/shared/ramadan'

const props = defineProps<{ dates: { start: string, end: string }, last: RamadanYearView, adminUrl: string, donateUrl: string }>()
const range = computed(() => ramadanDateRange(props.dates))
useHead({
  title: `Champion prayer during Ramadan ${RAMADAN_NEXT_YEAR} · Prayer.Tools`,
  meta: [{ name: 'description', content: `Mobilize 96 or more intercessors to pray daily through Ramadan ${RAMADAN_NEXT_YEAR} for a movement among the Muslims you love.` }]
})
const start = computed(() => `${props.adminUrl}/orgs/new`)

const FACTS = [['720', 'continuous hours'], ['96+', 'intercessors'], ['30', 'days'], ['1', 'powerful God']]
const NEED = ['A heart for seeing a disciple making movement among Muslims', 'Persistence to find and mobilize 96 or more intercessors who pray in 15-minute increments around the clock']
const NOT_NEED = ['A marketing team', 'A lot of technical skills: we have made the hard part of building a 24/7 campaign easy', 'A building, an organization, corporate sponsorship or a big budget']
const FAQ = [
  { q: 'What happens after I start?', a: 'You choose the place or people you want to pray for, set the dates, and add daily prayer content from a library or write your own. Then you share your campaign’s link and people choose their prayer times.' },
  { q: 'What do you mean by movement?', a: 'When we say we are praying for movements, we mean disciple making movements like we see in the book of Acts. We are praying for every disciple to be equipped to make new disciples.', link: { to: '/about#movement', label: 'Read more about movements' } },
  { q: 'Why 96 or more intercessors?', a: 'There are 96 15-minute time blocks in a 24-hour day. It’s good to have some backup intercessors to cover for last-minute emergencies. Champions who have praying friends in several time zones will find it easier to fill the night.' },
  { q: 'Will I be doing this alone?', a: 'We encourage every champion of 24/7 prayer during Ramadan to mobilize a couple of others to help with promotion and content.' },
  { q: 'What about security?', a: 'Prayer network leaders have previously received death threats, so it’s probably wiser to just mobilize intercessors than to become known publicly as the official leader through public posts on social media or websites.' },
  { q: 'What does this cost?', a: 'It is truly free. Prayer.Tools is paid for by gifts from people like you.', link: { to: '/give', label: 'Give to Prayer.Tools' } },
  { q: 'What’s next after Ramadan?', a: 'We don’t know, but whether these 24/7 efforts continue or not, we hope that many prayer networks will, believing extraordinary prayer will precede all movements.' }
]
</script>

<template>
  <PlatformPage :title="`Champion non-stop prayer during Ramadan ${RAMADAN_NEXT_YEAR}`" :intro="[`Would God use you to mobilize 96 or more intercessors to pray daily through Ramadan ${RAMADAN_NEXT_YEAR} for a movement among the Muslims you love? We think so!`]" :admin-url="adminUrl" :donate-url="donateUrl">
    <template #heading>
      <p class="flex items-center gap-2 text-lg font-semibold"><UIcon name="i-lucide-calendar-days" class="size-5 text-(--ui-primary)" aria-hidden="true" />Around {{ range }}</p>
      <div class="pt-1"><UButton :to="start" external size="lg" icon="i-lucide-plus" label="Start a campaign" /></div>
    </template>
    <dl class="grid grid-cols-2 gap-4 sm:grid-cols-4">
      <div v-for="[n, label] in FACTS" :key="label" class="flex flex-col-reverse rounded-xl border border-stone-200 bg-white p-5">
        <dt class="text-sm text-stone-600">{{ label }}</dt>
        <dd class="text-3xl font-semibold tracking-tight">{{ n }}</dd>
      </div>
    </dl>
    <RamadanAbout />
    <SectionCard title="Champions wanted" title-id="champions-wanted">
      <div class="space-y-5 py-5">
        <p class="text-stone-700">Help us find champions to mobilize 24/7 prayer for Muslim cities, countries and people groups.</p>
        <div class="grid gap-6 sm:grid-cols-2">
          <div>
            <h3 class="font-semibold">You need</h3>
            <ul class="mt-3 space-y-3 text-stone-700">
              <li v-for="n in NEED" :key="n" class="flex gap-3"><UIcon name="i-lucide-check" class="mt-1 size-4 shrink-0 text-(--ui-primary)" aria-hidden="true" />{{ n }}</li>
            </ul>
          </div>
          <div>
            <h3 class="font-semibold">You don’t need</h3>
            <ul class="mt-3 space-y-3 text-stone-700">
              <li v-for="n in NOT_NEED" :key="n" class="flex gap-3"><UIcon name="i-lucide-x" class="mt-1 size-4 shrink-0 text-stone-500" aria-hidden="true" />{{ n }}</li>
            </ul>
          </div>
        </div>
      </div>
    </SectionCard>
    <RamadanStats :title="`Ramadan ${last.year} in review`" :stats="last.stats">
      <template #actions><UButton :to="`/ramadan-${last.year}`" external variant="ghost" color="neutral" icon="i-lucide-arrow-right" :label="`See Ramadan ${last.year}`" /></template>
    </RamadanStats>
    <SectionCard title="Questions champions ask" title-id="champions-faq">
      <dl>
        <div v-for="(f, i) in FAQ" :key="f.q" class="py-5" :class="{ 'border-t border-stone-200': i > 0 }">
          <dt class="font-semibold">{{ f.q }}</dt>
          <dd class="mt-2 text-stone-700">{{ f.a }} <a v-if="f.link" :href="f.link.to" class="underline underline-offset-4">{{ f.link.label }}</a></dd>
        </div>
      </dl>
    </SectionCard>
  </PlatformPage>
</template>
