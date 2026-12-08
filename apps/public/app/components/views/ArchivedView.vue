<script setup lang="ts">
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => site.value.name })
</script>

<template>
  <PageCard :title="site.name" title-id="archived-title" centered>
    <p class="text-lg text-stone-700">{{ t('archived.body') }}</p>
    <UButton to="https://prayer.tools" external variant="outline" trailing-icon="i-lucide-external-link" :label="t('archived.more')" />
  </PageCard>
</template>
