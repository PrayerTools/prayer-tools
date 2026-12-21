<script setup lang="ts">
// Site dashboard for the campaign chosen in the switcher (the current one by
// default): where it stands, setup and share actions, setup still to do, its
// link, people and goal progress, quick links and giving.
import { campaignUrl as campaignUrlOf } from '@prayertools/shared/campaigns'
import { DEFAULT_GOAL_TARGET } from '@prayertools/shared/setup'
import type { PtChecklist } from '../../components/PtLaunchChecklist.vue'

definePageMeta({ middleware: 'auth' })

const { data: site, error, can, slug, refresh: refreshSite } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()
const { id: campaignId, campaign, campaigns } = usePtCampaign()
const { data: stats } = useFetch<{ totals: Record<string, number>, progress: { goal: string, people: number, value: number, target: number | null, percent: number | null } | null, prayingNow: number, commitments: number }>('/api/pt/stats', {
  query: computed(() => ({ campaign: campaignId.value })),
  key: computed(() => `pt-dash-stats-${slug.value}-${campaignId.value}`)
})
// The campaign on the root address is at the site's link; any other at its own path.
const campaignUrl = computed(() => {
  const c = campaign.value
  if (!site.value || !c) return site.value?.url ?? ''
  return campaignUrlOf(site.value.url, c, site.value.currentCampaign?.id)
})
const setupUrl = computed(() => status.value === 'draft' || !campaign.value ? '/site/setup' : `/site/campaigns/setup/${campaign.value.id}`)
// A 404 is either an org without a site or one whose team the person isn't on.
const notFound = computed(() => (error.value as { statusCode?: number } | null)?.statusCode === 404)
const notASite = computed(() => notFound.value && (error.value as { data?: { data?: { reason?: string } } } | null)?.data?.data?.reason === 'not_a_site')
const noAccess = computed(() => notFound.value && !notASite.value)
const { isHostAdmin } = usePermissions()
const openingSupport = ref(false)
// The empty X-Active-Org keeps the request out of this org, whose team the operator isn't on yet.
async function openForSupport() {
  openingSupport.value = true
  try {
    await $fetch(`/api/pt/admin/sites/by-slug/${encodeURIComponent(slug.value)}/support`, { method: 'POST', headers: { 'x-active-org': '' } })
    reloadNuxtApp({ path: `/@${slug.value}/site` })
  } catch (err) {
    toast.fail(err)
    openingSupport.value = false
  }
}
const status = computed(() => site.value?.site.status ?? 'draft')
const hasCustomDomain = computed(() => !!site.value?.domains.some(d => d.status === 'active'))
const checklist = ref<{ refresh: () => Promise<void>, data: PtChecklist | null } | null>(null)

const daysUntil = (d: string) => Math.round((Date.parse(`${d}T00:00:00Z`) - Date.parse(`${new Date().toISOString().slice(0, 10)}T00:00:00Z`)) / 86_400_000)

const phaseText = computed(() => {
  const c = campaign.value
  if (!c) return 'No campaign yet.'
  if (!c.published_at) return `${c.name} is a draft. Finish its setup and publish it to put it on your site.`
  if (c.start_mode === 'join' && c.status === 'active') return c.start_date ? `${c.name}: open since ${ptFormatDate(c.start_date)}. Each person starts when they join.` : `${c.name}: open. Each person starts when they join.`
  if (c.status === 'upcoming') {
    const n = daysUntil(c.start_date!)
    return `${c.name} starts ${ptFormatDate(c.start_date)} (in ${n} ${n === 1 ? 'day' : 'days'}). Signup is open.`
  }
  if (c.status === 'active') return c.end_date ? `${c.name} runs until ${ptFormatDate(c.end_date)}.` : `${c.name} has run since ${ptFormatDate(c.start_date)}, with no end date.`
  const ended = ptCampaignEnd(c)
  return site.value?.currentCampaign?.id === c.id
    ? `${c.name} ended ${ended ? ptFormatDate(ended) : ''}. The site shows the results and offers “Notify me when this campaign runs again”.`
    : `${c.name} ended ${ended ? ptFormatDate(ended) : ''}.`
})

