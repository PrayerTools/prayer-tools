<script setup lang="ts">
// The setup wizard for one campaign: its landing page from the top down, its
// prayer content, About page and link previews, then the checklist, a preview
// and Publish (for a draft). The stage and the landing page's open question are
// in the address, so a reload comes back to them.
import { ptParseSetupStep, type PtCampaign, type PtSetupStep } from '../../../../utils/pt-campaign-ui'

definePageMeta({ middleware: 'auth' })

const route = useRoute()
const router = useRouter()
const id = computed(() => String(route.params.id))
const { data: site, can, slug } = usePtSite()
const toast = usePtToast()
const { select } = usePtCampaign()
watch(id, v => select(v), { immediate: true })
const { data, refresh } = useFetch<{ campaign: PtCampaign }>(() => `/api/pt/campaigns/${id.value}`, { key: computed(() => `pt-campaign-${id.value}`) })
const campaign = computed(() => data.value?.campaign ?? null)

const position = ptParseSetupStep(typeof route.query.step === 'string' ? route.query.step : null)
const step = ref<PtSetupStep>(!position || position.step === 'start' ? 'landing' : position.step)
const stop = ref<string | null>(typeof route.query.stop === 'string' ? route.query.stop : position?.stop ?? null)
watch([step, stop], ([s, at]) => {
  router.replace({ query: { ...route.query, step: s, stop: s === 'landing' && at ? at : undefined } })
})

const steps = ref<{ refreshChecklist: () => Promise<void> | undefined } | null>(null)
const publishing = ref(false)
async function publish() {
  publishing.value = true
  try {
    await $fetch(`/api/pt/campaigns/${id.value}/publish`, { method: 'POST' })
    await Promise.all([refresh(), refreshNuxtData(ptCampaignsKey(slug.value))])
    toast.ok('Campaign published')
    await navigateTo(`/site/campaigns/${id.value}`)
  } catch (err) {
    toast.fail(err, 'Could not publish')
    await steps.value?.refreshChecklist()
  } finally {
    publishing.value = false
  }
}
</script>

<template>
  <PtCampaignSetupSteps
    v-if="campaign && site"
    ref="steps"
    v-model:step="step"
    v-model:stop="stop"
    :campaign="campaign"
    :reload="refresh"
    publish-label="Publish campaign"
    :may-publish="!campaign.published_at && can('pt.campaigns.write')"
    :publishing="publishing"
    checklist-title="Before you publish"
    @publish="publish"
  >
    <template #header>
      <UButton
        to="/site/campaigns"
        icon="i-lucide-arrow-left"
        variant="link"
        color="neutral"
        label="Campaigns"
        class="px-0"
      />
      <div class="flex items-center justify-between gap-3 flex-wrap">
        <h1 class="text-2xl font-semibold">
          Set up {{ campaign.name }}
        </h1>
        <UBadge
          :label="campaign.published_at ? 'Published' : 'Draft'"
          :color="campaign.published_at ? 'success' : 'neutral'"
          variant="subtle"
        />
      </div>
    </template>
  </PtCampaignSetupSteps>
</template>
