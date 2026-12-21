<script setup lang="ts">
import { brandColor, brandForeground } from '@prayertools/shared/colors'
import type { Me } from '~/composables/useMe'
const props = defineProps<{ page: string }>()
const { site, link, st, campaignLink } = useSite()
const { t } = useI18n()
const mode = useColorMode()
const themeStyle = computed(() => ({
  '--brand-text': brandColor(site.value.brand.color).textColor,
  '--pt-primary-light': brandForeground(site.value.brand.color, '#ffffff'),
  '--pt-primary-dark': brandForeground(site.value.brand.color, '#202c3a')
}))

const nav = computed(() => {
  const items = site.value.campaign?.state === 'upcoming' ? [] : [{ label: t('nav.pray'), icon: 'i-lucide-book-open', to: link('pray') }]
  items.push({ label: t('nav.stats'), icon: 'i-lucide-chart-column', to: link('stats') })
  if (site.value.campaign?.goal === 'coverage') items.push({ label: t('nav.coverage'), icon: 'i-lucide-calendar-days', to: link('coverage') })
  items.push({ label: t('nav.about'), icon: 'i-lucide-info', to: link('about') })
  items.push({ label: t('nav.contact'), icon: 'i-lucide-mail', to: link('contact') })
  return site.value.status === 'archived' ? [] : items
})
const themeItem = computed(() => {
  const dark = mode.value === 'dark'
  return { label: t(dark ? 'theme.light' : 'theme.dark'), icon: dark ? 'i-lucide-sun' : 'i-lucide-moon', onSelect: () => { mode.preference = dark ? 'light' : 'dark' } }
})
const menu = computed(() => [nav.value, [themeItem.value]].filter(group => group.length))

const showShare = computed(() => site.value.status !== 'archived' && props.page !== 'embed')
const showFeedback = computed(() => !!site.value.feedback && props.page !== 'embed' && !site.value.editor)

const route = useRoute()
const feedbackContext = computed(() => ({
  'data-site-id': site.value.orgId,
  'data-site-slug': site.value.slug,
  'data-campaign-id': site.value.campaign?.id ?? '',
  'data-content-day': route.path.match(/\/pray\/(\d+)/)?.[1] ?? '',
  'data-language': site.value.lang
}))
const me = ref<Me | null>(null)
const meReady = ref(false)
const showAccount = computed(() => props.page !== 'embed')
const signInHref = computed(() => `/account/sign-in?return=${encodeURIComponent(route.fullPath.split('#')[0]!)}`)
const adminHref = computed(() => {
  const path = `/@${site.value.slug}/site${site.value.campaign ? `/campaigns/${site.value.campaign.id}` : ''}`
  return `${site.value.myUrl}/admin?to=${encodeURIComponent(path)}`
})
const accountItems = computed(() => [
  [
    { label: t('account.site_times'), icon: 'i-lucide-calendar-clock', to: link('manage', [], { current: true }) },
    { label: t('account.my_account'), icon: 'i-lucide-user', to: site.value.myUrl, external: true },
    ...(me.value?.admin ? [{ label: t('account.manage_campaign'), icon: 'i-lucide-settings', to: adminHref.value, external: true }] : [])
  ],
  [{ label: t('my.sign_out'), icon: 'i-lucide-log-out', onSelect: signOut }]
])

// The landing editor's preview shows the header as a signed-out visitor sees it.
onMounted(async () => {
  if (!showAccount.value) return
  if (!site.value.editor) me.value = await fetchMe()
  meReady.value = true
})

// The landing hero runs under the header, which stays transparent over it until the page scrolls.
// Null until mounted, so a page that loads already scrolled keeps a solid header before hydration.
const overlay = computed(() => props.page === 'landing' || props.page === 'between')
const scrolled = ref<boolean | null>(null)
const onScroll = () => { scrolled.value = window.scrollY > 0 }
onMounted(() => {
  onScroll()
  window.addEventListener('scroll', onScroll, { passive: true })
})
onBeforeUnmount(() => window.removeEventListener('scroll', onScroll))

// `?invite=<referral code>`, from the invite button in emails, opens the share popup with that code on the shared link.
const invitePrompt = ref(false)
const referral = useReferral()
onMounted(() => {
  if (!('invite' in route.query)) return
  const code = route.query.invite
  if (typeof code === 'string' && /^[a-z0-9]{1,20}$/.test(code)) {
    referral.value = code
    // A forwarded link doesn't replace the code this browser already keeps.
    if (!storedReferral(site.value.orgId)) rememberReferral(site.value.orgId, code)
  }
  dropQueryParams('invite')
  if (showShare.value) setTimeout(() => (invitePrompt.value = true), 600)
})

