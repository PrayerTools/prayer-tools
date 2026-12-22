<script setup lang="ts">
import type { StaffContactTopic } from '@prayertools/shared/staff-contact-topics'

const props = defineProps<{ adminUrl: string, turnstileSiteKey: string | null, donateUrl: string }>()
const themeStyle = usePlatformTheme()
useHead({
  title: 'Give · Prayer.Tools',
  meta: [{ name: 'description', content: 'Prayer.Tools is free for ministries and intercessors because of donations generously given by people like you.' }]
})

// Gifts are taken by Axia's embedded form; the project and code say they are for Prayer.Tools.
const GIFT_ORIGIN = 'https://axiainternational.net'
const GIFT_PROJECT = '943'
const GIFT_CODE = '208-7156GKT'

const TYPES = [
  { value: 'oneTime', label: 'One-time' },
  { value: 'recurring', label: 'Recurring' },
  { value: 'check', label: 'Check' }
] as const
const PRESETS = [25, 50, 100]

const type = ref<typeof TYPES[number]['value']>('oneTime')
const choice = ref<number | 'other' | null>(null)
const other = ref('')
const amount = computed(() => {
  const n = choice.value === 'other' ? Number(other.value) : choice.value
  return n && Number.isFinite(n) && n >= 1 ? n.toFixed(2) : null
})

const formUrl = ref<string | null>(null)
const formHeight = ref(650)
const formLoading = ref(true)
function openForm() {
  if (!amount.value) return
  formLoading.value = true
  formUrl.value = `${GIFT_ORIGIN}/embed/gift-payment?${new URLSearchParams({ project_id: GIFT_PROJECT, gift_type: type.value, amount: amount.value, code: GIFT_CODE })}`
}

// The form reports its height as it changes.
function onMessage(e: MessageEvent) {
  const height = Number(e.data)
  if (e.origin === GIFT_ORIGIN && height > 0) formHeight.value = Math.min(height, 5000)
}
onMounted(() => window.addEventListener('message', onMessage))
onBeforeUnmount(() => window.removeEventListener('message', onMessage))

const topic = ref<StaffContactTopic>('question')
const OTHER_WAYS: { title: string, image: string, body: string, action: string, icon: string, to: string, topic?: StaffContactTopic }[] = [
  { title: 'Share a testimony', image: '/give-photos/testimony.jpg', body: 'There’s no news like good news. Share a story about how God worked among your people group, or impacted intercessors, as a result of extraordinary prayer.', action: 'Send your story', icon: 'i-lucide-mail', to: '#contact', topic: 'testimony' },
  { title: 'Translate', image: '/give-photos/translate.jpg', body: 'Make it possible for people who speak other languages to champion or take part in future prayer campaigns.', action: 'Offer to translate', icon: 'i-lucide-mail', to: '#contact', topic: 'translation' },
  { title: 'Mobilize', image: '/give-photos/mobilize.jpg', body: 'Round ’em up! Get others to become champions for extraordinary prayer, or become one yourself.', action: 'Start a campaign', icon: 'i-lucide-plus', to: `${props.adminUrl}/orgs/new` },
  { title: 'Write', image: '/give-photos/write.jpg', body: 'Create and share prayer content that would be appropriate for any people group.', action: 'Offer to write', icon: 'i-lucide-mail', to: '#contact', topic: 'writing' }
]
const optionClass = 'flex min-h-12 cursor-pointer items-center justify-center rounded-lg border border-stone-300 px-3 text-center font-medium has-checked:border-(--ui-primary) has-checked:text-(--ui-primary) has-checked:ring-1 has-checked:ring-(--ui-primary) has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-(--ui-primary)'
</script>

