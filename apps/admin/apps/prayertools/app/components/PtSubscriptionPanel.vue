<script setup lang="ts">
// Shown on CRM contact pages (registered in the pt-crm-panels plugin): the
// contact's subscription on this site, prayer times, activity, prayer totals
// and check-ins. Renders nothing outside a site, without pt.intercessors.read, or
// for a contact with no subscription; one that only has a "notify me" request
// still to confirm gets the button that sends its confirmation again.
import { languageFlag } from '@prayertools/shared/languages'

const props = defineProps<{ recordId: string, recordType?: string }>()

const { data: site, can, slug } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()
const allowed = computed(() => !!site.value && can('pt.intercessors.read'))
const { data, refresh } = useAsyncData<Record<string, any> | null>(
  () => `pt-contact-subscription-${props.recordId}`,
  () => allowed.value ? $fetch(`/api/pt/contacts/${props.recordId}/subscription`) : Promise.resolve(null),
  { watch: [allowed, () => props.recordId] }
)
const { data: campaigns, execute: loadCampaigns } = usePtCampaignList({ immediate: false })
const subId = computed(() => data.value?.subscription?.id as string | undefined)
// Someone who unsubscribed themselves: the team emails a restart link instead of changing the status.
const byPerson = computed(() => data.value?.subscription?.status === 'unsubscribed' && data.value.subscription.unsubscribed_by !== 'staff')
const statusItems = computed(() => Object.entries(PT_LABELS.subscriptionStatus)
  .filter(([value]) => !byPerson.value || value === 'unsubscribed')
  .map(([value, label]) => ({ value, label })))
const canRestart = computed(() => byPerson.value && !!data.value?.subscription?.verified_at)
// The subscription, or a "notify me" request, still waits for the contact's address to confirm.
const unconfirmed = computed(() => {
  const sub = data.value?.subscription
  return (!!sub && !sub.verified_at && sub.email && !sub.app_synced_at) || Number(data.value?.notifyUnconfirmed) > 0
})

async function patch(body: Record<string, unknown>, message = 'Saved') {
  try {
    await $fetch(`/api/pt/intercessors/${subId.value}`, { method: 'PATCH', body })
    await refresh()
    toast.ok(message)
  } catch (err) {
    toast.fail(err)
  }
}

// Personal-start campaigns: "Day 7 of 30 · last moved Oct 21".
function progress(c: Record<string, any>): string | null {
  if (c.start_mode !== 'join') return null
  const done = Number(c.entries_done)
  const day = c.entries && done >= c.entries ? `Finished all ${c.entries} entries` : `${ptUnitTitle(c.cadence)} ${done + 1}${c.entries ? ` of ${c.entries}` : ''}`
  return c.advanced_on ? `${day} · last moved ${ptFormatDate(c.advanced_on)}` : day
}

function describe(c: Record<string, any>): string {
  const when = c.kind === 'dates'
    ? `${c.dates.length} date${c.dates.length === 1 ? '' : 's'}`
    : c.frequency === 'daily'
      ? c.only_day ? ptFormatDate(c.only_day) : 'Every day'
      : c.frequency === 'monthly' ? PT_LABELS.monthDay[ptMonthDayKey(c)] : `Every ${c.days_of_week.map((d: number) => PT_LABELS.weekday[d]).join(', ')}`
  return `${when} at ${c.time} (${c.timezone})${c.duration_min ? ` · ${c.duration_min} min` : ''}`
}

