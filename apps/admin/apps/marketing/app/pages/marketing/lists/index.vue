<script setup lang="ts">
import type { ListGroup } from '../../../../lib/types'
import { marketingDescribeList, marketingErrorMessage, type MarketingConditionDef, type MarketingPurpose } from '../../../utils/marketing-ui'

definePageMeta({ middleware: 'auth' })
useHead({ title: 'Lists' })

interface SavedList { key: string, id: string, name: string, purpose: string, rules: ListGroup, count: number }

const lists = ref<SavedList[]>([])
const defs = ref<MarketingConditionDef[]>([])
const purposes = ref<MarketingPurpose[]>([])
const canSend = ref(false)
const loading = ref(true)
const error = ref('')

onMounted(async () => {
  try {
    const [counts, conditions, meta] = await Promise.all([
      $fetch<{ lists: SavedList[] }>('/api/marketing/audiences', { method: 'POST', body: {} }),
      $fetch<{ conditions: MarketingConditionDef[], purposes: MarketingPurpose[] }>('/api/marketing/conditions'),
      $fetch<{ canSend: boolean }>('/api/marketing/meta')
    ])
    lists.value = counts.lists
    defs.value = conditions.conditions
    purposes.value = conditions.purposes
    canSend.value = meta.canSend
  } catch (err) {
    error.value = marketingErrorMessage(err)
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div class="max-w-5xl mx-auto p-4 sm:p-6 space-y-6">
    <MarketingTabs />
    <div class="flex flex-wrap items-center justify-between gap-3">
      <h1 class="text-2xl font-semibold">
        Lists <InfoTip text="A list picks people by rules, like who prayed this Ramadan or who has the tag 'volunteer'. Its count is always current: an email uses the rules as they are when it starts sending." />
      </h1>
      <UButton
        v-if="canSend"
        label="New list"
        icon="i-lucide-plus"
        to="/marketing/lists/new"
      />
    </div>

    <UAlert
      v-if="error"
      color="error"
      variant="soft"
      :description="error"
    />

    <div
      v-if="loading"
      class="space-y-2"
    >
      <USkeleton
        v-for="i in 3"
        :key="i"
        class="h-16 w-full"
      />
    </div>

    <UEmpty
      v-else-if="!lists.length"
      icon="i-lucide-list-filter"
      title="No lists yet"
      description="Build one here, or from an email's audience with Build a list."
    />

    <ul
      v-else
      class="divide-y divide-(--ui-border) rounded-lg border border-(--ui-border)"
    >
      <li
        v-for="l in lists"
        :key="l.id"
      >
        <NuxtLink
          :to="`/marketing/lists/${l.id}`"
          class="flex flex-wrap items-center gap-3 p-4 hover:bg-(--ui-bg-elevated)"
        >
          <div class="min-w-0 flex-1">
            <p class="font-medium truncate">
              {{ l.name }}
            </p>
            <p class="text-xs text-(--ui-text-muted)">
              {{ marketingDescribeList({ purpose: l.purpose, rules: l.rules }, defs, purposes) }}
            </p>
          </div>
          <span class="text-sm tabular-nums text-(--ui-text-muted)">
            {{ l.count.toLocaleString() }} {{ l.count === 1 ? 'person' : 'people' }}
          </span>
        </NuxtLink>
      </li>
    </ul>
  </div>
</template>
