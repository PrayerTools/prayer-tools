<script setup lang="ts">
// Email settings for every email the site sends: how the header and footer
// look, who the emails come from and the signature, beside a live preview.
// Only values someone chose are stored; the colour is the site's.
import { languageFlag } from '@prayertools/shared/languages'
import { DEFAULT_SITE_EMAIL_BANNER } from '@prayertools/shared/email/banner'
import type { EmailBanner, SiteEmailIdentity, TranslatableText } from '@prayertools/shared/db/schema'

definePageMeta({ middleware: 'auth' })

const { data: site, refresh, can } = usePtSite()
const { data: meta } = usePtMeta()
const toast = usePtToast()

const identity = ref<SiteEmailIdentity>({})
function reset() {
  identity.value = { ...(site.value?.site.email_identity ?? {}) }
}

// Compares ignoring key order and empty values, so an untouched form never counts as changed.
function comparable(o: object | null | undefined) {
  const r = (o ?? {}) as Record<string, unknown>
  return JSON.stringify(Object.keys(r).sort().filter(k => r[k] !== undefined && r[k] !== null && r[k] !== '').map(k => [k, r[k]]))
}
const dirty = computed(() => !!site.value && comparable(identity.value) !== comparable(site.value.site.email_identity))
watch(site, (s, prev) => {
  if (!s) return
  if (!prev || comparable(identity.value) === comparable(prev.site.email_identity)) reset()
}, { immediate: true })
useUnsavedGuard(() => dirty.value, reset)

const saving = ref(false)
async function save() {
  saving.value = true
  try {
    await $fetch('/api/pt/site', { method: 'PATCH', body: { email_identity: identity.value } })
    await refresh()
    reset()
    toast.ok('Saved')
  } catch (err) {
    toast.fail(err)
  } finally {
    saving.value = false
  }
}

const bannerItems: { value: EmailBanner, label: string, description: string }[] = [
  { value: 'logo_beside_name', label: 'Logo beside the name', description: 'Logo on the left' },
  { value: 'logo_and_name', label: 'Logo above the name', description: 'Both, centred' },
  { value: 'logo_only', label: 'Logo only', description: 'For a logo that shows the name' },
  { value: 'name_only', label: 'Name only', description: 'No logo' }
]
// The default layout isn't stored, so choosing it clears the choice.
const banner = computed({
  get: () => identity.value.banner ?? DEFAULT_SITE_EMAIL_BANNER,
  set: (v: EmailBanner) => { identity.value = { ...identity.value, banner: v === DEFAULT_SITE_EMAIL_BANNER ? undefined : v } }
})

const siteLogo = computed<string | null>(() => site.value?.site.branding.logo_url ?? null)
const logoUrl = computed(() => identity.value.logo_url || siteLogo.value)
const picking = ref(false)
const cropSrc = ref<string | null>(null)
const cropOpen = computed({
  get: () => !!cropSrc.value,
  set: (v: boolean) => { if (!v) cropSrc.value = null }
})
function picked(a: { url: string }) {
  picking.value = false
  cropSrc.value = a.url
}
function cropped(r: { url: string }) {
  identity.value = { ...identity.value, logo_url: r.url }
}
function useSiteLogo() {
  identity.value = { ...identity.value, logo_url: undefined }
}

const footer = computed({
  get: () => identity.value.footer ?? null,
  set: (v: TranslatableText | null) => { identity.value = { ...identity.value, footer: v ?? undefined } }
})
const signature = computed({
  get: () => identity.value.signature ?? null,
  set: (v: TranslatableText | null) => { identity.value = { ...identity.value, signature: v ?? undefined } }
})

const previewLang = ref('en')
watch(site, (s) => {
  if (s && !s.site.languages.includes(previewLang.value)) previewLang.value = s.site.default_language
}, { immediate: true })
const previewHtml = ref('')
let previewTimer: ReturnType<typeof setTimeout> | undefined
let previewSeq = 0
function loadPreview() {
  clearTimeout(previewTimer)
  previewTimer = setTimeout(async () => {
    if (!site.value || !can('pt.site.manage')) return
    const seq = ++previewSeq
    try {
      const res = await $fetch<{ html: string }>('/api/pt/site/email-preview', { method: 'POST', body: { email_identity: identity.value, language: previewLang.value } })
      if (seq === previewSeq) previewHtml.value = res.html
    } catch {
      // The preview keeps its last good render.
    }
  }, 300)
}
watch([identity, previewLang, () => !!site.value], loadPreview, { deep: true, immediate: true })
onBeforeUnmount(() => clearTimeout(previewTimer))

useHead({ title: 'Email settings' })
</script>