const progressLabel = computed(() => {
  const p = stats.value?.progress
  if (!p) return null
  if (p.goal === 'people') return p.target ? `${p.people.toLocaleString()} of ${p.target.toLocaleString()} people signed up` : `${p.people.toLocaleString()} people signed up`
  if (p.goal === 'prayer_time') return `${Math.round(p.value / 60 * 10) / 10} of ${Math.round((p.target ?? DEFAULT_GOAL_TARGET.prayer_time) / 60)} hours of prayer a day`
  return `${p.value}% of the time covered around the clock`
})

const publishing = ref(false)
async function publish() {
  publishing.value = true
  try {
    await $fetch('/api/pt/site/status', { method: 'POST', body: { action: 'publish' } })
    toast.ok('Your site is live', site.value?.url)
    await refreshSite()
  } catch (err) {
    toast.fail(err, 'Not published yet')
  } finally {
    publishing.value = false
    await checklist.value?.refresh()
  }
}

async function dismissOnboarding() {
  try {
    await $fetch('/api/pt/site', { method: 'PATCH', body: { onboarding: { ...(site.value?.site.onboarding ?? {}), completed: true } } })
    await refreshSite()
  } catch (err) {
    toast.fail(err)
  }
}

// Opens the campaign signed in on the site, so its account menu links back here.
// The tab opens before the request so the browser doesn't block it as a pop-up.
async function viewSite(e: MouseEvent) {
  if (e.metaKey || e.ctrlKey || e.shiftKey || e.button !== 0) return
  e.preventDefault()
  const url = new URL(campaignUrl.value)
  const tab = window.open('', '_blank')
  const res = await $fetch<{ url: string }>('/api/pt/site/sign-in-link', { method: 'POST', body: { path: `${url.pathname}${url.search}` } }).catch(() => null)
  const target = res?.url ?? url.href
  if (!tab) return window.open(target, '_blank', 'noopener')
  tab.opener = null
  tab.location.href = target
}

// The dashboard's links, under the same headings as the left menu.
const linkSections = computed(() => [
  { title: 'Site', links: [
    { label: 'Landing page', icon: 'i-lucide-panels-top-left', to: '/site/landing', perm: 'pt.setup.read' },
    { label: 'Share', icon: 'i-lucide-share-2', to: '/site/landing/share', perm: 'pt.site.read' }
  ] },
  { title: 'Prayer', links: [
    { label: 'Campaigns', icon: 'i-lucide-calendar-range', to: '/site/campaigns', perm: 'pt.site.read' },
    { label: 'Prayer content', icon: 'i-lucide-book-open', to: '/site/content', perm: 'pt.setup.read' },
    { label: 'Stats', icon: 'i-lucide-chart-line', to: '/site/stats', perm: 'pt.stats.read' }
  ] },
  { title: 'Communication', links: [
    { label: 'Intercessors', icon: 'i-lucide-users', to: '/crm/contacts', perm: 'crm.contacts.read' },
    { label: 'Inbox', icon: 'i-lucide-inbox', to: '/inbox', perm: 'inbox.access' },
    { label: 'Email', icon: 'i-lucide-mail', to: '/marketing', perm: 'marketing.access' }
  ] },
  { title: 'Manage', links: [
    { label: 'Team', icon: 'i-lucide-user-cog', to: '/site/team', perm: 'org.members.read' },
    { label: 'Settings', icon: 'i-lucide-settings', to: '/site/settings', perm: 'pt.setup.read' }
  ] }
].map(s => ({ ...s, links: s.links.filter(l => can(l.perm)) })).filter(s => s.links.length))
</script>

