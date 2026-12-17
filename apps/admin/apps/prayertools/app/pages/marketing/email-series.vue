<script setup lang="ts">
// The email series sent after someone joins the campaign chosen in the
// switcher, or, in the staff org, after a champion creates a campaign. Each
// email opens in a modal with a preview in any language, a test send, and
// previous and next to step through the series. Champion emails with text for
// some campaign goals only are previewed for the goal picked in the modal.
import { useActiveOrg } from '#tenant'
import { languageFlag } from '@prayertools/shared/languages'

definePageMeta({ middleware: 'auth' })
useHead({ title: 'Email series' })

interface SeriesEmailRow { id: string, subject: string, anchor: 'joined' | 'start' | 'end', days: number, otherwise: number | null, leadUpOnly: boolean, moreThanDaysAhead: number | null, byGoal: boolean, sent: number }
interface SeriesView { key: string, audience: 'intercessor' | 'champion', ramadan: boolean, running: number, stopped: number, done: number, emails: SeriesEmailRow[] }
interface Overview { kind: 'site' | 'staff' | 'none', campaign?: { id: string, name: string } | null, languages?: string[], defaultLanguage?: string, series: SeriesView[] }

const { slug } = useActiveOrg()
const staff = slug.value === 'staff'
const campaignId = staff ? ref<string | undefined>(undefined) : usePtCampaign().id
const { data: meta } = usePtMeta()
const toast = usePtToast()

const { data, status } = useFetch<Overview>('/api/pt/email-series', { query: { campaignId }, watch: [campaignId] })

const lang = ref('en')
watch(data, (d) => {
  if (d?.defaultLanguage && !d.languages?.includes(lang.value)) lang.value = d.defaultLanguage
}, { immediate: true })

const languageItems = computed(() => (data.value?.languages ?? []).map(l => ({ label: languageName(meta.value, l), value: l, icon: languageFlag(l) })))

function seriesTitle(s: SeriesView): string {
  if (s.audience === 'champion') return s.ramadan ? 'Emails after a champion creates a Ramadan campaign' : 'Emails after a champion creates a campaign'
  return s.ramadan ? 'Emails after someone joins this Ramadan campaign' : 'Emails after someone joins this campaign'
}

function plural(n: number, word: string): string {
  return `${n} ${word}${n === 1 ? '' : 's'}`
}

function afterJoining(days: number, audience: SeriesView['audience']): string {
  if (days === 0) return audience === 'champion' ? 'The day the campaign is created' : 'The day they join'
  return audience === 'champion' ? `${plural(days, 'day')} after the campaign is created` : `${plural(days, 'day')} after joining`
}

function period(days: number): string {
  return days % 7 === 0 ? plural(days / 7, 'week') : plural(days, 'day')
}

// An email tied to the campaign's start or end falls back to a day after
// joining when the campaign has no such date.
function when(e: SeriesEmailRow, audience: SeriesView['audience']): string {
  const ahead = e.moreThanDaysAhead === null ? '' : `; only if ${audience === 'champion' ? 'the campaign is created' : 'they join'} more than ${period(e.moreThanDaysAhead)} before it starts`
  return timing(e, audience) + ahead
}

function timing(e: SeriesEmailRow, audience: SeriesView['audience']): string {
  if (e.anchor === 'joined') return afterJoining(e.days, audience)
  const edge = e.anchor === 'start' ? 'starts' : 'ends'
  const main = e.days === 0 ? `The day the campaign ${edge}` : `${plural(Math.abs(e.days), 'day')} ${e.days < 0 ? 'before' : 'after'} the campaign ${edge}`
  if (e.otherwise === null) return main
  return `${main}; without ${e.anchor === 'start' ? 'a start' : 'an end'} date, ${afterJoining(e.otherwise, audience).toLowerCase()}`
}

const open = ref<{ series: SeriesView, email: SeriesEmailRow } | null>(null)
const modalOpen = computed({
  get: () => !!open.value,
  set: (v) => {
    if (!v) open.value = null
  }
})
const position = computed(() => open.value ? open.value.series.emails.findIndex(e => e.id === open.value!.email.id) : -1)

// Moves to the previous or next email of the same series.
function step(by: number) {
  if (!open.value) return
  const email = open.value.series.emails[position.value + by]
  if (email) open.value = { series: open.value.series, email }
}

defineShortcuts({
  arrowleft: () => step(-1),
  arrowright: () => step(1)
})
const goal = ref('people')
const goalItems = Object.entries(PT_LABELS.goal).map(([value, label]) => ({ value, label }))
const showGoal = computed(() => staff && !!open.value?.email.byGoal)

const preview = ref<{ subject: string, html: string } | null>(null)
const previewing = ref(false)

async function loadPreview() {
  if (!open.value) return
  previewing.value = true
  try {
    preview.value = await $fetch('/api/pt/email-series/preview', { query: { emailId: open.value.email.id, language: lang.value, campaignId: campaignId.value, goal: goal.value } })
  } catch (err) {
    toast.fail(err, 'Could not load the preview')
  } finally {
    previewing.value = false
  }
}
watch([open, lang, goal], loadPreview)

const sending = ref(false)
async function sendTest() {
  if (!open.value) return
  sending.value = true
  try {
    const res = await $fetch<{ sentTo: string }>('/api/pt/email-series/test', { method: 'POST', body: { emailId: open.value.email.id, language: lang.value, campaignId: campaignId.value, goal: goal.value } })
    toast.ok('Test email sent', `Check ${res.sentTo}.`)
  } catch (err) {
    toast.fail(err, 'Could not send')
  } finally {
    sending.value = false
  }
}
</script>

