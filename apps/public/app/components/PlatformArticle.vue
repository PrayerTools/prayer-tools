<script setup lang="ts">
// A Prayer.Tools page made for reading: the title and introduction on a dark
// band under the header, then text set directly on the page, without cards.
defineProps<{ title: string, intro: string[], adminUrl: string, donateUrl: string }>()
const themeStyle = usePlatformTheme()
</script>

<template>
  <div class="platform-page min-h-dvh flex flex-col bg-[#fffaf5] text-[#202833] dark:text-slate-100" :style="themeStyle">
    <PlatformHeader>
      <PlatformNav :admin-url="adminUrl" />
    </PlatformHeader>
    <main id="main" class="flex-1">
      <div class="bg-[#202833] text-white">
        <div class="mx-auto w-full max-w-5xl px-4 pt-12 pb-14 sm:px-6 sm:pt-16 sm:pb-20">
          <div class="h-1 w-12 rounded-full bg-[#f58220]" aria-hidden="true" />
          <h1 class="mt-7 text-4xl font-semibold tracking-tight text-balance sm:text-6xl sm:leading-[1.05]">{{ title }}</h1>
          <p v-for="p in intro" :key="p" class="mt-6 max-w-2xl text-lg leading-relaxed text-white/85 text-pretty sm:text-xl sm:leading-relaxed">{{ p }}</p>
          <slot name="intro" />
        </div>
      </div>
      <div class="mx-auto w-full max-w-5xl px-4 py-14 sm:px-6 sm:py-20">
        <slot />
      </div>
    </main>
    <PlatformFooter :donate-url="donateUrl" />
  </div>
</template>
