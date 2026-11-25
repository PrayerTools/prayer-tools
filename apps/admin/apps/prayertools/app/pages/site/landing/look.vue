<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { id, campaigns, status } = usePtCampaign()
</script>

<template>
  <div class="max-w-[96rem] mx-auto space-y-6">
    <PtLandingTabs />
    <UEmpty
      v-if="status !== 'pending' && !campaigns.length"
      icon="i-lucide-calendar-plus"
      title="No campaign yet"
      description="Each campaign has its own link preview. Create a campaign first."
      :actions="[{ label: 'New campaign', icon: 'i-lucide-plus', to: '/site/campaigns/new' }]"
    />
    <PtLookEditor
      v-else-if="id"
      :key="id"
      :campaign-id="id"
    >
      <template #heading>
        <div class="flex flex-wrap items-center gap-3">
          <h1 class="text-2xl font-semibold">
            Look and sharing
            <InfoTip text="Your site's color and logo, shared by all campaigns, and how each campaign shows in search results and shared links." />
          </h1>
          <PtCampaignSwitcher />
        </div>
      </template>
    </PtLookEditor>
  </div>
</template>
