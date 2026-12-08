<script setup lang="ts">
const props = defineProps<{ token: string }>()
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('expired.title')} · ${site.value.name}` })
const sent = ref(false)
const sending = ref(false)

async function send() {
  sending.value = true
  try {
    await $fetch('/api/manage/fresh-link', { method: 'POST', body: { token: props.token } })
  } catch {
    // the answer is the same either way
  }
  sent.value = true
  sending.value = false
}
</script>

<template>
  <PageCard :title="t('expired.title')" title-id="expired-title">
    <p class="text-stone-700">{{ t('expired.body') }}</p>
    <UAlert v-if="sent" color="success" variant="soft" icon="i-lucide-mail" :title="t('expired.sent')" role="status" />
    <UButton v-else-if="token" :loading="sending" icon="i-lucide-send" :label="t('expired.send')" @click="send" />
    <template #footer>
      <UButton :href="site.myUrl" external variant="ghost" color="neutral" class="-ms-2.5" trailing-icon="i-lucide-arrow-right" :ui="{ trailingIcon: 'rtl:rotate-180' }" :label="t('footer.my')" />
    </template>
  </PageCard>
</template>