<template>
  <div class="platform-page min-h-dvh flex flex-col bg-[#fffaf5] text-[#202833] dark:text-slate-100" :style="themeStyle">
    <PlatformHeader>
      <PlatformNav :admin-url="adminUrl" />
    </PlatformHeader>
    <main id="main" class="flex-1 max-w-4xl w-full mx-auto px-4 sm:px-6 py-12 sm:py-16 space-y-8">
      <div class="space-y-4">
        <div class="h-1 w-12 rounded-full bg-[#f58220]" aria-hidden="true" />
        <h1 class="text-3xl sm:text-4xl font-semibold tracking-tight">Give to Prayer.Tools</h1>
        <p class="max-w-2xl text-lg leading-relaxed text-stone-700 text-pretty">Jesus told you and me to make disciples who obey all He commanded. Your giving empowers strategic prayer for the multiplication of obedient disciples.</p>
        <p class="max-w-2xl text-lg leading-relaxed text-stone-700 text-pretty">Prayer.Tools is free for ministries and intercessors because of donations generously given by people like you.</p>
      </div>

      <div class="motion-safe:transition-[max-width] motion-safe:duration-300" :class="formUrl ? 'max-w-4xl' : 'max-w-lg'">
        <SectionCard title="Your gift" title-id="give-title">
          <template v-if="formUrl" #actions>
            <UButton variant="ghost" color="neutral" icon="i-lucide-arrow-left" label="Change amount" @click="formUrl = null" />
          </template>
          <div v-if="formUrl" class="relative -mx-5 overflow-hidden rounded-b-xl bg-[#ffffff]">
            <p v-if="formLoading" role="status" class="absolute inset-x-0 top-16 flex items-center justify-center gap-2 text-[#57534e]"><UIcon name="i-lucide-loader-circle" class="size-5 animate-spin" aria-hidden="true" />Loading the secure gift form</p>
            <iframe :src="formUrl" title="Secure gift form" :height="formHeight" allow="payment" class="relative block w-full" @load="formLoading = false" />
          </div>
          <form v-else class="space-y-5 py-5" @submit.prevent="openForm">
            <fieldset>
              <legend class="mb-2 text-sm font-medium">How would you like to give?</legend>
              <div class="grid grid-cols-3 gap-2">
                <label v-for="o in TYPES" :key="o.value" :class="optionClass"><input v-model="type" type="radio" name="type" :value="o.value" class="sr-only">{{ o.label }}</label>
              </div>
            </fieldset>
            <div v-if="type === 'check'" class="text-stone-700">
              <p>Send tax-deductible checks to:</p>
              <address class="mt-2 not-italic"><strong>Prayer.Tools c/o Gospel Ambition</strong><br>19500 State HWY 249 Ste 230<br>Houston, TX 77070</address>
            </div>
            <template v-else>
              <fieldset>
                <legend class="mb-2 text-sm font-medium">Amount (US dollars)</legend>
                <div class="grid grid-cols-2 gap-2 sm:grid-cols-4">
                  <label v-for="p in PRESETS" :key="p" :class="optionClass"><input v-model="choice" type="radio" name="amount" :value="p" class="sr-only">${{ p }}</label>
                  <label :class="optionClass"><input v-model="choice" type="radio" name="amount" value="other" class="sr-only">Other</label>
                </div>
              </fieldset>
              <UFormField v-if="choice === 'other'" label="Other amount">
                <UInput v-model="other" type="number" inputmode="decimal" min="1" step="0.01" placeholder="0.00" icon="i-lucide-dollar-sign" size="xl" class="w-full" />
              </UFormField>
              <UButton type="submit" size="xl" block icon="i-lucide-heart" label="Give now" :disabled="!amount" />
              <p class="text-sm text-stone-600">Your tax-deductible gift goes to the development and maintenance of Prayer.Tools.</p>
            </template>
          </form>
        </SectionCard>
      </div>

      <section aria-labelledby="give-other" class="space-y-5 pt-4">
        <h2 id="give-other" class="text-2xl font-semibold tracking-tight">Other ways to give</h2>
        <ul class="grid gap-5 sm:grid-cols-2">
          <li v-for="w in OTHER_WAYS" :key="w.title" class="flex flex-col overflow-hidden rounded-xl border border-stone-200 bg-white">
            <img :src="w.image" alt="" width="640" height="427" loading="lazy" class="aspect-[3/2] w-full object-cover">
            <div class="flex flex-1 flex-col items-start gap-3 p-5">
              <h3 class="font-semibold tracking-tight">{{ w.title }}</h3>
              <p class="flex-1 text-stone-700">{{ w.body }}</p>
              <UButton :to="w.to" external variant="outline" :icon="w.icon" :label="w.action" @click="w.topic && (topic = w.topic)" />
            </div>
          </li>
        </ul>
      </section>

      <div id="contact" class="max-w-2xl scroll-mt-6">
        <SectionCard title="Contact us" title-id="contact-title">
          <div class="space-y-4 py-5">
            <p class="text-stone-700">Write to the Prayer.Tools team. We will reply by email.</p>
            <PlatformContactForm v-model:topic="topic" :turnstile-site-key="turnstileSiteKey" />
          </div>
        </SectionCard>
      </div>
    </main>
    <PlatformFooter :donate-url="donateUrl" />
  </div>
</template>
