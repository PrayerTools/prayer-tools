<script setup lang="ts">
defineProps<{ code: string, provider: string | null, donateUrl: string }>()
const { t } = useI18n()
const themeStyle = usePlatformTheme()
useHead({ title: () => `${t('confirm_identity.title')} · Prayer.Tools` })
</script>

<template>
  <div class="platform-page min-h-dvh flex flex-col bg-[#fffaf5] text-[#202833] dark:text-slate-100" :style="themeStyle">
    <PlatformHeader />
    <main id="main" class="flex-1 max-w-2xl w-full mx-auto px-4 sm:px-6 py-12 sm:py-16 space-y-4">
      <h1 class="text-3xl font-semibold">{{ t('confirm_identity.title') }}</h1>
      <template v-if="provider">
        <p class="text-stone-700">{{ t('confirm_identity.body', { provider }) }}</p>
        <form method="post" :action="`/my/confirm/${encodeURIComponent(code)}`">
          <UButton type="submit" :label="t('confirm_identity.confirm')" />
        </form>
      </template>
      <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
    </main>
    <PlatformFooter :donate-url="donateUrl" />
  </div>
</template>
