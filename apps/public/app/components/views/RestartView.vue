<script setup lang="ts">
defineProps<{ token: string, valid: boolean }>()
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('restart.title')} · ${site.value.name}` })
</script>

<template>
  <PageCard :title="t('restart.title')" title-id="restart-title">
    <template v-if="valid">
      <p class="text-stone-700">{{ t('restart.body', { site: site.name }) }}</p>
      <form method="post" :action="`/restart/${token}`">
        <UButton type="submit" icon="i-lucide-bell" :label="t('restart.confirm')" />
      </form>
    </template>
    <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
  </PageCard>
</template>
