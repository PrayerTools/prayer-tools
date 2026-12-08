<script setup lang="ts">
defineProps<{ token: string, campaign: string | null }>()
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('leave.title')} · ${site.value.name}` })
</script>

<template>
  <PageCard :title="t('leave.title')" title-id="leave-title">
    <template v-if="campaign">
      <p class="text-stone-700">{{ t('leave.body', { campaign, site: site.name }) }}</p>
      <form method="post" :action="`/l/${token}`">
        <UButton type="submit" color="error" icon="i-lucide-bell-off" :label="t('leave.confirm', { campaign })" />
      </form>
    </template>
    <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
  </PageCard>
</template>
