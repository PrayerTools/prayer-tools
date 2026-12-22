<script setup lang="ts">
// Operators approve directory listings, hide sites until they are updated, and can unlist them.
definePageMeta({ layout: 'admin', middleware: ['auth', 'admin'] })

const { data, refresh } = useFetch<{ entries: PtDirectoryRow[] }>('/api/pt/admin/directory', { key: 'pt-admin-directory' })
const toast = usePtToast()

const STATUS_ORDER = ['active', 'upcoming', 'ended']
const rank = (e: PtDirectoryRow) => e.campaign ? STATUS_ORDER.indexOf(e.campaign.status) : STATUS_ORDER.length
const sorted = computed(() => [...data.value?.entries ?? []].sort((a, b) => rank(a) - rank(b)))
const waiting = computed(() => sorted.value.filter(e => e.ready))
const others = computed(() => sorted.value.filter(e => !e.ready))
const othersOpen = ref(false)

async function set(e: PtDirectoryRow, status: PtDirectoryAction) {
  try {
    await $fetch(`/api/pt/admin/directory/${e.org_id}`, { method: 'POST', body: { status } })
    await refresh()
  } catch (err) {
    toast.fail(err)
  }
}
</script>

<template>
  <div class="space-y-4">
    <h1 class="text-2xl font-semibold">
      Directory
    </h1>
    <USkeleton
      v-if="!data"
      class="h-40 w-full"
    />
    <template v-else>
      <UCard>
        <template #header>
          <div class="flex items-center gap-2">
            <h2 class="font-semibold">
              Campaigns to review
            </h2>
            <InfoTip>
              <p>Sites waiting for approval whose campaign has published prayer content and is either upcoming, or active with at least one person signed up. All the rest are under Other listings.</p>
              <p>“Hide until updated” keeps a site unlisted and off this list until its team changes the site, a campaign or its prayer content. “Unlist” keeps it off until the team asks to be listed again.</p>
            </InfoTip>
            <UBadge
              :label="String(waiting.length)"
              color="neutral"
              variant="subtle"
            />
          </div>
        </template>
        <p
          v-if="!waiting.length"
          class="text-sm text-(--ui-text-muted)"
        >
          Nothing to review.
        </p>
        <ul
          v-else
          class="divide-y divide-(--ui-border)"
        >
          <PtDirectoryEntry
            v-for="e in waiting"
            :key="e.org_id"
            :entry="e"
            @set="set(e, $event)"
          />
        </ul>
      </UCard>
      <UCollapsible
        v-if="others.length"
        v-model:open="othersOpen"
      >
        <UButton
          :icon="othersOpen ? 'i-lucide-chevron-down' : 'i-lucide-chevron-right'"
          :label="`Other listings (${others.length})`"
          color="neutral"
          variant="ghost"
        />
        <template #content>
          <UCard class="mt-2">
            <ul class="divide-y divide-(--ui-border)">
              <PtDirectoryEntry
                v-for="e in others"
                :key="e.org_id"
                :entry="e"
                show-listing
                @set="set(e, $event)"
              />
            </ul>
          </UCard>
        </template>
      </UCollapsible>
    </template>
  </div>
</template>
