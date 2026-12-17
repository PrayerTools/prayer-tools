<script setup lang="ts">
// Changes the site's address ({slug}.<base host>). Links to the old address
// redirect to the new one, and the admin pages reload under the new /@slug.
import { slugError as localSlugError } from '@prayertools/shared/config'

const props = defineProps<{ slug: string }>()
const open = defineModel<boolean>('open', { default: false })

const { data: meta } = usePtMeta()
const toast = usePtToast()
const value = ref('')
const saving = ref(false)
watch(open, (o) => {
  if (o) value.value = props.slug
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
    const res = await $fetch<SlugCheck>('/api/pt/sites/slug-check', { query: { slug: s } }).catch(() => null)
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
const ok = computed(() => !!check.value?.available && check.value.slug === wanted.value)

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
        <UFormField :error="message">
          <template #label>
            New address
            <InfoTip>
              <p>Links to {{ slug }}.{{ meta?.siteBaseHost }} keep working: they go to the new address.</p>
              <p>Emails use the new address too, unless you set a sending address on the Email page.</p>
            </InfoTip>
          </template>
          <UInput
            v-model="value"
            class="w-full"
            autofocus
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
          label="Cancel"
          color="neutral"
          variant="ghost"
          :disabled="saving"
          @click="open = false"
        />
        <UButton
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
