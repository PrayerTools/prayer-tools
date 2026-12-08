<script setup lang="ts">
defineProps<{ code: string, provider: string | null, donateUrl: string }>()
const { t } = useI18n()
const themeStyle = usePlatformTheme()
useHead({ title: () => `${t('confirm_identity.title')} · Prayer.Tools` })
</script>

<template>
  <div class="platform-page min-h-dvh flex flex-col bg-[#fffaf5] text-[#202833] dark:text-slate-100" :style="themeStyle">
    <PlatformHeader />
    <main id="main" class="flex-1 max-w-4xl w-full mx-auto px-4 sm:px-6 py-12 sm:py-16 space-y-8">
      <div class="space-y-4">
        <div class="h-1 w-12 rounded-full bg-[#f58220]" aria-hidden="true" />
        <h1 class="text-3xl sm:text-4xl font-semibold tracking-tight">{{ t('my.title') }}</h1>
      </div>
      <div class="max-w-lg">
        <SectionCard :title="t('confirm_identity.title')" title-id="confirm-identity-title">
          <div class="space-y-4 py-5">
            <template v-if="provider">
              <p class="text-stone-700">{{ t('confirm_identity.body', { provider }) }}</p>
              <form method="post" :action="`/my/confirm/${encodeURIComponent(code)}`">
                <UButton type="submit" size="lg" icon="i-lucide-log-in" :label="t('confirm_identity.confirm')" />
              </form>
            </template>
            <template v-else>
              <p class="text-stone-700">{{ t('notice.link_invalid') }}</p>
              <UButton to="/my" external variant="outline" icon="i-lucide-arrow-left" :ui="{ leadingIcon: 'rtl:rotate-180' }" :label="t('my.title')" />
            </template>
          </div>
        </SectionCard>
      </div>
    </main>
    <PlatformFooter :donate-url="donateUrl" />
  </div>
</template>
