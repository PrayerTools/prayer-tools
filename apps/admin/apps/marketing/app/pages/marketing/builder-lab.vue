<script setup lang="ts">
// A trial page for the drag-and-drop builder over a sample email, with the
// email as sent beside it.
import type { MarketingDoc } from '../../utils/marketing-ui'

definePageMeta({ middleware: 'auth' })
useHead({ title: 'Email builder' })

interface Preview { subject: string, html: string }

const toast = useToast()
const meta = ref<{ defaultLanguage: string } | null>(null)
const subject = ref('Ramadan 2027 is eight weeks away')

const para = (text: string) => ({ type: 'paragraph', content: [{ type: 'text', text }] })

const doc = ref<MarketingDoc>({
  type: 'doc',
  content: [
    { type: 'heading', attrs: { level: 2 }, content: [{ type: 'text', text: 'Ramadan 2027 is eight weeks away' }] },
    para('Dear {first_name}, thank you for praying with us last year. This Ramadan we want to cover every day of the month in prayer for the Muslim world.'),
    { type: 'mktSection', attrs: { background: '#eef2ff', padding: 24, radius: 8 }, content: [
      { type: 'heading', attrs: { level: 3 }, content: [{ type: 'text', text: 'Three ways to help' }] },
      { type: 'bulletList', content: ['Pray each day', 'Invite a friend', 'Start a campaign'].map(t => ({ type: 'listItem', content: [para(t)] })) }
    ] },
    { type: 'mktButton', attrs: { label: 'Sign up to pray', href: 'https://prayer.tools', color: '#2563eb', align: 'center' } },
    { type: 'mktSpacer', attrs: { height: 16 } },
    { type: 'ptCampaignCard', attrs: { image: null, title: 'Ramadan 2027', dates: '17 February – 18 March', blurb: 'Join thousands praying through the month for the Muslim world.', href: 'https://prayer.tools', buttonLabel: 'Sign up to pray', color: '#2563eb' } },
    para('— The Prayer.Tools team')
  ]
} as MarketingDoc)

const previewed = ref<Preview | null>(null)
const sending = ref(false)

function body() {
  const lang = meta.value?.defaultLanguage ?? 'en'
  return { versions: { [lang]: { subject: subject.value, content: doc.value } }, source_language: lang, audiences: [], lang }
}

async function preview() {
  if (!meta.value) return
  try {
    previewed.value = await $fetch<Preview>('/api/marketing/preview', { method: 'POST', body: body() })
  } catch (err) {
    toast.add({ title: 'The preview failed.', description: err instanceof Error ? err.message : undefined, color: 'error' })
  }
}

let timer: ReturnType<typeof setTimeout> | undefined
function schedule() {
  clearTimeout(timer)
  timer = setTimeout(preview, 500)
}
watch([doc, subject], schedule, { deep: true })

async function sendTest() {
  sending.value = true
  try {
    const res = await $fetch<{ to: string }>('/api/marketing/test', { method: 'POST', body: body() })
    toast.add({ title: `Test sent to ${res.to}`, color: 'success' })
  } catch (err) {
    toast.add({ title: 'The test wasn\'t sent.', description: err instanceof Error ? err.message : undefined, color: 'error' })
  } finally {
    sending.value = false
  }
}

onMounted(async () => {
  meta.value = await $fetch<{ defaultLanguage: string }>('/api/marketing/meta')
  await preview()
})
</script>

<template>
  <div class="mx-auto max-w-[1400px] space-y-4 p-6">
    <div class="flex flex-wrap items-center justify-between gap-3">
      <h1 class="text-xl font-semibold">
        Email builder
      </h1>
      <div class="flex items-center gap-2">
        <UInput
          v-model="subject"
          class="w-80"
          aria-label="Subject"
        />
        <UButton
          icon="i-lucide-send"
          label="Send me a test"
          color="neutral"
          variant="outline"
          :loading="sending"
          @click="sendTest"
        />
      </div>
    </div>
    <MarketingBuilder v-model="doc" />
    <UCard>
      <template #header>
        <span class="font-medium">The email as sent</span>
      </template>
      <iframe
        v-if="previewed"
        :srcdoc="previewed.html"
        title="Email preview"
        class="h-[900px] w-full rounded-md border border-(--ui-border) bg-white"
      />
    </UCard>
  </div>
</template>
