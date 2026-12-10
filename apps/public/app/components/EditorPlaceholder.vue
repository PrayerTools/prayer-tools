<script setup lang="ts">
// A landing section that is switched on but has nothing to show yet. Only
// the admin editor's preview shows it, so the hint is in English like the admin.
// `customId` names the custom section it stands for.
const props = defineProps<{ section: string, title: string, customId?: string }>()

const HINTS: Record<string, string> = {
  goal: 'The campaign\'s dates, progress and calendar show here once it has a start date.',
  why: 'Nothing written yet. Write why people should pray, or hide this section.',
  about: 'Nothing written yet. Tell visitors more about what this campaign prays for, or hide this section.',
  custom: 'Nothing to show yet. Give this section a heading, text or a video, or hide it.',
  stories: 'No published stories yet. Once you publish stories from the Stories page they show like the examples below.',
  today: 'Today\'s prayer shows here once the campaign has prayer content for today.',
  app: 'Links to the Prayer.Tools app show here once the app is available.'
}

const EXAMPLE_STORIES = [
  { body: 'I set a reminder for my lunch break and prayed every day of the campaign. Reading the prayer guide helped me pray for people I had never thought about before.', name: 'Grace' },
  { body: 'Our small group took the early morning slot together. Knowing others were praying through the night kept us going.', name: null }
]
</script>

<template>
  <section :data-pt-section="props.customId ? undefined : props.section" :data-pt-custom="props.customId" class="rounded-xl border-2 border-dashed border-stone-300 bg-stone-100 p-6 text-stone-600" dir="ltr">
    <h2 class="text-2xl font-bold text-stone-500">{{ props.title }}</h2>
    <p class="mt-2 text-sm">{{ HINTS[props.section] }}</p>
    <!-- The shape of a day's prayer content: a heading, text, a Scripture passage and the button to keep praying. -->
    <div v-if="props.section === 'today'" class="mt-4 overflow-hidden rounded-xl border border-stone-200 bg-white opacity-70" aria-hidden="true">
      <div class="space-y-3 px-5 pt-6 pb-6 sm:px-8">
        <div class="h-5 w-2/5 rounded bg-stone-300" />
        <div class="space-y-2">
          <div class="h-3 w-full rounded bg-stone-200" />
          <div class="h-3 w-11/12 rounded bg-stone-200" />
          <div class="h-3 w-4/5 rounded bg-stone-200" />
        </div>
        <div class="space-y-2 border-s-4 border-stone-300 ps-4">
          <div class="h-3 w-5/6 rounded bg-stone-200" />
          <div class="h-3 w-2/3 rounded bg-stone-200" />
          <div class="h-2.5 w-1/4 rounded bg-stone-300" />
        </div>
        <div class="space-y-2">
          <div class="h-3 w-full rounded bg-stone-200" />
          <div class="h-3 w-3/4 rounded bg-stone-200" />
        </div>
      </div>
      <div class="flex justify-center border-t border-stone-200 px-5 py-5">
        <div class="h-10 w-48 rounded-md bg-stone-300" />
      </div>
    </div>
    <div v-if="props.section === 'stories'" class="mt-4 grid gap-4 sm:grid-cols-2 opacity-70">
      <figure v-for="(s, i) in EXAMPLE_STORIES" :key="i" class="m-0 rounded-xl bg-white border border-stone-200 p-5">
        <span class="mb-2 inline-block rounded bg-stone-200 px-1.5 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-stone-600">Example</span>
        <blockquote class="whitespace-pre-line text-stone-800">{{ s.body }}</blockquote>
        <figcaption class="mt-3 text-sm text-stone-600">— {{ s.name || 'Anonymous' }}</figcaption>
      </figure>
    </div>
    <p class="mt-3 text-xs uppercase tracking-wide text-stone-500">Only you see this, in the editor</p>
  </section>
</template>
