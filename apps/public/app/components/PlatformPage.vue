<script setup lang="ts">
// A public Prayer.Tools page: header with the site links, heading, and footer.
defineProps<{ title: string, intro?: string[], adminUrl: string, donateUrl: string }>()
const themeStyle = usePlatformTheme()
</script>

<template>
  <div class="platform-page min-h-dvh flex flex-col bg-[#fffaf5] text-[#202833] dark:text-slate-100" :style="themeStyle">
    <PlatformHeader>
      <PlatformNav :admin-url="adminUrl" />
    </PlatformHeader>
    <main id="main" class="flex-1 max-w-4xl w-full mx-auto px-4 sm:px-6 py-12 sm:py-16 space-y-8">
      <div class="space-y-4">
        <div class="h-1 w-12 rounded-full bg-[#f58220]" aria-hidden="true" />
        <h1 class="text-3xl sm:text-4xl font-semibold tracking-tight text-balance">{{ title }}</h1>
        <p v-for="p in intro" :key="p" class="max-w-2xl text-lg leading-relaxed text-stone-700 text-pretty">{{ p }}</p>
        <slot name="heading" />
      </div>
      <slot />
    </main>
    <PlatformFooter :donate-url="donateUrl" />
  </div>
</template>
