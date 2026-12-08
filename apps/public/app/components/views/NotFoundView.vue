<script setup lang="ts">
const { site, link } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('notfound.title')} · ${site.value.name}` })
</script>

<template>
  <PageCard :title="t('notfound.title')" title-id="notfound-title">
    <p class="text-stone-700">{{ t('notfound.body') }}</p>
    <UButton :to="link('', [], { current: true })" icon="i-lucide-house" :label="t('notfound.home')" />
  </PageCard>
</template>
