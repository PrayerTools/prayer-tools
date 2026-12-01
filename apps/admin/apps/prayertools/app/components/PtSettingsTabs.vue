<script setup lang="ts">
const { can } = usePtSite()
const { data: meta } = usePtMeta()
const items = computed(() => [
  { label: 'Settings', to: '/site/settings', icon: 'i-lucide-settings' },
  ...(can('pt.site.manage') && meta.value?.customDomains ? [{ label: 'Domains', to: '/site/settings/domains', icon: 'i-lucide-globe' }] : [])
])
</script>

<template>
  <PtSectionTabs :items="items" />
</template>
