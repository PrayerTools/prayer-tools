<script setup lang="ts">
// The hero's campaign name, sized from its length and the hero's width so it stays on one
// line down to a minimum size, then wraps. CJK and Hangul characters count double (about 1em wide).
const props = defineProps<{ text: string }>()
const { site } = useSite()

const WIDE = /[\u1100-\u115F\u2E80-\uA4CF\uAC00-\uD7A3\uF900-\uFAFF\uFE30-\uFE4F\uFF00-\uFF60\uFFE0-\uFFE6]/u
const width = computed(() => Array.from(props.text).reduce((n, ch) => n + (WIDE.test(ch) ? 2 : 1), 0))
</script>

<template>
  <h1 dir="auto" :lang="site.lang" class="hero-title font-bold leading-tight text-balance" :style="{ '--title-chars': Math.max(width, 1) }">{{ text }}</h1>
</template>

<style scoped>
/* 160cqi / chars allows about 0.62em per character; needs an @container ancestor (CampaignHero). */
.hero-title { font-size: clamp(1.5rem, calc(160cqi / var(--title-chars)), 1.875rem); }
@media (min-width: 40rem) {
  .hero-title { font-size: clamp(1.875rem, calc(160cqi / var(--title-chars)), 3rem); }
}
</style>
