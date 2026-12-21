<script setup lang="ts">
import type { CommitmentView } from '~~/shared/view'
import { describeRule, formatMinutes } from '~/utils/commitment'

const props = defineProps<{ token: string, valid: boolean, account: boolean, times: CommitmentView[] }>()
const { site } = useSite()
const { t } = useI18n()
const route = useRoute()
useHead({ title: () => `${t('unsubscribe.title')} · ${site.value.name}` })

const DONE: Record<string, string> = { stop: 'unsubscribe.stopped', pause: 'unsubscribe.paused', resume: 'unsubscribe.resumed' }
const done = DONE[String(route.query.done)] ?? null
onMounted(() => dropQueryParams('done'))
const manyCampaigns = computed(() => new Set(props.times.map(c => c.campaignId)).size > 1)
const label = (c: CommitmentView) => describeRule(c, site.value.lang, t)
const detail = (c: CommitmentView) => [
  manyCampaigns.value ? c.campaignName : null,
  c.durationMin ? formatMinutes(c.durationMin, site.value.lang) : null,
  c.paused ? t('manage.paused') : null
].filter(Boolean).join(' · ')
</script>

<template>
  <PageCard :title="t('unsubscribe.title')" title-id="unsubscribe-title">
    <template v-if="valid">
      <UAlert v-if="done" color="success" variant="soft" icon="i-lucide-check" :title="t(done)" role="status" />
      <section v-if="times.length" class="space-y-1" aria-labelledby="unsubscribe-times">
        <h2 id="unsubscribe-times" class="font-semibold">{{ t('manage.times') }}</h2>
        <ul>
          <li v-for="c in times" :key="c.id" class="flex flex-wrap items-center justify-between gap-x-4 gap-y-2 border-t border-stone-200 py-3 first:border-t-0">
            <div class="min-w-0">
              <p class="font-medium">{{ label(c) }}</p>
              <p v-if="detail(c)" class="text-sm text-stone-600" dir="auto">{{ detail(c) }}</p>
            </div>
            <div class="flex shrink-0 gap-2">
              <form method="post" :action="`/u/${token}`">
                <input type="hidden" name="scope" :value="c.paused ? 'resume' : 'pause'">
                <input type="hidden" name="time" :value="c.id">
                <UButton
                  type="submit"
                  color="neutral"
                  variant="outline"
                  :icon="c.paused ? 'i-lucide-play' : 'i-lucide-pause'"
                  :label="c.paused ? t('manage.resume') : t('manage.pause')"
                  :aria-label="`${c.paused ? t('manage.resume') : t('manage.pause')}: ${label(c)}`"
                />
              </form>
              <form method="post" :action="`/u/${token}`">
                <input type="hidden" name="scope" value="stop">
                <input type="hidden" name="time" :value="c.id">
                <UButton type="submit" color="error" variant="outline" icon="i-lucide-bell-off" :label="t('unsubscribe.stop')" :aria-label="`${t('unsubscribe.stop')}: ${label(c)}`" />
              </form>
            </div>
          </li>
        </ul>
      </section>
      <div class="space-y-4" :class="{ 'border-t border-stone-200 pt-4': times.length > 0 }">
        <p class="text-stone-700">{{ t('unsubscribe.body', { site: site.name }) }}</p>
        <form method="post" :action="`/u/${token}`">
          <UButton type="submit" color="error" icon="i-lucide-bell-off" :label="t('manage.unsubscribe')" />
        </form>
      </div>
    </template>
    <p v-else class="text-stone-700">{{ t('notice.link_invalid') }}</p>
    <template v-if="valid && account" #footer>
      <section class="space-y-3 py-2" aria-labelledby="unsubscribe-more">
        <h2 id="unsubscribe-more" class="font-semibold">{{ t('unsubscribe.more', { site: site.name }) }}</h2>
        <div class="flex flex-wrap gap-3">
          <form method="post" :action="`/u/${token}`">
            <input type="hidden" name="scope" value="all">
            <UButton type="submit" color="error" variant="outline" :label="t('unsubscribe.all')" />
          </form>
          <form method="post" :action="`/u/${token}`" class="min-w-0">
            <input type="hidden" name="scope" value="all_emails">
            <UButton type="submit" color="error" variant="outline" class="text-start" :ui="{ label: 'whitespace-normal' }" :label="t('unsubscribe.all_emails')" />
          </form>
        </div>
      </section>
    </template>
    <template v-if="valid" #after>
      <p class="px-1 text-sm text-stone-600">
        {{ t('manage.all_campaigns') }} <a :href="site.myUrl" class="font-medium underline underline-offset-4">{{ t('footer.my') }}</a>
      </p>
    </template>
  </PageCard>
</template>
