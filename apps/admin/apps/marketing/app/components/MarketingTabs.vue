<script setup lang="ts">
// Tabs of the site email section: the email list and saved lists, plus pages the host adds
// through app config `marketing.tabs: [{ label, to, icon?, permission? }]`
// (paths without the site prefix; a tab with a permission shows only to those
// who hold it).
import { useActiveOrg } from '#tenant'

const appConfig = useAppConfig() as { marketing?: { tabs?: { label: string, to: string, icon?: string, permission?: string }[] } }
const route = useRoute()
const { slug } = useActiveOrg()
const { hasPermission } = usePermissions()

const links = computed(() => [
  { label: 'Emails', to: '/marketing', icon: 'i-lucide-mails' },
  { label: 'Lists', to: '/marketing/lists', icon: 'i-lucide-list-filter' },
  ...(appConfig.marketing?.tabs ?? []).filter(t => !t.permission || hasPermission(t.permission))
].map((t) => {
  const path = slug.value ? `/@${slug.value}${t.to}` : t.to
  return { label: t.label, icon: t.icon, to: path, active: route.path === path }
}))
</script>

<template>
  <UNavigationMenu
    :items="links"
    highlight
    class="border-b border-(--ui-border)"
  />
</template>
