<script setup lang="ts">
defineProps<{ token: string, valid: boolean, account: boolean }>()
const { site } = useSite()
const { t } = useI18n()
useHead({ title: () => `${t('unsubscribe.title')} · ${site.value.name}` })
</script>

<template>
  <PageCard :title="t('unsubscribe.title')" title-id="unsubscribe-title">
    <template v-if="valid">
      <p class="text-stone-700">{{ t('unsubscribe.body', { site: site.name }) }}</p>
      <form method="post" :action="`/u/${token}`">
        <UButton type="submit" color="error" icon="i-lucide-bell-off" :label="t('unsubscribe.confirm')" />
      </form>
    </template>
    <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
    <template v-if="valid && account" #footer>
      <section class="space-y-3 py-2" aria-labelledby="unsubscribe-more">
        <h2 id="unsubscribe-more" class="font-semibold">{{ t('unsubscribe.more', { site: site.name }) }}</h2>
        <div class="flex flex-wrap gap-3">
          <form method="post" :action="`/u/${token}`">
            <input type="hidden" name="scope" value="all">
            <UButton type="submit" color="error" variant="outline" :label="t('unsubscribe.all')" />
          </form>
          <form method="post" :action="`/u/${token}`">
            <input type="hidden" name="scope" value="all_emails">
            <UButton type="submit" color="error" variant="outline" :label="t('unsubscribe.all_emails')" />
          </form>
        </div>
      </section>
    </template>
  </PageCard>
</template>
