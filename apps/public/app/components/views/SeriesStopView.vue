<script setup lang="ts">
defineProps<{ token: string, valid: boolean }>()
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('series_stop.title')} · ${site.value.name}` })
</script>

<template>
  <PageCard :title="t('series_stop.title')" title-id="series-stop-title">
    <template v-if="valid">
      <p class="text-stone-700">{{ t('series_stop.body', { site: site.name }) }}</p>
      <form method="post" :action="`/x/${token}`">
        <UButton type="submit" color="error" icon="i-lucide-mail-x" :label="t('series_stop.confirm')" />
      </form>
    </template>
    <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
  </PageCard>
</template>
