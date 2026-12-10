<script setup lang="ts">
// Onboarding, continued on the draft site: the campaign setup wizard for the
// site's first campaign, ending in publishing the site. Where the champion is
// in the wizard is saved on the site, so setup can be resumed.
import { ptParseSetupStep, type PtCampaign, type PtSetupStep } from '../../utils/pt-campaign-ui'

definePageMeta({ middleware: 'auth' })

const { data: site, refresh: refreshSite, can } = usePtSite()
const toast = usePtToast()
const route = useRoute()
const slug = computed(() => String(route.params.orgSlug))
const campaign = computed(() => (site.value?.currentCampaign ?? null) as PtCampaign | null)

const step = ref<PtSetupStep>('start')
const stop = ref<string | null>(null)
const restored = ref(false)
watch(site, (s) => {
  if (!s || restored.value) return
  const saved = ptParseSetupStep(s.site.onboarding?.step)
  if (saved) {
    step.value = saved.step
    stop.value = saved.stop
  }
  if (step.value === 'start' && s.currentCampaign) step.value = 'landing'
  restored.value = true
}, { immediate: true })
watch([step, stop], ([next, at]) => {
  if (!restored.value) return
  $fetch('/api/pt/site', { method: 'PATCH', body: { onboarding: { step: next === 'landing' && at ? `landing:${at}` : next } } }).catch(() => {})
})

const steps = ref<{ refreshChecklist: () => Promise<void> | undefined } | null>(null)
const publishing = ref(false)
async function publish() {
  publishing.value = true
  try {
    await $fetch('/api/pt/site/status', { method: 'POST', body: { action: 'publish' } })
    toast.ok('Your site is live', site.value?.url)
    await refreshSite()
    await navigateTo(`/@${slug.value}/site`)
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
    v-if="restored"
    ref="steps"
    v-model:step="step"
    v-model:stop="stop"
    :campaign="campaign"
    :reload="refreshSite"
    onboarding
    publish-label="Publish site"
    :may-publish="can('pt.site.manage')"
    :publishing="publishing"
    @publish="publish"
  >
    <template #header>
      <div class="flex items-center justify-between">
        <h1 class="text-2xl font-semibold">
          Set up {{ site?.org.name }}
        </h1>
        <UBadge
          :label="PT_LABELS.siteStatus[site?.site.status ?? 'draft']"
          :color="ptStatusColor(site?.site.status ?? 'draft')"
          variant="subtle"
        />
      </div>
    </template>
  </PtCampaignSetupSteps>
</template>
