<script setup lang="ts">
import type { ViewResponse, SiteView } from '~~/shared/view'
import { SITE_KEY } from '~/composables/useSite'
import { brandColor, brandForeground } from '@prayertools/shared/colors'

// Button fill and its text for each color mode; main.css and dark-theme.css pick the pair for the mode.
function brandPrimaryVars(color: string): string {
  const light = brandForeground(color)
  const dark = brandForeground(color, '#202c3a')
  return `--brand-primary:${light};--brand-on-primary:${brandColor(light).textColor};--brand-primary-dark:${dark};--brand-on-primary-dark:${brandColor(dark).textColor}`
}

const route = useRoute()
const event = import.meta.server ? useRequestEvent() : null
const { setLocale, localeProperties } = useI18n()

const { data: view, error } = await useAsyncData(`view:${route.path}`, () => {
  if (import.meta.server) return Promise.resolve(event!.context.ptView as ViewResponse)
  return $fetch<ViewResponse>('/api/view', { query: { path: route.fullPath } })
})
if (error.value || !view.value) throw createError({ statusCode: error.value?.statusCode ?? 404, statusMessage: 'Not found', fatal: true })

const uiLang = computed(() => view.value!.host === 'site' ? view.value!.site.uiLang : view.value!.lang)
await setLocale(uiLang.value as 'en')

const site = computed(() => (view.value!.host === 'site' ? view.value!.site : null) as SiteView)
provide(SITE_KEY, site)
useEditorBridge(view)

useHead(() => {
  const v = view.value!
  if (v.host !== 'site') {
    const indexed = ['home', 'give', 'about', 'insight', 'ramadan', 'ramadan_next', 'ramadan_champions'].includes(v.page.kind)
    return { htmlAttrs: { lang: v.lang, dir: localeProperties.value.dir ?? 'ltr' }, meta: indexed ? [] : [{ name: 'robots', content: 'noindex' }] }
  }
  const s = v.site
  const followBrowser = import.meta.server && v.cache === 'shared' && v.page.kind !== 'embed' && !s.preview && !s.editor && s.languages.length > 1 && s.lang === s.defaultLanguage
  return {
    htmlAttrs: { lang: s.uiLang, dir: s.dir, style: `--brand:${s.brand.color};--brand-text:${s.brand.text};${brandPrimaryVars(s.brand.color)}` },
    link: v.canonical && v.cache === 'shared' ? [{ rel: 'canonical', href: v.canonical }] : [],
    script: followBrowser ? [{ key: 'browser-language', tagPriority: 'critical' as const, innerHTML: browserLanguageScript(s.languages.map(l => l.code), s.defaultLanguage) }] : [],
    meta: [
      { name: 'description', content: s.description },
      { name: 'theme-color', content: s.brand.color },
      { property: 'og:site_name', content: s.name },
      { property: 'og:title', content: s.name },
      { property: 'og:description', content: s.description },
      ...(s.shareImageUrl ? [{ property: 'og:image', content: s.shareImageUrl }] : []),
      { name: 'twitter:card', content: s.shareImageUrl ? 'summary_large_image' : 'summary' },
      ...(v.robots ? [{ name: 'robots', content: v.robots }] : [])
    ]
  }
})
</script>

