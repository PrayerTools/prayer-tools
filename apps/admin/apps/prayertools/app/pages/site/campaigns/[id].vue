<script setup lang="ts">
// One campaign: its numbers, setup answers, address, place and people group,
// end-of-campaign message and its own text in welcome and reminder emails.
// Opening it makes it the campaign the other campaign pages edit.
import type { PtCampaign } from '../../../utils/pt-campaign-ui'

definePageMeta({ middleware: 'auth' })

const route = useRoute()
const id = computed(() => String(route.params.id))
const { data: site, can } = usePtSite()
const toast = usePtToast()
const { select } = usePtCampaign()
watch(id, v => select(v), { immediate: true })
const { data, refresh } = useFetch<{ campaign: PtCampaign & { entries: number | null, contentEntries: number, usesPlaceWording: boolean, usesPeopleGroup: boolean }, libraries: { siteLibraryId: string, title: string, entryCount: number }[] }>(() => `/api/pt/campaigns/${id.value}`, { key: computed(() => `pt-campaign-${id.value}`) })

const { draft, fillFrom, toBody } = usePtCampaignDraft()
const slugField = ref('')
// The form starts from the saved campaign when it opens and after it is saved;
// other refreshes (the thank-you message, ending it) keep unsaved edits.
function loadForm() {
  const c = data.value?.campaign
  if (!c) return
  fillFrom(c)
  slugField.value = c.slug
}
watch(() => data.value?.campaign.id, loadForm, { immediate: true })

const campaignUrl = computed(() => site.value ? `${site.value.url}/${data.value?.campaign.slug}` : '')
const serving = computed(() => !!data.value && site.value?.currentCampaign?.id === data.value.campaign.id)
const goalText = computed(() => data.value ? ptGoalText(data.value.campaign.progress) : null)
const contentShort = computed(() => {
  const c = data.value?.campaign
  return !!c?.entries && c.contentEntries < c.entries
})
const answersChanged = computed(() => {
  const c = data.value?.campaign
  if (!c) return false
  return (['start_mode', 'end_mode', 'goal', 'cadence'] as const).some(k => draft.value.setup[k] !== c[k])
})