<template>
  <div class="max-w-5xl mx-auto p-4 sm:p-6 space-y-6">
    <MarketingTabs />
    <div class="max-w-3xl space-y-6">
      <div class="flex flex-wrap items-center justify-between gap-3">
        <div class="flex flex-wrap items-center gap-3">
          <h1 class="text-2xl font-semibold">
            Email series
          </h1>
          <InfoTip>
            <p v-if="staff">
              Prayer.Tools sends these to a site's owner, and to whoever created the campaign, after a campaign is created. Ramadan campaigns get their own series.
            </p>
            <p v-else>
              Your site sends these to everyone who joins a campaign, starting the day after their welcome email. Ramadan campaigns get their own series.
            </p>
            <p>Each email goes out at 9am local time, at most one a day. Someone who joins late gets the emails they missed one a day until they catch up. Lead-up only emails are skipped by anyone who joins after the campaign starts. Each email has a link to stop the series.</p>
          </InfoTip>
          <PtCampaignSwitcher v-if="!staff" />
        </div>
        <USelect
          v-if="languageItems.length"
          v-model="lang"
          :items="languageItems"
          :icon="languageFlag(lang)"
          class="w-44"
        />
      </div>

      <UCard v-if="status === 'pending' && !data">
        <USkeleton class="h-32" />
      </UCard>
      <UCard v-else-if="!data?.series.length">
        <p class="text-sm text-(--ui-text-muted)">
          {{ data?.kind === 'site' ? 'This site has no campaign yet.' : 'Email series are sent by sites and by Prayer.Tools.' }}
        </p>
      </UCard>

      <UCard
        v-for="s in data?.series ?? []"
        :key="s.key"
        :ui="{ body: 'p-0 sm:p-0' }"
      >
        <template #header>
          <div class="flex flex-wrap items-center justify-between gap-2">
            <h2 class="font-semibold">
              {{ seriesTitle(s) }}
            </h2>
            <div class="flex flex-wrap gap-1.5">
              <UBadge
                color="primary"
                variant="subtle"
                :label="`${s.running} on it now`"
              />
              <UBadge
                color="neutral"
                variant="subtle"
                :label="`${s.done} finished`"
              />
              <UBadge
                v-if="s.stopped"
                color="neutral"
                variant="subtle"
                :label="`${s.stopped} stopped`"
              />
            </div>
          </div>
        </template>
        <ul class="divide-y divide-(--ui-border)">
          <li
            v-for="(e, i) in s.emails"
            :key="e.id"
          >
            <button
              type="button"
              class="w-full text-start px-4 sm:px-6 py-3 flex items-center gap-4 hover:bg-(--ui-bg-elevated)/50"
              @click="open = { series: s, email: e }"
            >
              <span class="text-sm text-(--ui-text-dimmed) w-5 shrink-0">{{ i + 1 }}</span>
              <span class="flex-1 min-w-0">
                <span class="block font-medium truncate">{{ e.subject }}</span>
                <span class="block text-sm text-(--ui-text-muted)">{{ when(e, s.audience) }}</span>
              </span>
              <UBadge
                v-if="e.leadUpOnly"
                color="neutral"
                variant="outline"
                label="Lead-up only"
                class="shrink-0"
              />
              <span class="text-sm text-(--ui-text-muted) shrink-0">{{ e.sent }} sent</span>
            </button>
          </li>
        </ul>
      </UCard>
    </div>

    <UModal
      v-model:open="modalOpen"
      :title="open?.email.subject ?? ''"
      :description="open ? when(open.email, open.series.audience) : ''"
      :ui="{ content: 'sm:max-w-3xl' }"
    >
      <template #body>
        <div
          v-if="open"
          class="space-y-4"
        >
          <div class="flex flex-wrap items-center justify-between gap-3">
            <div class="flex items-center gap-2">
              <UButton
                icon="i-lucide-chevron-left"
                label="Previous"
                color="neutral"
                variant="outline"
                :disabled="position <= 0"
                @click="step(-1)"
              />
              <span class="text-sm text-(--ui-text-muted) tabular-nums">{{ position + 1 }} of {{ open.series.emails.length }}</span>
              <UButton
                trailing-icon="i-lucide-chevron-right"
                label="Next"
                color="neutral"
                variant="outline"
                :disabled="position >= open.series.emails.length - 1"
                @click="step(1)"
              />
            </div>
            <div class="flex flex-wrap items-center gap-3">
              <USelect
                v-if="showGoal"
                v-model="goal"
                :items="goalItems"
                aria-label="Campaign goal"
                icon="i-lucide-target"
                class="w-52"
              />
              <UButton
                label="Send me a test"
                icon="i-lucide-send"
                variant="soft"
                :loading="sending"
                @click="sendTest"
              />
            </div>
          </div>
          <div class="rounded-lg border border-(--ui-border) overflow-hidden">
            <div class="px-4 py-2 border-b border-(--ui-border) text-sm">
              <span class="text-(--ui-text-muted)">Subject:</span> {{ preview?.subject ?? '…' }}
            </div>
            <USkeleton
              v-if="previewing && !preview"
              class="h-96"
            />
            <iframe
              v-else-if="preview"
              :srcdoc="preview.html"
              title="Email preview"
              sandbox=""
              class="w-full h-[65vh] bg-white"
            />
          </div>
        </div>
      </template>
    </UModal>
  </div>
</template>
