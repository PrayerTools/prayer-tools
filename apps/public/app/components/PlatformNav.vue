<script setup lang="ts">
import { RAMADAN_NEXT_YEAR } from '~~/shared/ramadan'

// The header links of Prayer.Tools' public pages: inline on wide screens, a menu on narrow ones.
const props = defineProps<{ adminUrl: string }>()
const { t } = useI18n()

const links = computed(() => [
  { label: t('home.ramadan', { year: RAMADAN_NEXT_YEAR }), href: '/ramadan', icon: 'i-lucide-moon-star' },
  { label: t('nav.about'), href: '/about', icon: 'i-lucide-info' },
  { label: t('home.give'), href: '/give', icon: 'i-lucide-heart' },
  { label: t('home.my'), href: '/my', icon: 'i-lucide-heart-handshake' }
])
const menu = computed(() => [
  links.value.map(l => ({ label: l.label, icon: l.icon, to: l.href, external: true })),
  [{ label: t('home.manage'), icon: 'i-lucide-layout-dashboard', to: props.adminUrl, external: true }]
])
</script>

<template>
  <nav :aria-label="t('nav.label')" class="hidden items-center gap-1 lg:flex">
    <a v-for="l in links" :key="l.href" :href="l.href" class="rounded-lg px-3 py-2 text-sm font-medium text-white/80 no-underline transition-colors hover:bg-white/10 hover:text-white">{{ l.label }}</a>
    <UButton :to="adminUrl" external variant="ghost" color="neutral" class="ms-2 rounded-full border border-white/30 px-5 py-2 text-sm font-medium text-white no-underline transition-colors hover:bg-white/10 hover:no-underline" icon="i-lucide-layout-dashboard" :label="t('home.manage')" />
  </nav>
  <UDropdownMenu :items="menu" :content="{ align: 'end' }" :ui="{ item: 'min-h-11 items-center' }">
    <UButton variant="ghost" color="neutral" icon="i-lucide-menu" size="lg" class="text-white hover:bg-white/10 lg:hidden" :aria-label="t('nav.menu')" />
  </UDropdownMenu>
</template>
