<script setup lang="ts">
// Changes the site's address ({slug}.<base host>), only while no one has signed up:
// emails link to the address and old links aren't redirected.
import { slugError as localSlugError } from '@prayertools/shared/config'

const props = defineProps<{ slug: string }>()
const open = defineModel<boolean>('open', { default: false })

const { data: meta } = usePtMeta()
const toast = usePtToast()
const value = ref('')
const saving = ref(false)
const lock = ref<{ signups: number, notifyRequests: number } | null>(null)
watch(open, async (o) => {
  if (!o) return
  value.value = props.slug
  lock.value = null
  lock.value = await $fetch<{ signups: number, notifyRequests: number }>('/api/pt/site/slug').catch(() => null)
})

type SlugCheck = { slug: string, available: boolean, reason?: string, suggestion?: string }
const check = ref<SlugCheck | null>(null)
let timer: ReturnType<typeof setTimeout> | undefined
const wanted = computed(() => value.value.trim().toLowerCase())
watch(wanted, (s) => {
  clearTimeout(timer)
  check.value = null
  if (!s || s === props.slug || localSlugError(s)) return
  timer = setTimeout(async () => {
    const res = await $fetch<SlugCheck>('/api/pt/site/slug-check', { query: { slug: s } }).catch(() => null)
    if (res && res.slug === wanted.value) check.value = res
  }, 400)
})
const message = computed(() => {
  const s = wanted.value
  if (!s || s === props.slug) return undefined
  const local = localSlugError(s)
  if (local === 'reserved') return 'This address is reserved.'
  if (local) return 'Use 3–40 lowercase letters, digits and single hyphens.'
  const c = check.value
  if (!c || c.available) return undefined
  if (c.reason === 'taken') return `Taken${c.suggestion ? ` — try ${c.suggestion}` : ''}`
  if (c.reason === 'reserved') return 'This address is reserved.'
  if (c.reason === 'blocked') return 'Please choose another address.'
  return 'Use 3–40 lowercase letters, digits and single hyphens.'
})
const locked = computed(() => !!lock.value && (lock.value.signups > 0 || lock.value.notifyRequests > 0))
const lockTitle = computed(() => {
  const l = lock.value
  if (!l) return ''
  if (l.signups) return `${l.signups.toLocaleString()} ${l.signups === 1 ? 'person has' : 'people have'} signed up`
  return `${l.notifyRequests.toLocaleString()} ${l.notifyRequests === 1 ? 'person asked' : 'people asked'} to hear when the campaign runs again`
})
const ok = computed(() => !!lock.value && !locked.value && !!check.value?.available && check.value.slug === wanted.value)

async function save() {
  if (!ok.value) return
  saving.value = true
  try {
    const res = await $fetch<{ slug: string }>('/api/pt/site/slug', { method: 'PUT', body: { slug: wanted.value } })
    window.location.assign(`/@${res.slug}/site/settings`)
  } catch (err) {
    toast.fail(err, 'Could not change the address')
    saving.value = false
  }
}
</script>

<template>
  <UModal
    v-model:open="open"
    title="Change the site's address"
    :dismissible="!saving"
  >
    <template #body>
      <form
        id="pt-site-address"
        class="space-y-5"
        @submit.prevent="save"
      >
        <UAlert
          v-if="locked"
          color="warning"
          variant="subtle"
          icon="i-lucide-lock"
          :title="lockTitle"
          :description="`The address can't change once people have signed up or asked to be notified: their emails link to ${slug}.${meta?.siteBaseHost ?? ''}.`"
        />
        <UFormField :error="message">
          <template #label>
            New address
            <InfoTip text="Emails use the new address too, unless you set a sending address on the Email page." />
          </template>
          <UInput
            v-model="value"
            class="w-full"
            autofocus
            :disabled="locked"
          >
            <template #trailing>
              <span class="text-xs text-(--ui-text-muted)">.{{ meta?.siteBaseHost }}</span>
            </template>
          </UInput>
        </UFormField>
      </form>
    </template>
    <template #footer>
      <div class="flex justify-end gap-2 w-full">
        <UButton
          :label="locked ? 'Close' : 'Cancel'"
          color="neutral"
          variant="ghost"
          :disabled="saving"
          @click="open = false"
        />
        <UButton
          v-if="!locked"
          type="submit"
          form="pt-site-address"
          label="Change address"
          :loading="saving"
          :disabled="!ok"
        />
      </div>
    </template>
  </UModal>
</template>