const add = reactive({ open: false, campaignId: '', frequency: 'daily', days: [] as string[], monthDay: 'd1', time: '07:00', duration: 15 })
// Monthly campaigns take monthly prayer times only.
const addMonthly = computed(() => campaigns.value?.campaigns.find(c => c.id === add.campaignId)?.cadence === 'monthly')
watch(addMonthly, (monthly) => {
  add.frequency = monthly ? 'monthly' : 'daily'
})
const monthDayItems = Object.entries(PT_LABELS.monthDay).map(([value, label]) => ({ value, label }))
async function openAdd() {
  if (!campaigns.value) await loadCampaigns()
  add.campaignId = campaigns.value?.campaigns[0]?.id ?? ''
  add.open = true
}
async function addCommitment() {
  try {
    await $fetch(`/api/pt/intercessors/${subId.value}/commitments`, {
      method: 'POST',
      body: {
        campaignId: add.campaignId,
        frequency: add.frequency,
        days_of_week: add.frequency === 'monthly' ? (add.monthDay.startsWith('w') ? [Number(add.monthDay.slice(1))] : []) : add.days.map(Number),
        day_of_month: add.frequency === 'monthly' && add.monthDay.startsWith('d') ? Number(add.monthDay.slice(1)) : null,
        time: add.time,
        duration_min: add.duration
      }
    })
    add.open = false
    await refresh()
  } catch (err) {
    toast.fail(err)
  }
}
async function togglePause(c: Record<string, any>) {
  await $fetch(`/api/pt/intercessors/${subId.value}/commitments/${c.id}`, { method: 'PATCH', body: { paused: !c.paused } }).catch(err => toast.fail(err))
  await refresh()
}
async function removeCommitment(c: Record<string, any>) {
  await $fetch(`/api/pt/intercessors/${subId.value}/commitments/${c.id}`, { method: 'DELETE' }).catch(err => toast.fail(err))
  await refresh()
}
async function sendSignInLink() {
  try {
    await $fetch(`/api/pt/intercessors/${subId.value}/sign-in-link`, { method: 'POST' })
    toast.ok('Sign-in link sent')
  } catch (err) {
    toast.fail(err)
  }
}
async function sendConfirmation() {
  try {
    const res = await $fetch<{ to: string }>(`/api/pt/contacts/${props.recordId}/confirmation`, { method: 'POST' })
    toast.ok('Confirmation sent', `To ${res.to}`)
  } catch (err) {
    toast.fail(err, 'Could not send')
  }
}
async function sendRestartLink() {
  try {
    await $fetch(`/api/pt/intercessors/${subId.value}/restart-link`, { method: 'POST' })
    await refresh()
    toast.ok('Restart link sent')
  } catch (err) {
    toast.fail(err, 'Could not send')
  }
}
async function sendCheckin() {
  try {
    await $fetch(`/api/pt/intercessors/${subId.value}/checkin`, { method: 'POST' })
    toast.ok('Check-in email queued')
  } catch (err) {
    toast.fail(err)
  }
}
const confirmDelete = ref(false)
async function remove() {
  await $fetch(`/api/pt/intercessors/${subId.value}`, { method: 'DELETE' })
  await navigateTo(`/@${slug.value}/crm/contacts`)
}
</script>

