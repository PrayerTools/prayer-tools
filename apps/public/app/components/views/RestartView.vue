<script setup lang="ts">
defineProps<{ token: string, valid: boolean }>()
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('restart.title')} · ${site.value.name}` })
</script>

<template>
  <div class="max-w-2xl mx-auto px-4 py-16 space-y-4">
    <h1 class="text-3xl font-bold">{{ t('restart.title') }}</h1>
    <template v-if="valid">
      <p class="text-stone-700">{{ t('restart.body', { site: site.name }) }}</p>
      <form method="post" :action="`/restart/${token}`">
        <UButton type="submit" :label="t('restart.confirm')" />
      </form>
    </template>
    <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
  </div>
</template>