<template>
  <div class="max-w-6xl mx-auto p-4 sm:p-6 space-y-6">
    <MarketingTabs />
    <h1 class="text-2xl font-semibold">
      Email settings
      <InfoTip text="These apply to every email your site sends: reminders, welcome and thank-you emails, and the emails you write." />
    </h1>

    <UAlert
      v-if="site && !can('pt.site.manage')"
      color="neutral"
      variant="subtle"
      icon="i-lucide-lock"
      title="Only the site's owners can change email settings."
    />

    <div
      v-else-if="site"
      class="grid gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,1fr)] items-start"
    >
      <div class="space-y-4">
        <UCard>
          <template #header>
            <h2 class="font-semibold">
              How the top and bottom of your emails look
              <InfoTip text="The header uses your site colour, set on the Landing page." />
            </h2>
          </template>
          <div class="space-y-5">
            <UFormField>
              <template #label>
                Header <InfoTip text="How the logo and name sit at the top of every email. Without a logo, the header shows the name." />
              </template>
              <URadioGroup
                v-model="banner"
                :items="bannerItems"
                variant="card"
                indicator="hidden"
                :ui="{ fieldset: 'grid grid-cols-2 gap-2' }"
              />
            </UFormField>

            <UFormField v-if="banner !== 'logo_only'">
              <template #label>
                Name in the header <InfoTip :text="`Leave empty to use “${site.org.name}”.`" />
              </template>
              <UInput
                v-model="identity.header_name"
                :placeholder="site.org.name"
                maxlength="80"
                class="w-full"
              />
            </UFormField>

            <UFormField v-if="banner !== 'name_only'">
              <template #label>
                Logo <InfoTip text="Your site logo, unless you choose another one for emails." />
              </template>
              <div class="flex flex-wrap items-center gap-3">
                <div
                  class="h-14 min-w-14 px-2 rounded-md flex items-center justify-center"
                  :style="{ backgroundColor: site.brand.color }"
                >
                  <img
                    v-if="logoUrl"
                    :src="logoUrl"
                    alt=""
                    class="h-10 max-w-40 object-contain"
                  >
                  <UIcon
                    v-else
                    name="i-lucide-image"
                    class="size-6 opacity-60"
                    :style="{ color: site.brand.textColor }"
                  />
                </div>
                <UButton
                  size="sm"
                  variant="soft"
                  icon="i-lucide-image"
                  :label="logoUrl ? 'Change' : 'Choose a logo'"
                  @click="picking = true"
                />
                <UButton
                  v-if="identity.logo_url"
                  size="sm"
                  variant="ghost"
                  color="neutral"
                  icon="i-lucide-x"
                  :label="siteLogo ? 'Use the site logo' : 'Remove'"
                  @click="useSiteLogo"
                />
                <span
                  v-else-if="siteLogo"
                  class="text-sm text-(--ui-text-muted)"
                >
                  The site logo
                </span>
              </div>
            </UFormField>

            <PtTranslatableInput
              v-model="footer"
              :languages="site.site.languages"
              :default-language="site.site.default_language"
              label="Footer"
              help="Small print at the bottom of every email, such as who sends it or a postal address."
              multiline
            />
          </div>
        </UCard>

        <UCard>
          <template #header>
            <h2 class="font-semibold">
              Who your emails come from
              <InfoTip>
                <p>How reminders and site emails appear in people's inboxes. They are sent from a Prayer.Tools address with your site's name, and replies go to you.</p>
                <p>Sending from your own domain (with DKIM/SPF records) is planned; for now all mail uses the Prayer.Tools domain so bounces and complaints are tracked.</p>
              </InfoTip>
            </h2>
          </template>
          <div class="space-y-5">
            <div class="grid sm:grid-cols-2 gap-4">
              <UFormField>
                <template #label>
                  From name <InfoTip :text="`Leave empty to use “${site.org.name}”.`" />
                </template>
                <UInput
                  v-model="identity.from_name"
                  :placeholder="site.org.name"
                  maxlength="80"
                  class="w-full"
                />
              </UFormField>
              <UFormField>
                <template #label>
                  Sending address <InfoTip text="Before the @ of the Prayer.Tools sending domain." />
                </template>
                <UInput
                  v-model="identity.from_local"
                  :placeholder="site.org.slug"
                  class="w-full font-mono"
                />
              </UFormField>
              <UFormField class="sm:col-span-2">
                <template #label>
                  Reply-to address <InfoTip :text="site.inboxAddress ? `Leave empty to get replies in this site's inbox (${site.inboxAddress}).` : 'Replies to your emails go here.'" />
                </template>
                <UInput
                  v-model="identity.reply_to"
                  type="email"
                  :placeholder="site.inboxAddress ?? 'you@example.com'"
                  class="w-full"
                />
              </UFormField>
            </div>
            <PtTranslatableInput
              v-model="signature"
              :languages="site.site.languages"
              :default-language="site.site.default_language"
              label="Email signature"
              help="Added to the end of your emails, in each language."
              multiline
            />
          </div>
        </UCard>
      </div>

      <UCard
        class="lg:sticky lg:top-4"
        :ui="{ body: 'p-0 sm:p-0' }"
      >
        <template #header>
          <div class="flex items-center justify-between gap-2">
            <h2 class="font-semibold">
              Preview
              <InfoTip text="A welcome email with your unsaved changes. To get one in your inbox, save and use Test emails & push." />
            </h2>
            <USelect
              v-if="site.site.languages.length > 1"
              v-model="previewLang"
              :items="site.site.languages.map(l => ({ label: languageName(meta, l), value: l, icon: languageFlag(l) }))"
              :icon="languageFlag(previewLang)"
              size="sm"
              class="w-40"
            />
          </div>
        </template>
        <iframe
          :srcdoc="previewHtml"
          title="Preview of a welcome email"
          sandbox=""
          class="w-full h-[680px] block rounded-b-lg bg-[#f4f4f5]"
        />
      </UCard>

      <SaveBar
        class="lg:col-span-2"
        :dirty="dirty"
        :saving="saving"
        label="Save email settings"
        @save="save"
        @discard="reset"
      />
    </div>

    <PtImagePicker
      :open="picking"
      :language="site?.site.default_language"
      crop-next
      alt-optional
      @update:open="(v: boolean) => { if (!v) picking = false }"
      @select="picked"
    />
    <PtCropModal
      v-model:open="cropOpen"
      :src="cropSrc"
      use="logo"
      @done="cropped"
    />
  </div>
</template>