<template>
  <div v-if="view">
    <template v-if="view.host === 'platform'">
      <LazyViewsMyView v-if="view.page.kind === 'my'" :my="view.page.my" :notice="view.page.notice" :notice-provider="view.page.noticeProvider" :continue-to="view.page.continueTo" :confirm-site="view.page.confirmSite" :sign-in="view.page.signIn" :lang="view.lang" :donate-url="view.donateUrl" :feedback="view.page.feedback" />
      <LazyViewsHomeView v-else-if="view.page.kind === 'home'" :admin-url="view.page.adminUrl" :ramadan="view.page.ramadan" :feedback="view.page.feedback" :account="view.page.account" />
      <LazyViewsLegalView v-else-if="view.page.kind === 'legal'" :doc="view.page.doc" :donate-url="view.donateUrl" />
      <LazyViewsRamadanView v-else-if="view.page.kind === 'ramadan'" :ramadan="view.page.ramadan" :years="view.page.years" :admin-url="view.page.adminUrl" :donate-url="view.donateUrl" />
      <LazyViewsRamadanNextView v-else-if="view.page.kind === 'ramadan_next'" :dates="view.page.dates" :campaigns="view.page.campaigns" :years="view.page.years" :admin-url="view.page.adminUrl" :donate-url="view.donateUrl" />
      <LazyViewsRamadanChampionsView v-else-if="view.page.kind === 'ramadan_champions'" :dates="view.page.dates" :last="view.page.last" :admin-url="view.page.adminUrl" :donate-url="view.donateUrl" />
      <LazyViewsPrayerToolsAboutView v-else-if="view.page.kind === 'about'" :admin-url="view.page.adminUrl" :donate-url="view.donateUrl" />
      <LazyViewsInsightView v-else-if="view.page.kind === 'insight'" :admin-url="view.page.adminUrl" :donate-url="view.donateUrl" />
      <LazyViewsGiveView v-else-if="view.page.kind === 'give'" :admin-url="view.page.adminUrl" :turnstile-site-key="view.page.turnstileSiteKey" :donate-url="view.donateUrl" />
      <LazyViewsConfirmIdentityView v-else-if="view.page.kind === 'confirm_identity'" :code="view.page.code" :provider="view.page.provider" :donate-url="view.donateUrl" />
      <LazyViewsChampionSeriesStopView v-else-if="view.page.kind === 'series_stop'" :token="view.page.token" :valid="view.page.valid" :donate-url="view.donateUrl" />
      <PlainNotFound v-else />
    </template>
    <template v-else>
      <LazyViewsEmbedView v-if="view.page.kind === 'embed'" :progress="view.page.progress" :form="view.page.form" />
      <SiteShell v-else :page="view.page.kind">
        <LazyViewsLandingView v-if="view.page.kind === 'landing'" :page="view.page" />
        <LazyViewsBetweenView v-else-if="view.page.kind === 'between'" :page="view.page" />
        <LazyViewsArchivedView v-else-if="view.page.kind === 'archived'" />
        <LazyViewsPrayView v-else-if="view.page.kind === 'pray'" :page="view.page" />
        <LazyViewsNotStartedView v-else-if="view.page.kind === 'not_started'" :page="view.page" />
        <LazyViewsSignupView v-else-if="view.page.kind === 'signup'" :form="view.page.form" />
        <LazyViewsStatsView v-else-if="view.page.kind === 'stats'" :stats="view.page.stats" />
        <LazyViewsCoverageView v-else-if="view.page.kind === 'coverage'" :progress="view.page.progress" />
        <LazyViewsContactView v-else-if="view.page.kind === 'contact'" :fields="view.page.fields" />
        <LazyViewsStoriesView v-else-if="view.page.kind === 'stories'" />
        <LazyViewsAboutView v-else-if="view.page.kind === 'about'" :page="view.page" />
        <LazyViewsManageView v-else-if="view.page.kind === 'manage'" :manage="view.page.manage" :signed-in-as="view.page.signedInAs" />
        <LazyViewsLinkExpiredView v-else-if="view.page.kind === 'link_expired'" :token="view.page.token" />
        <LazyViewsUnsubscribeView v-else-if="view.page.kind === 'unsubscribe'" :token="view.page.token" :valid="view.page.valid" :account="view.page.account" :times="view.page.times" />
        <LazyViewsSeriesStopView v-else-if="view.page.kind === 'series_stop'" :token="view.page.token" :valid="view.page.valid" />
        <LazyViewsRestartView v-else-if="view.page.kind === 'restart'" :token="view.page.token" :valid="view.page.valid" />
        <LazyViewsNoticeView v-else-if="view.page.kind === 'notice'" :notice-key="view.page.key" />
        <LazyViewsNotFoundView v-else />
      </SiteShell>
    </template>
  </div>
</template>
