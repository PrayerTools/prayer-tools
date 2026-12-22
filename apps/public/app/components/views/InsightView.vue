<script setup lang="ts">
import sections from '../../utils/insight.json'

defineProps<{ adminUrl: string, donateUrl: string }>()
useHead({ title: 'Pray with amazing insight · Prayer.Tools', meta: [{ name: 'description', content: 'How to pray strategically: the 10 elements found in every church multiplication movement, and 10 more that are common.' }] })
const GARRISON = 'https://gallery.mailchimp.com/d9ad41b66865008d664ac28bf/files/c2c21f47-0be2-451e-a3cc-78cdd7f620ac/Church_Planting_Movements_Garrison.pdf'
const parts = [{ ...sections[0]!, key: 'universal' }, { ...sections[1]!, key: 'common' }]
</script>

<template>
  <PlatformArticle title="Pray with amazing insight" :intro="sections[0]!.intro" :admin-url="adminUrl" :donate-url="donateUrl">
    <template #intro>
      <a :href="GARRISON" target="_blank" rel="noopener" class="mt-7 inline-flex items-center gap-2 font-medium text-white underline underline-offset-4"><UIcon name="i-lucide-file-text" class="size-5" aria-hidden="true" />David Garrison’s research (PDF)</a>
    </template>
    <div class="lg:grid lg:grid-cols-[15rem_minmax(0,1fr)] lg:gap-16">
      <nav aria-label="On this page" class="hidden lg:block">
        <div class="sticky top-8 max-h-[calc(100dvh-4rem)] space-y-7 overflow-y-auto pe-2 text-sm">
          <div v-for="p in parts" :key="p.key">
            <a :href="`#${p.key}`" class="font-semibold underline-offset-4 hover:underline">{{ p.title }}</a>
            <ol class="mt-2">
              <li v-for="(item, n) in p.items" :key="item.title">
                <a :href="`#${p.key}-${n + 1}`" class="flex gap-2.5 py-1 leading-snug text-stone-600 underline-offset-4 hover:underline"><span class="w-4 shrink-0 text-end tabular-nums">{{ n + 1 }}</span>{{ item.title }}</a>
              </li>
            </ol>
          </div>
        </div>
      </nav>
      <div class="space-y-20 sm:space-y-28">
        <details class="border-y border-stone-300 lg:hidden">
          <summary class="flex min-h-12 cursor-pointer list-none items-center justify-between font-semibold [&::-webkit-details-marker]:hidden">On this page<UIcon name="i-lucide-chevron-down" class="size-5" aria-hidden="true" /></summary>
          <div v-for="p in parts" :key="p.key" class="pb-5">
            <a :href="`#${p.key}`" class="font-semibold">{{ p.title }}</a>
            <ol class="mt-1">
              <li v-for="(item, n) in p.items" :key="item.title">
                <a :href="`#${p.key}-${n + 1}`" class="flex gap-3 py-2 text-stone-700"><span class="w-5 shrink-0 text-end tabular-nums">{{ n + 1 }}</span>{{ item.title }}</a>
              </li>
            </ol>
          </div>
        </details>
        <section v-for="(p, i) in parts" :id="p.key" :key="p.key" :aria-labelledby="`${p.key}-title`" class="max-w-[42rem] scroll-mt-10">
          <h2 :id="`${p.key}-title`" class="text-3xl font-semibold tracking-tight sm:text-4xl">{{ p.title }}</h2>
          <div v-if="i" class="mt-6 space-y-4 text-lg leading-relaxed text-stone-700">
            <p v-for="t in p.intro" :key="t">{{ t }}</p>
          </div>
          <article v-for="(item, n) in p.items" :id="`${p.key}-${n + 1}`" :key="item.title" class="mt-12 scroll-mt-10 sm:mt-14">
            <h3 class="flex items-baseline gap-4 text-2xl font-semibold tracking-tight text-balance"><span class="shrink-0 text-(--ui-primary) tabular-nums">{{ n + 1 }}</span>{{ item.title }}</h3>
            <div class="mt-4 space-y-4 text-lg leading-relaxed text-stone-700">
              <p v-for="t in item.body" :key="t" class="text-pretty">{{ t }}</p>
            </div>
          </article>
        </section>
      </div>
    </div>
  </PlatformArticle>
</template>
