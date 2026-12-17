<script setup lang="ts">
const items = [
  { label: 'Blocks', to: '/personal', icon: 'i-lucide-blocks', exempt: true },
  { label: 'Campaign templates', to: '/personal/campaigns', icon: 'i-lucide-bookmark', exempt: true }
]
</script>

<template>
  <PtSectionTabs :items="items" />
</template>