<template>
  <div class="max-w-5xl mx-auto space-y-6">
    <UCard v-if="notASite">
      <p class="text-sm">
        This organization isn't a prayer campaign site.
      </p>
      <UButton
        class="mt-3"
        :to="`/@${slug}/crm`"
        label="Open the CRM"
      />
    </UCard>

    <UCard v-else-if="noAccess">
      <p class="text-sm">
        You're not on this site's team, or the site doesn't exist.
      </p>
      <template v-if="isHostAdmin">
        <p class="mt-2 text-sm text-(--ui-text-muted)">
          As a host admin you can open it for support. You join its team as an owner, and this is logged.
        </p>
        <UButton
          class="mt-3"
          icon="i-lucide-life-buoy"
          label="Open for support"
          :loading="openingSupport"
          @click="openForSupport"
        />
      </template>
      <UButton
        v-else
        class="mt-3"
        to="/orgs"
        label="Your sites"
      />
    </UCard>

    <template v-else-if="site">
      <PtCampaignSwitcher />
      <section class="dashboard-status flex items-start justify-between gap-6 flex-wrap rounded-lg bg-[#202833] p-6 sm:p-8 text-white" aria-labelledby="dashboard-site-title">
        <div class="min-w-0">
          <p class="mb-3 text-xs font-semibold uppercase tracking-widest text-orange-300">Campaign dashboard</p>
          <div class="flex flex-wrap items-center gap-3">
            <h1 id="dashboard-site-title" class="text-2xl font-bold break-words">
              {{ site.org.name }}
            </h1>
            <UBadge
              :label="PT_LABELS.siteStatus[status]"
              :color="ptStatusColor(status)"
              variant="subtle"
            />
          </div>
          <p class="text-sm text-slate-200 mt-3 max-w-xl leading-relaxed">
            {{ phaseText }}
          </p>
        </div>
        <div class="flex items-center gap-3 flex-wrap">
          <UButton
            v-if="can('pt.site.write')"
            :to="setupUrl"
            variant="outline"
            color="neutral"
            icon="i-lucide-wand-sparkles"
            label="Setup wizard"
            size="lg"
            class="dashboard-status-action"
          />
          <UButton
            v-if="status === 'published' && campaign?.published_at"
            :to="campaignUrl"
            target="_blank"
            variant="outline"
            color="neutral"
            icon="i-lucide-external-link"
            label="View site"
            size="lg"
            class="dashboard-status-action"
            @click="viewSite"
          />
          <UButton
            v-if="status === 'published' && campaign?.published_at"
            to="/site/landing/share"
            icon="i-lucide-share-2"
            label="Share"
            size="lg"
          />
          <UButton
            v-if="status === 'draft' && can('pt.site.manage')"
            icon="i-lucide-rocket"
            label="Publish"
            size="lg"
            :loading="publishing"
            :disabled="!checklist?.data?.canPublish"
            @click="publish"
          />
        </div>
      </section>

      <UAlert
        v-if="status === 'draft' && !site.site.onboarding?.completed && can('pt.site.write')"
        color="primary"
        variant="subtle"
        icon="i-lucide-list-todo"
        title="Your site isn't set up yet"
        description="Pick up where you left off: landing page, prayer content, About page and publish."
        :actions="[
          { label: 'Continue setup', to: '/site/setup', trailingIcon: 'i-lucide-arrow-right' },
          { label: 'I\'ll use the menus instead', variant: 'ghost', color: 'neutral', onClick: dismissOnboarding }
        ]"
      />

      <UAlert
        v-if="status === 'archived'"
        color="warning"
        variant="subtle"
        icon="i-lucide-archive"
        title="This site is archived"
        description="It shows a short “this campaign has ended” page. No signups and no reminders. You can un-archive it in Settings."
      />

      <PtLaunchChecklist
        ref="checklist"
        open-only
        title="Still to do"
        :campaign-id="campaignId"
      />

      <div class="grid gap-4 md:grid-cols-3">
        <UCard class="md:col-span-2">
          <div class="space-y-4">
            <div class="flex items-center justify-between gap-2">
              <h2 class="font-semibold">
                Link
              </h2>
              <UBadge
                v-if="hasCustomDomain"
                color="success"
                variant="subtle"
                label="Custom domain"
              />
            </div>
            <div class="flex items-center gap-2 flex-wrap">
              <span class="font-mono text-sm break-all">{{ campaignUrl }}</span>
              <PtCopyButton
                v-if="campaignUrl"
                :text="campaignUrl"
                size="xs"
                variant="ghost"
                color="neutral"
                aria-label="Copy link"
              />
            </div>
            <p
              v-if="status === 'draft' || (campaign && !campaign.published_at)"
              class="text-xs text-(--ui-text-muted)"
            >
              The link works once {{ status === 'draft' ? 'the site' : 'the campaign' }} is published. Until then, use the preview in the setup wizard.
            </p>
          </div>
        </UCard>

        <UCard>
          <div class="space-y-1">
            <p class="text-sm text-(--ui-text-muted)">
              Praying now
            </p>
            <p class="text-3xl font-bold">
              {{ can('pt.stats.read') ? (stats?.prayingNow ?? 0) : '–' }}
            </p>
          </div>
        </UCard>
      </div>

      <div
        v-if="!campaigns.length"
        class="flex"
      >
        <UButton
          to="/site/campaigns/new"
          label="Create a campaign"
          icon="i-lucide-plus"
        />
      </div>

      <div
        v-else-if="stats?.progress"
        class="grid gap-4 md:grid-cols-3"
      >
        <UCard>
          <p class="text-sm text-(--ui-text-muted)">
            People signed up
          </p>
          <p class="text-3xl font-bold">
            {{ stats.progress.people.toLocaleString() }}
          </p>
        </UCard>
        <UCard class="md:col-span-2">
          <div class="space-y-2">
            <p class="text-sm text-(--ui-text-muted)">
              {{ PT_LABELS.goal[stats.progress.goal] }}
            </p>
            <UProgress
              v-if="stats.progress.percent !== null"
              :model-value="Math.min(100, stats.progress.percent)"
              :max="100"
            />
            <p class="text-sm">
              {{ progressLabel }}
            </p>
          </div>
        </UCard>
        <UCard class="md:col-span-3">
          <p class="text-sm text-(--ui-text-muted) mb-2">
            Prayer activity in {{ campaign?.name ?? 'this campaign' }}
          </p>
          <div class="grid grid-cols-3 gap-4">
            <div>
              <p class="text-2xl font-semibold">
                {{ (stats.totals.prayers ?? 0).toLocaleString() }}
              </p>
              <p class="text-xs text-(--ui-text-muted)">
                prayer times
              </p>
            </div>
            <div>
              <p class="text-2xl font-semibold">
                {{ Math.round((stats.totals.prayer_seconds ?? 0) / 60).toLocaleString() }}
              </p>
              <p class="text-xs text-(--ui-text-muted)">
                minutes prayed
              </p>
            </div>
            <div>
              <p class="text-2xl font-semibold">
                {{ (stats.totals.shares ?? 0).toLocaleString() }}
              </p>
              <p class="text-xs text-(--ui-text-muted)">
                shares
              </p>
            </div>
          </div>
        </UCard>
      </div>

      <div class="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
        <section
          v-for="s in linkSections"
          :key="s.title"
          class="space-y-2"
        >
          <h2 class="text-xs font-semibold uppercase tracking-wide text-(--ui-text-muted)">
            {{ s.title }}
          </h2>
          <div class="grid gap-2">
            <UButton
              v-for="l in s.links"
              :key="l.to"
              :to="l.to"
              :icon="l.icon"
              :label="l.label"
              variant="outline"
              color="neutral"
              size="lg"
              class="justify-start"
            />
          </div>
        </section>
      </div>

      <UCard v-if="meta?.donateUrl">
        <div class="flex items-start gap-4 flex-wrap">
          <UIcon
            name="i-lucide-hand-heart"
            class="size-8 text-(--ui-primary) shrink-0"
          />
          <div class="flex-1 min-w-60">
            <h2 class="font-semibold">
              Support Prayer.Tools
            </h2>
            <p class="text-sm text-(--ui-text-muted)">
              Prayer.Tools is free for every site. Gifts keep the servers, emails and new features going.
            </p>
          </div>
          <UButton
            :href="meta?.donateUrl"
            target="_blank"
            variant="outline"
            icon="i-lucide-heart"
            label="Give"
          />
        </div>
      </UCard>
    </template>
  </div>
</template>

<style scoped>
.dashboard-status-action {
  color: #ffffff;
  background: transparent;
  border: 1px solid #94a3b8;
  box-shadow: none;
}
.dashboard-status-action:hover,
.dashboard-status-action:active {
  color: #ffffff;
  background: #354353;
  border-color: #cbd5e1;
}
.dashboard-status-action:focus-visible { outline: 2px solid #ffffff; outline-offset: 3px; }
</style>
