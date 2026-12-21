<script setup lang="ts">
// Shown to host admins on the staff org's contact pages (registered in the
// pt-crm-panels plugin): the sites whose team the contact's account is on,
// with their role and each site's campaigns.
interface ContactSite { id: string, slug: string, name: string, status: string, roles: string[], campaigns: string[] }

const props = defineProps<{ recordId: string, recordType?: string }>()

const route = useRoute()
const { isHostAdmin } = usePermissions()
const allowed = computed(() => route.params.orgSlug === 'staff' && isHostAdmin.value)
const { data } = useAsyncData<{ sites: ContactSite[] } | null>(
  () => `pt-contact-sites-${props.recordId}`,
  () => allowed.value ? $fetch(`/api/pt/admin/contacts/${props.recordId}/sites`) : Promise.resolve(null),
  { watch: [allowed, () => props.recordId] }
)

function roleOf(s: ContactSite): string {
  const key = PT_ROLE_KEYS.find(r => s.roles.includes(r)) ?? s.roles[0] ?? 'member'
  return PT_LABELS.role[key] ?? key
}
</script>

<template>
  <section
    v-if="data?.sites.length"
    class="space-y-2"
  >
    <h2 class="px-1 text-xs font-semibold uppercase tracking-wide text-(--ui-text-muted)">
      Sites
    </h2>
    <div class="border border-(--ui-border) rounded-lg divide-y divide-(--ui-border) bg-(--ui-bg)">
      <div
        v-for="s in data.sites"
        :key="s.id"
        class="px-4 py-3 space-y-1"
      >
        <div class="flex items-center gap-2 min-w-0">
          <NuxtLink
            :to="`/@${s.slug}/site`"
            class="font-medium text-sm truncate flex-1 text-(--ui-text-highlighted)"
          >
            {{ s.name }}
          </NuxtLink>
          <UBadge
            :label="PT_LABELS.siteStatus[s.status] ?? s.status"
            :color="ptStatusColor(s.status)"
            size="sm"
            variant="subtle"
          />
        </div>
        <p class="text-xs text-(--ui-text-muted)">
          {{ roleOf(s) }}<span v-if="s.campaigns.length"> · {{ s.campaigns.join(', ') }}</span><span v-else> · no campaigns yet</span>
        </p>
      </div>
    </div>
  </section>
</template>