<template>
  <section
    v-if="data?.subscription && site"
    class="space-y-2"
  >
    <div class="flex items-center gap-2 px-1">
      <h2 class="text-xs font-semibold uppercase tracking-wide text-(--ui-text-muted)">
        Prayer
      </h2>
      <UBadge
        :label="PT_LABELS.subscriptionStatus[data.subscription.status]"
        :color="ptStatusColor(data.subscription.status)"
        size="sm"
        variant="subtle"
      />
      <UBadge
        v-if="!data.subscription.verified_at"
        size="sm"
        color="warning"
        variant="soft"
        label="Email not confirmed"
      />
    </div>

    <div class="border border-(--ui-border) rounded-lg divide-y divide-(--ui-border) bg-(--ui-bg)">
      <div class="px-4 py-3 space-y-3">
        <p class="text-sm text-(--ui-text-muted)">
          Signed up {{ ptFormatDate(data.subscription.created_at) }}
          · {{ data.subscription.email ? 'emails on' : 'emails off' }}<span v-if="data.subscription.app_synced_at"> · uses the app</span>
          <span v-if="data.subscription.last_activity_at"> · last prayed {{ ptFormatDate(data.subscription.last_activity_at) }}</span>
          <span v-if="data.subscription.referred_by"> · joined through a share link</span>
        </p>
        <div class="flex flex-wrap gap-3">
          <UFormField
            label="Status"
            :help="byPerson ? 'They unsubscribed themselves.' : undefined"
          >
            <div class="flex items-center gap-2">
              <USelect
                :model-value="data.subscription.status"
                :items="statusItems"
                :disabled="!can('pt.intercessors.write') || byPerson"
                class="w-44"
                @update:model-value="(v) => patch({ status: v })"
              />
              <UButton
                v-if="canRestart && can('pt.intercessors.write')"
                size="sm"
                variant="soft"
                icon="i-lucide-rotate-ccw"
                label="Send restart link"
                title="Emails them a button that starts their reminders again. Only they can restart them."
                @click="sendRestartLink"
              />
            </div>
          </UFormField>
          <UFormField label="Language">
            <USelect
              :model-value="data.subscription.language"
              :items="site.site.languages.map(l => ({ value: l, label: languageName(meta, l), icon: languageFlag(l) }))"
              :icon="languageFlag(data.subscription.language)"
              :disabled="!can('pt.intercessors.write')"
              class="w-44"
              @update:model-value="(v) => patch({ language: v })"
            />
          </UFormField>
          <UFormField label="Timezone">
            <USelectMenu
              :model-value="data.subscription.timezone"
              :items="ptTimezones()"
              :disabled="!can('pt.intercessors.write')"
              class="w-64"
              @update:model-value="(v) => patch({ timezone: v })"
            />
          </UFormField>
        </div>
      </div>

      <div class="px-4 py-3">
        <div class="flex items-center justify-between">
          <h3 class="text-sm font-medium">
            Prayer times
          </h3>
          <UButton
            v-if="can('pt.intercessors.write')"
            size="xs"
            variant="ghost"
            icon="i-lucide-plus"
            label="Add"
            @click="openAdd"
          />
        </div>
        <ul class="divide-y divide-(--ui-border)">
          <li
            v-for="c in data.commitments"
            :key="c.id"
            class="py-2 flex flex-wrap items-center justify-between gap-2 text-sm"
          >
            <div>
              <p class="font-medium">
                {{ c.campaign_name }}
              </p>
              <p class="text-(--ui-text-muted)">
                {{ describe(c) }}<span v-if="c.paused"> · paused</span><span v-if="c.left_at"> · left {{ ptFormatDate(c.left_at, { dateStyle: 'medium' }) }}</span>
              </p>
              <p
                v-if="progress(c)"
                class="text-xs text-(--ui-text-muted)"
              >
                {{ progress(c) }}
              </p>
              <p
                v-if="c.next_reminder_utc"
                class="text-xs text-(--ui-text-muted)"
              >
                Next reminder {{ ptFormatDate(c.next_reminder_utc, { dateStyle: 'medium', timeStyle: 'short' }) }}
              </p>
            </div>
            <div
              v-if="can('pt.intercessors.write')"
              class="flex gap-1"
            >
              <UButton
                v-if="!c.left_at"
                size="xs"
                variant="ghost"
                :label="c.paused ? 'Resume' : 'Pause'"
                @click="togglePause(c)"
              />
              <UButton
                size="xs"
                variant="ghost"
                color="error"
                label="Remove"
                @click="removeCommitment(c)"
              />
            </div>
          </li>
          <li
            v-if="!data.commitments.length"
            class="py-2 text-sm text-(--ui-text-muted)"
          >
            No prayer times.
          </li>
        </ul>
      </div>

      <PtContactActivity :record-id="recordId" />

      <div class="px-4 py-3">
        <h3 class="text-sm font-medium mb-1">
          Prayer and check-ins
        </h3>
        <ul class="text-sm space-y-1">
          <li
            v-for="t in data.totals"
            :key="t.campaign_name"
          >
            {{ t.campaign_name }}: {{ t.prayers }} prayers, {{ Math.round(t.seconds / 60) }} minutes
          </li>
          <li
            v-for="(c, i) in data.checkins"
            :key="`c${i}`"
            class="text-(--ui-text-muted)"
          >
            {{ c.kind === 'reminder' ? 'Check-in reminder' : 'Check-in' }} sent {{ ptFormatDate(c.sent_at) }}<span v-if="c.response"> — answered “{{ c.response }}”</span>
          </li>
          <li
            v-if="!data.totals.length && !data.checkins.length"
            class="text-(--ui-text-muted)"
          >
            Nothing yet.
          </li>
        </ul>
        <div
          v-if="can('pt.intercessors.write')"
          class="mt-3 flex flex-wrap justify-between gap-2"
        >
          <UButton
            v-if="unconfirmed"
            size="sm"
            variant="soft"
            icon="i-lucide-mail-check"
            label="Send confirmation again"
            title="Emails a new confirmation link to the address on this contact. Earlier links stop working."
            @click="sendConfirmation"
          />
          <UButton
            v-if="((data.subscription.email && data.subscription.verified_at) || data.subscription.app_synced_at) && data.subscription.status !== 'unsubscribed'"
            size="sm"
            variant="soft"
            label="Send a check-in now"
            @click="sendCheckin"
          />
          <UButton
            v-if="data.subscription.user_id"
            size="sm"
            variant="soft"
            icon="i-lucide-key-round"
            label="Email a sign-in link"
            title="They can change their own name and email address in My prayer."
            @click="sendSignInLink"
          />
          <UButton
            class="ms-auto"
            size="sm"
            color="error"
            variant="ghost"
            icon="i-lucide-trash"
            label="Delete this person's data"
            @click="confirmDelete = true"
          />
        </div>
      </div>
    </div>

    <UModal
      v-model:open="add.open"
      title="Add a prayer time"
    >
      <template #body>
        <div class="space-y-3">
          <UFormField label="Campaign">
            <USelect
              v-model="add.campaignId"
              :items="(campaigns?.campaigns ?? []).map(c => ({ value: c.id, label: c.name }))"
              class="w-full"
            />
          </UFormField>
          <UFormField
            v-if="addMonthly"
            label="Day"
          >
            <USelect
              v-model="add.monthDay"
              :items="monthDayItems"
              class="w-full"
            />
          </UFormField>
          <UFormField
            v-else
            label="How often"
          >
            <URadioGroup
              v-model="add.frequency"
              :items="[{ value: 'daily', label: 'Every day' }, { value: 'weekly', label: 'Selected days' }]"
              orientation="horizontal"
            />
          </UFormField>
          <UFormField
            v-if="add.frequency === 'weekly'"
            label="Days"
          >
            <UCheckboxGroup
              v-model="add.days"
              :items="PT_LABELS.weekday.map((label, value) => ({ label, value: String(value) }))"
              orientation="horizontal"
            />
          </UFormField>
          <div class="flex gap-3">
            <UFormField label="Time (their timezone)">
              <UInput
                v-model="add.time"
                type="time"
              />
            </UFormField>
            <UFormField label="Minutes">
              <UInputNumber
                v-model="add.duration"
                :min="1"
                :max="1440"
              />
            </UFormField>
          </div>
        </div>
      </template>
      <template #footer>
        <div class="flex justify-end w-full">
          <UButton
            label="Add"
            @click="addCommitment"
          />
        </div>
      </template>
    </UModal>

    <UModal
      v-model:open="confirmDelete"
      title="Delete this person's data?"
      description="Their subscription, prayer times and contact record on this site are deleted. This can't be undone."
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
            label="Delete"
            color="error"
            @click="remove"
          />
        </div>
      </template>
    </UModal>
  </section>
  <section
    v-else-if="unconfirmed && site && can('pt.intercessors.write')"
    class="space-y-2"
  >
    <div class="flex items-center gap-2 px-1">
      <h2 class="text-xs font-semibold uppercase tracking-wide text-(--ui-text-muted)">
        Prayer
      </h2>
      <UBadge
        size="sm"
        color="warning"
        variant="soft"
        label="Email not confirmed"
      />
    </div>
    <div class="border border-(--ui-border) rounded-lg bg-(--ui-bg) px-4 py-3 flex flex-wrap items-center justify-between gap-2">
      <p class="text-sm text-(--ui-text-muted)">
        Asked to hear when a campaign runs again.
      </p>
      <UButton
        size="sm"
        variant="soft"
        icon="i-lucide-mail-check"
        label="Send confirmation again"
        title="Emails a new confirmation link to the address on this contact. Earlier links stop working."
        @click="sendConfirmation"
      />
    </div>
  </section>
</template>
