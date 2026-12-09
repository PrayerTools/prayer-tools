<script setup lang="ts">
// Public: reached from the unsubscribe link in a site email. No login.
definePageMeta({ layout: false, tenantExempt: true })

const route = useRoute()
const token = String(route.params.token ?? '')
const info = ref<{ test: boolean, address: string, sites: { id: string, name: string }[], lists: string[] } | null>(null)
const state = ref<'loading' | 'ready' | 'invalid' | 'done' | 'error'>('loading')

onMounted(async () => {
  try {
    info.value = await $fetch('/api/marketing/unsubscribe/info', { query: { token } })
    state.value = 'ready'
  } catch {
    state.value = 'invalid'
  }
})

async function confirm() {
  try {
    await $fetch('/api/marketing/unsubscribe', { method: 'POST', body: { token } })
    state.value = 'done'
  } catch {
    state.value = 'error'
  }
}

function joinNames(names: string[]): string {
  return names.length <= 1 ? (names[0] ?? '') : `${names.slice(0, -1).join(', ')} and ${names[names.length - 1]}`
}

const siteNames = computed(() => joinNames(info.value?.sites.map(s => s.name) ?? []) || 'this site')
const listNames = computed(() => joinNames(info.value?.lists ?? []))
</script>

<template>
  <div class="min-h-screen flex items-center justify-center bg-(--ui-bg-muted) p-4">
    <UCard class="w-full max-w-md">
      <div
        v-if="state === 'loading'"
        class="flex justify-center py-6"
      >
        <UIcon
          name="i-lucide-loader-circle"
          class="size-6 animate-spin"
        />
      </div>
      <div
        v-else-if="state === 'invalid'"
        class="space-y-2"
      >
        <h1 class="text-lg font-semibold">
          This link doesn't work
        </h1>
        <p class="text-sm text-(--ui-text-muted)">
          It may have expired, or been cut off by your email program. Try the unsubscribe link in a recent email again.
        </p>
      </div>
      <div
        v-else-if="info?.test"
        class="space-y-2"
      >
        <h1 class="text-lg font-semibold">
          This was a test email
        </h1>
        <p class="text-sm text-(--ui-text-muted)">
          Links in test emails don't change anyone's settings.
        </p>
      </div>
      <div
        v-else-if="state === 'ready'"
        class="space-y-4"
      >
        <template v-if="listNames">
          <h1 class="text-lg font-semibold">
            Unsubscribe from {{ listNames }}?
          </h1>
          <p class="text-sm text-(--ui-text-muted)">
            {{ info?.address }} will no longer get {{ listNames }}. Other emails you signed up for and your prayer reminders don't change.
          </p>
        </template>
        <template v-else>
          <h1 class="text-lg font-semibold">
            Stop emails from {{ siteNames }}?
          </h1>
          <p class="text-sm text-(--ui-text-muted)">
            {{ info?.address }} will no longer get news and updates from {{ siteNames }}. Your prayer reminders don't change.
          </p>
        </template>
        <UButton
          label="Unsubscribe"
          block
          @click="confirm"
        />
      </div>
      <div
        v-else-if="state === 'done'"
        class="space-y-2"
      >
        <h1 class="text-lg font-semibold">
          You're unsubscribed
        </h1>
        <p
          v-if="listNames"
          class="text-sm text-(--ui-text-muted)"
        >
          You won't get {{ listNames }} any more. Other emails you signed up for and your prayer reminders continue as before.
        </p>
        <p
          v-else
          class="text-sm text-(--ui-text-muted)"
        >
          You won't get news and updates from {{ siteNames }} any more. Your prayer reminders continue as before.
        </p>
      </div>
      <UAlert
        v-else
        color="error"
        variant="soft"
        description="Something went wrong. Please try again in a moment."
      />
    </UCard>
  </div>
</template>