async function signOut() {
  await $fetch('/api/account/sign-out', { method: 'POST' }).catch(() => null)
  window.location.reload()
}
</script>

<template>
  <div class="public-campaign min-h-dvh flex flex-col" :style="themeStyle">
    <a href="#main" class="sr-only focus:not-sr-only focus:absolute focus:top-2 focus:start-2 focus:z-50 focus:bg-white focus:px-3 focus:py-2 focus:rounded">{{ t('a11y.skip') }}</a>
    <div v-if="site.preview && !site.editor" class="bg-amber-100 text-amber-900 text-sm text-center px-4 py-2" role="status">
      {{ site.status === 'draft' ? t('preview.banner') : t('preview.banner_published') }}
    </div>
    <header data-pt-site-header class="sticky top-0 z-40 transition-[background-color,box-shadow]" :class="[overlay && '-mb-15', overlay && scrolled === false ? ['text-(--brand-text)', site.image && !site.image.tint && 'pt-untinted'] : 'brand-bg', scrolled && 'shadow-md']">
      <div class="max-w-5xl mx-auto px-4 h-15 flex items-center gap-1">
        <NuxtLink :to="link()" class="flex items-center gap-3 font-bold text-lg me-auto min-w-0" data-pt-part="logo">
          <img v-if="site.logoUrl" :src="site.logoUrl" alt="" class="h-9 w-auto">
          <span dir="auto" class="truncate">{{ site.name }}</span>
        </NuxtLink>
        <ShareButton v-if="showShare" icon-only />
        <span class="flex" data-pt-part="languages"><LanguageSwitcher /></span>
        <AccountMenu v-if="showAccount" :account="me?.account ?? null" :ready="meReady" :sign-in-href="signInHref" :items="accountItems" />
        <nav :aria-label="t('nav.label')">
          <UDropdownMenu :items="menu" :content="{ align: 'end' }">
            <UButton color="neutral" variant="ghost" icon="i-lucide-menu" :aria-label="t('nav.menu')" :title="t('nav.menu')" class="text-(--brand-text) hover:bg-white/10" />
          </UDropdownMenu>
        </nav>
      </div>
    </header>

    <main id="main" class="flex-1">
      <slot />
    </main>

    <footer class="border-t border-stone-200 bg-white text-sm text-stone-600">
      <div class="max-w-5xl mx-auto px-4 py-8 grid gap-6 sm:grid-cols-3">
        <div>
          <p dir="auto" class="font-semibold text-stone-800">{{ site.name }}</p>
          <ul class="mt-2 space-y-1">
            <li><NuxtLink :to="link('about')" class="underline">{{ t('nav.about') }}</NuxtLink></li>
            <li><NuxtLink :to="link('contact')" class="underline">{{ st('landing.contact.title') }}</NuxtLink></li>
            <li><NuxtLink :to="link('stories')" class="underline">{{ t('stories.share_link') }}</NuxtLink></li>
            <li><a :href="site.myUrl" class="underline">{{ t('footer.my') }}</a></li>
          </ul>
        </div>
        <div v-if="site.pastCampaigns.length">
          <p class="font-semibold text-stone-800">{{ t('footer.past') }}</p>
          <ul class="mt-2 space-y-1">
            <li v-for="c in site.pastCampaigns" :key="c.slug">
              <NuxtLink :to="campaignLink(c.slug)" class="underline">{{ c.name }}</NuxtLink>
            </li>
          </ul>
        </div>
        <div>
          <p>{{ t('footer.powered') }} <a href="https://prayer.tools" class="underline">Prayer.Tools</a></p>
          <p v-if="site.donateUrl" class="mt-2"><a :href="site.donateUrl" class="underline font-medium">{{ t('footer.give') }}</a></p>
          <p class="mt-2 flex gap-4"><a :href="site.privacyUrl" class="underline">{{ t('footer.privacy') }}</a><a :href="site.termsUrl" class="underline">{{ t('footer.terms') }}</a></p>
          <p class="mt-2"><a href="/admin" class="underline">{{ t('footer.team') }}</a></p>
        </div>
      </div>
    </footer>
    <SharePrompt v-model:open="invitePrompt" :title="t('share.prompt_title')" :description="t('share.prompt_body')" />
    <ClientOnly>
      <FeedbackWidget v-if="showFeedback" :feedback="site.feedback!" :context="feedbackContext" />
    </ClientOnly>
  </div>
</template>