const saving = ref(false)
async function save() {
  saving.value = true
  try {
    await $fetch(`/api/pt/campaigns/${id.value}`, {
      method: 'PATCH',
      body: { ...toBody(), slug: slugField.value }
    })
    await refresh()
    loadForm()
    toast.ok('Campaign saved')
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}

// "Save as template" keeps this campaign in the champion's personal library,
// as a new template or over one they own or edit.
const saveTemplate = reactive({ open: false, name: '', replaceId: undefined as string | undefined, saving: false })
const { data: myTemplates, refresh: refreshTemplates } = useFetch<{ templates: { id: string, name: string, role: string }[] }>('/api/pt/campaign-templates', { key: 'pt-campaign-template-replace', immediate: false, server: false })
const replaceItems = computed(() => (myTemplates.value?.templates ?? []).filter(t => t.role !== 'viewer').map(t => ({ value: t.id, label: t.name })))
function openSaveTemplate() {
  Object.assign(saveTemplate, { open: true, name: data.value?.campaign.name ?? '', replaceId: undefined })
  refreshTemplates()
}
async function saveAsTemplate() {
  saveTemplate.saving = true
  try {
    const body = saveTemplate.replaceId ? { replace_id: saveTemplate.replaceId } : { name: saveTemplate.name }
    await $fetch(`/api/pt/campaigns/${id.value}/save-template`, { method: 'POST', body })
    saveTemplate.open = false
    toast.ok('Saved to your library', 'New campaigns on any of your sites can start from it.')
  } catch (err) {
    toast.fail(err)
  } finally {
    saveTemplate.saving = false
  }
}

const confirmDelete = ref(false)
async function remove() {
  try {
    await $fetch(`/api/pt/campaigns/${id.value}`, { method: 'DELETE' })
    await navigateTo('/site/campaigns')
  } catch (err) {
    toast.fail(err, 'Could not delete')
  }
}
</script>

<template>
  <div
    v-if="data && site"
    class="max-w-4xl mx-auto space-y-6"
  >
    <header class="theme-page-header rounded-lg flex flex-wrap items-start justify-between gap-4">
      <div class="min-w-0">
        <UButton
          to="/site/campaigns"
          icon="i-lucide-arrow-left"
          variant="link"
          color="neutral"
          label="Campaigns"
          class="px-0"
        />
        <div class="flex items-center gap-2 flex-wrap">
          <h1 class="text-2xl font-bold">
            {{ data.campaign.name }}
          </h1>
          <UBadge
            v-if="!data.campaign.published_at"
            label="Draft"
            color="neutral"
            variant="subtle"
          />
          <UBadge
            v-else
            :label="PT_LABELS.campaignStatus[data.campaign.status]"
            :color="ptStatusColor(data.campaign.status)"
            variant="subtle"
          />
          <UBadge
            v-if="serving"
            color="primary"
            variant="outline"
            label="On the site now"
          />
          <UBadge
            v-if="data.campaign.kind === 'side'"
            color="neutral"
            variant="outline"
            label="Side campaign"
          />
        </div>
        <p class="text-sm text-muted">
          {{ ptCampaignDates(data.campaign) }}
        </p>
        <p class="text-xs text-muted mt-1">
          {{ ptAnswersLine(data.campaign) }}
        </p>
      </div>
      <div class="flex items-center gap-2 flex-wrap">
        <UButton
          to="/site/landing"
          variant="outline"
          color="neutral"
          icon="i-lucide-panels-top-left"
          label="Landing page"
        />
        <UButton
          :to="campaignUrl"
          target="_blank"
          variant="outline"
          color="neutral"
          icon="i-lucide-external-link"
          label="View on the site"
        />
        <UButton
          :to="`${campaignUrl}/stats`"
          target="_blank"
          variant="ghost"
          color="neutral"
          icon="i-lucide-chart-line"
          label="Public results"
        />
        <UButton
          v-if="can('pt.campaigns.write')"
          variant="ghost"
          color="neutral"
          icon="i-lucide-bookmark-plus"
          label="Save as template"
          @click="openSaveTemplate"
        />
      </div>
    </header>

    <UAlert
      v-if="!data.campaign.published_at"
      icon="i-lucide-list-checks"
      color="neutral"
      variant="subtle"
      title="This campaign is a draft"
      description="It is not on your site yet. Add its prayer content and landing page, then publish it."
      :actions="can('pt.campaigns.write') ? [{ label: 'Continue setup', to: `/site/campaigns/setup/${id}`, trailingIcon: 'i-lucide-arrow-right' }] : []"
    />

    <div class="grid gap-4 md:grid-cols-3">
      <UCard>
        <div class="space-y-1">
          <p class="text-sm text-muted">
            People signed up
          </p>
          <p class="text-3xl font-bold">
            {{ data.campaign.progress.people.toLocaleString() }}
          </p>
          <p class="text-xs text-muted">
            {{ ptPlural(data.campaign.commitments, 'prayer time', 'prayer times') }}
          </p>
        </div>
      </UCard>
      <UCard>
        <div class="space-y-2">
          <p class="text-sm text-muted">
            {{ PT_LABELS.goal[data.campaign.goal] }}
          </p>
          <template v-if="data.campaign.progress.percent !== null">
            <p class="text-3xl font-bold">
              {{ data.campaign.progress.percent }}%
            </p>
            <UProgress
              :model-value="Math.min(100, data.campaign.progress.percent)"
              size="sm"
            />
          </template>
          <p
            v-if="goalText"
            class="text-xs text-muted"
          >
            {{ goalText }}
          </p>
          <p
            v-else
            class="text-xs text-muted"
          >
            No target set.
          </p>
        </div>
      </UCard>
      <UCard>
        <div class="space-y-1">
          <p class="text-sm text-muted">
            Prayer content
          </p>
          <p class="text-3xl font-bold">
            {{ data.campaign.contentEntries }}
          </p>
          <p class="text-xs text-muted">
            {{ data.campaign.entries ? `of ${data.campaign.entries} ${ptUnit(data.campaign.cadence)}s` : 'entries' }}
          </p>
          <UButton
            :to="{ path: '/site/content', query: { campaign: id } }"
            size="xs"
            variant="link"
            icon="i-lucide-book-open"
            label="Edit content"
            class="px-0"
          />
        </div>
      </UCard>
    </div>

    <UAlert
      v-if="data.campaign.kind === 'side'"
      color="neutral"
      variant="subtle"
      icon="i-lucide-split"
      title="Runs alongside your main campaign"
      :description="`It has its own address and landing page, ${campaignUrl.replace(/^https?:\/\//, '')}. While it is upcoming or running, your home page links to it.`"
    />

    <UAlert
      v-if="contentShort"
      color="warning"
      variant="subtle"
      icon="i-lucide-triangle-alert"
      title="Some days have no prayer content yet"
      :description="`The campaign has ${data.campaign.entries} ${ptUnit(data.campaign.cadence)}s and ${data.campaign.contentEntries} content entries.`"
      :actions="[{ label: 'Add content', to: { path: '/site/content', query: { campaign: id } }, trailingIcon: 'i-lucide-arrow-right' }]"
    />

    <UCard>
      <template #header>
        <h2 class="font-semibold">
          Setup
        </h2>
      </template>
      <div class="space-y-6">
        <UAlert
          v-if="!can('pt.campaigns.write')"
          color="neutral"
          variant="subtle"
          icon="i-lucide-lock"
          title="Only owners and editors can change the campaign."
        />
        <UAlert
          v-if="data.campaign.progress.people > 0 && answersChanged"
          color="warning"
          variant="subtle"
          icon="i-lucide-triangle-alert"
          title="This affects people who already signed up"
          :description="`${data.campaign.progress.people.toLocaleString()} ${data.campaign.progress.people === 1 ? 'person has' : 'people have'} signed up. Changing how the campaign starts, ends or counts changes which prayer content they see, what their reminders ask and how progress is shown.`"
        />
        <PtCampaignFields
          v-model="draft"
          :dated="data.campaign.kind === 'side'"
          :with-place-wording="data.campaign.usesPlaceWording"
          :with-people-group="data.campaign.usesPeopleGroup"
          :languages="site.site.languages"
          :disabled="!can('pt.campaigns.write')"
        >
          <template #after-name>
            <UFormField
              label="Address"
              :help="`${site.url.replace(/^https?:\/\//, '')}/${slugField}`"
              class="py-6"
            >
              <UInput
                v-model="slugField"
                class="w-full sm:w-80 font-mono"
              />
            </UFormField>
          </template>
        </PtCampaignFields>
      </div>
      <template
        v-if="can('pt.campaigns.write')"
        #footer
      >
        <div class="flex flex-wrap items-center justify-between gap-2">
          <div class="flex gap-2">
            <UButton
              v-if="data.campaign.commitments === 0"
              color="error"
              variant="ghost"
              icon="i-lucide-trash-2"
              label="Delete"
              @click="confirmDelete = true"
            />
          </div>
          <UButton
            icon="i-lucide-check"
            label="Save"
            :loading="saving"
            @click="save"
          />
        </div>
      </template>
    </UCard>

    <UCard>
      <template #header>
        <div class="flex items-center gap-2">
          <UIcon
            name="i-lucide-mail"
            class="size-5 text-primary"
          />
          <h2 class="font-semibold">
            Thank-you message
          </h2>
        </div>
      </template>
      <PtCampaignThankYou
        :key="data.campaign.id"
        :campaign-id="data.campaign.id"
        :end-message="data.campaign.end_message"
        :cta="data.campaign.cta"
        :side="data.campaign.kind === 'side'"
        :template-key="data.campaign.template_key"
        :languages="site.site.languages"
        :default-language="site.site.default_language"
        @saved="refresh"
      />
    </UCard>

    <PtCampaignEmailText
      :key="data.campaign.id"
      :campaign-id="data.campaign.id"
      :email-text="data.campaign.email_text"
      :languages="site.site.languages"
      :default-language="site.site.default_language"
      @saved="refresh"
    />

    <UModal
      v-model:open="confirmDelete"
      title="Delete this campaign?"
      description="Nobody has signed up for it yet. Its setup and thank-you message are deleted too."
    >
      <template #footer>
        <div class="flex justify-end gap-2 w-full">
          <UButton
            label="Cancel"
            color="neutral"
            variant="ghost"
            @click="confirmDelete = false"
          />
          <UButton
            label="Delete campaign"
            color="error"
            @click="remove"
          />
        </div>
      </template>
    </UModal>

    <UModal
      v-model:open="saveTemplate.open"
      title="Save as template"
    >
      <template #body>
        <div class="space-y-4">
          <UFormField v-if="!saveTemplate.replaceId">
            <template #label>
              Template name <InfoTip text="Keeps this campaign's answers, landing page, hero image, end-of-campaign message, call to action, email text and libraries in your library. New campaigns on any of your sites can start from it." />
            </template>
            <UInput
              v-model="saveTemplate.name"
              :maxlength="120"
              class="w-full"
            />
          </UFormField>
          <UFormField
            v-if="replaceItems.length"
            label="Or replace a template"
          >
            <div class="flex gap-2">
              <USelect
                v-model="saveTemplate.replaceId"
                :items="replaceItems"
                placeholder="Choose a template"
                class="flex-1"
              />
              <UButton
                v-if="saveTemplate.replaceId"
                icon="i-lucide-x"
                color="neutral"
                variant="ghost"
                aria-label="Save a new template instead"
                @click="saveTemplate.replaceId = undefined"
              />
            </div>
          </UFormField>
        </div>
      </template>
      <template #footer>
        <div class="flex justify-end gap-2 w-full">
          <UButton
            label="Cancel"
            color="neutral"
            variant="ghost"
            @click="saveTemplate.open = false"
          />
          <UButton
            :label="saveTemplate.replaceId ? 'Replace template' : 'Save template'"
            :loading="saveTemplate.saving"
            :disabled="!saveTemplate.replaceId && saveTemplate.name.trim().length < 2"
            @click="saveAsTemplate"
          />
        </div>
      </template>
    </UModal>
  </div>
</template>
