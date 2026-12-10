<script setup lang="ts">
import type { FeedbackView } from '~~/shared/view'

// The Prayer.Tools feedback widget (Nuxtinator feedback web component) with
// context about the page it was opened on. `account` is the signed-in
// person's email (null: signed out); left out, the site's /api/me says.
const props = defineProps<{ feedback: FeedbackView, context?: Record<string, string>, account?: string | null }>()
const route = useRoute()
const { t } = useI18n()

const config = computed(() => JSON.stringify({ profile: 'chat-bubble', instanceId: 'fb-1', projectId: props.feedback.projectId, apiBase: props.feedback.apiBase, enabled: true, showByDefault: true, ...(props.feedback.mode ? { mode: props.feedback.mode } : {}) }))

// The component takes no context field, so the page context rides along as
// data attributes on the slot.
const attrs = computed(() => ({
  ...props.context,
  'data-page': route.path,
  'data-browser': navigator.userAgent,
  'title': t('feedback.intro')
}))

// The widget reads its token from `fw-token` when it mounts. `pt-fw-account`
// marks a token this page put there, and for whom.
const TOKEN_KEY = 'fw-token'
const ACCOUNT_KEY = 'pt-fw-account'

// Signs the widget in as the person signed in here, through a one-time code
// the admin app trades for a token, and out again once they sign out.
async function syncSignIn() {
  const account = props.account !== undefined ? props.account : (await fetchMe())?.account?.email ?? null
  const ours = localStorage.getItem(ACCOUNT_KEY)
  if (!account) {
    if (ours) {
      localStorage.removeItem(TOKEN_KEY)
      localStorage.removeItem(ACCOUNT_KEY)
    }
    return
  }
  if (ours === account && localStorage.getItem(TOKEN_KEY)) return
  const { code } = await $fetch<{ code: string }>('/api/feedback-sign-in', { method: 'POST' })
  const { token } = await $fetch<{ token: string }>(`${props.feedback.apiBase}/api/pt/feedback-token`, { method: 'POST', body: { code } })
  localStorage.setItem(TOKEN_KEY, token)
  localStorage.setItem(ACCOUNT_KEY, account)
}

const ready = ref(false)
onMounted(async () => {
  await syncSignIn().catch(() => {})
  ready.value = true
  if (document.querySelector('script[data-pt-feedback]')) return
  const s = document.createElement('script')
  s.src = props.feedback.scriptUrl
  s.defer = true
  s.dataset.ptFeedback = '1'
  document.head.appendChild(s)
})
</script>

<template>
  <div class="feedback-widget-slot" dir="ltr" lang="en" v-bind="attrs">
    <feedback-web-component v-if="ready" :profile-config="config" />
  </div>
</template>
