<script setup lang="ts">
import sections from '../../utils/insight.json'

defineProps<{ adminUrl: string, donateUrl: string }>()
useHead({ title: 'Pray with amazing insight · Prayer.Tools', meta: [{ name: 'description', content: 'How to pray strategically: the 10 elements found in every church multiplication movement, and 10 more that are common.' }] })
const GARRISON = 'https://gallery.mailchimp.com/d9ad41b66865008d664ac28bf/files/c2c21f47-0be2-451e-a3cc-78cdd7f620ac/Church_Planting_Movements_Garrison.pdf'
</script>

<template>
  <PlatformPage title="Pray with amazing insight" :intro="sections[0]!.intro" :admin-url="adminUrl" :donate-url="donateUrl">
    <template #heading>
      <div class="flex flex-wrap gap-3 pt-1">
        <UButton v-for="(s, i) in sections" :key="s.title" :to="`#elements-${i}`" external size="lg" variant="outline" icon="i-lucide-arrow-down" :label="s.title" />
        <UButton :to="GARRISON" external target="_blank" size="lg" variant="ghost" color="neutral" icon="i-lucide-file-text" label="David Garrison’s research (PDF)" />
      </div>
    </template>
    <div v-for="(s, i) in sections" :id="`elements-${i}`" :key="s.title" class="scroll-mt-6">
      <SectionCard :title="s.title" :title-id="`elements-title-${i}`">
        <div>
          <div v-if="i" class="space-y-3 py-5 text-stone-700">
            <p v-for="p in s.intro" :key="p">{{ p }}</p>
          </div>
          <section v-for="(item, n) in s.items" :key="item.title" class="space-y-3 py-6" :class="{ 'border-t border-stone-200': n + i > 0 }">
            <h3 class="text-lg font-semibold tracking-tight">{{ n + 1 }}. {{ item.title }}</h3>
            <p v-for="p in item.body" :key="p" class="leading-relaxed text-stone-700">{{ p }}</p>
          </section>
        </div>
      </SectionCard>
    </div>
  </PlatformPage>
</template>
