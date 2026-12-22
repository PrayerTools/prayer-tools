<script setup lang="ts">
import { STAFF_CONTACT_TOPICS, type StaffContactTopic } from '@prayertools/shared/staff-contact-topics'

defineProps<{ turnstileSiteKey: string | null }>()
const topic = defineModel<StaffContactTopic>('topic', { required: true })
const { t } = useI18n()

const topics = Object.entries(STAFF_CONTACT_TOPICS).map(([value, label]) => ({ value: value as StaffContactTopic, label }))
const state = reactive({ name: '', email: '', message: '', turnstile: '' })
const turnstile = useTemplateRef('turnstile')
const sending = ref(false)
const done = ref(false)
const error = ref<string | null>(null)

async function submit() {
  sending.value = true
  error.value = null
  try {
    await $fetch('/api/platform-contact', { method: 'POST', body: { ...state, topic: topic.value } })
    done.value = true
  } catch (err) {
    const key = `errors.${(err as { data?: { statusMessage?: string } }).data?.statusMessage ?? 'generic'}`
    error.value = t(key) === key ? t('errors.generic') : t(key)
    // A token works once.
    turnstile.value?.reset()
  } finally {
    sending.value = false
  }
}
</script>

<template>
  <UAlert v-if="done" color="success" variant="soft" icon="i-lucide-send" :title="t('contact.done')" role="status" />
  <form v-else class="space-y-4" @submit.prevent="submit">
    <div class="grid gap-4 sm:grid-cols-2">
      <UFormField label="Name" name="contact-name">
        <UInput v-model="state.name" autocomplete="name" size="lg" class="w-full" />
      </UFormField>
      <UFormField :label="t('signup.email')" name="contact-email" required>
        <UInput v-model="state.email" type="email" autocomplete="email" required size="lg" class="w-full" />
      </UFormField>
    </div>
    <UFormField label="Topic" name="contact-topic">
      <USelect v-model="topic" :items="topics" :portal="false" :ui="{ item: 'outline-none! data-highlighted:not-data-disabled:before:bg-primary/20' }" size="lg" class="w-full" />
    </UFormField>
    <UFormField :label="t('contact.message')" name="contact-message" required>
      <UTextarea v-model="state.message" :rows="6" :maxlength="10000" required size="lg" class="w-full" />
    </UFormField>
    <TurnstileWidget ref="turnstile" v-model="state.turnstile" :site-key="turnstileSiteKey" />
    <UAlert v-if="error" color="error" variant="soft" :title="error" role="alert" />
    <UButton type="submit" size="lg" icon="i-lucide-send" :loading="sending" :label="t('contact.send')" />
  </form>
</template>
