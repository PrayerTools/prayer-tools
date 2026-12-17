<script setup lang="ts">
import type { MarketingDraft, MarketingLanguage, MarketingStep, MarketingVariable, MarketingVersion, MarketingVersions } from '../utils/marketing-ui'
import { marketingEmptyVersion, marketingErrorMessage, marketingHasText } from '../utils/marketing-ui'
import { applyTexts, extractTexts, untranslatedCount, type TextPieces } from '../../lib/builder-content'
import type { TiptapDoc } from '../../lib/types'

interface MarketingPreview { subject: string, preheader?: string, html: string, lang: string }

const props = withDefaults(defineProps<{
  languages: MarketingLanguage[]
  variables: MarketingVariable[]
  preview: (lang: string) => Promise<MarketingPreview>
  sendTest: (lang: string, to?: string[]) => Promise<string>
  // Where templates come from (default: the active org's) and whether this
  // composer can save one.
  loadTemplates?: () => Promise<{ builtin: MarketingTemplate[], templates: MarketingTemplate[] }>
  canSaveTemplate?: boolean
  // The org's testers; with them "Send a test" lets the user choose who gets it.
  testers?: () => Promise<{ id: string, name: string, address: string, self: boolean }[]>
  translateHeaders?: Record<string, string>
  // How many of the chosen audience's people read each language.
  audienceLanguages?: Record<string, number>
  disabled?: boolean
  // 'builder' writes in the drag-and-drop builder: one design, translated words.
  editor?: 'template' | 'builder'
  // Shows one step of a stepped draft; without it the whole composer shows at once.
  step?: MarketingStep
}>(), { translateHeaders: () => ({}), audienceLanguages: () => ({}), disabled: false, canSaveTemplate: true, editor: 'template' })

const draft = defineModel<MarketingDraft>({ required: true })
const toast = useToast()
const confirmAction = useConfirm()
const appConfig = useAppConfig() as { marketing?: { translateEndpoint?: string } }

const active = ref(draft.value.source_language)

const ordered = computed(() => {
  const src = props.languages.find(l => l.code === draft.value.source_language)
  return [...(src ? [src] : []), ...props.languages.filter(l => l.code !== draft.value.source_language)]
})

const sourceItems = computed(() => props.languages.map(l => ({ label: l.label, value: l.code, icon: l.icon })))

watch([() => draft.value.source_language, () => draft.value.versions], ([lang]) => {
  if (!draft.value.versions[lang]) draft.value.versions = { ...draft.value.versions, [lang]: marketingEmptyVersion() }
}, { immediate: true })

function complete(lang: string): boolean {
  const v = draft.value.versions[lang]
  if (!v || !v.subject.trim() || !marketingHasText(v.content)) return false
  return !isBuilder.value || lang === draft.value.source_language || toTranslate(lang) === 0
}

// ── Builder: one design, translated words ───────────────────────────────────
const isBuilder = computed(() => props.editor === 'builder')
const design = computed(() => draft.value.versions[draft.value.source_language]?.content as unknown as TiptapDoc | undefined)

// Words of the design a translation hasn't changed yet.
function toTranslate(lang: string): number {
  return untranslatedCount(design.value, draft.value.versions[lang]?.texts as TextPieces | undefined)
}

// A translation's document: the design with its words in.
function translationOf(lang: string): MarketingVersion['content'] {
  return applyTexts(design.value ?? { type: 'doc', content: [] }, (draft.value.versions[lang]?.texts ?? {}) as TextPieces) as unknown as MarketingVersion['content']
}

// Keeps the words the translator changed (and any changed before), and the
// document they make.
function setTranslation(lang: string, doc: MarketingVersion['content']) {
  const v = draft.value.versions[lang]
  if (!v || !design.value) return
  const source = extractTexts(design.value)
  const edited = extractTexts(doc as unknown as TiptapDoc)
  const before = (v.texts ?? {}) as TextPieces
  const texts: TextPieces = {}
  for (const [k, piece] of Object.entries(edited)) {
    if (k in source && (k in before || JSON.stringify(piece) !== JSON.stringify(source[k]))) texts[k] = piece
  }
  draft.value.versions = { ...draft.value.versions, [lang]: { ...v, texts, content: applyTexts(design.value, texts) as unknown as MarketingVersion['content'] } }
}

// Changing the design rebuilds every translation from it.
watch(design, (d) => {
  if (!isBuilder.value || !d) return
  const versions = { ...draft.value.versions }
  let changed = false
  for (const [lang, v] of Object.entries(versions)) {
    if (lang === draft.value.source_language || !v.texts) continue
    versions[lang] = { ...v, content: applyTexts(d, v.texts as TextPieces) as unknown as MarketingVersion['content'] }
    changed = true
  }
  if (changed) draft.value.versions = versions
}, { deep: true })

const translationDoc = ref<MarketingVersion['content']>({ type: 'doc', content: [] })

function started(lang: string): boolean {
  const v = draft.value.versions[lang]
  return !!v && (!!v.subject.trim() || !!v.preheader?.trim() || marketingHasText(v.content))
}

// A language gets a tab once it is added; saved drafts show the ones with any text.
const added = ref<string[]>([])
const tabLanguages = computed(() => ordered.value.filter(l => l.code === draft.value.source_language || added.value.includes(l.code) || started(l.code)))

const tabs = computed(() => tabLanguages.value.map(l => ({
  label: l.code === draft.value.source_language ? `${l.label} (source)` : l.label,
  value: l.code,
  icon: l.icon ?? 'i-lucide-languages',
  badge: l.code === draft.value.source_language || complete(l.code)
    ? undefined
    : { label: isBuilder.value && toTranslate(l.code) ? `${toTranslate(l.code)} to translate` : 'Not finished', color: 'neutral' as const, variant: 'subtle' as const }
})))

function people(n: number) {
  return `${n.toLocaleString()} ${n === 1 ? 'person' : 'people'}`
}

const addItems = computed(() => {
  const shownCodes = new Set(tabLanguages.value.map(l => l.code))
  const rest = props.languages.filter(l => !shownCodes.has(l.code))
  const count = (code: string) => props.audienceLanguages[code] ?? 0
  const item = (l: MarketingLanguage) => ({ label: l.label, icon: l.icon, description: count(l.code) ? people(count(l.code)) : undefined, onSelect: () => addLanguage(l.code) })
  const inAudience = rest.filter(l => count(l.code)).sort((a, b) => count(b.code) - count(a.code))
  const others = rest.filter(l => !count(l.code))
  if (!inAudience.length) return [others.map(item)]
  return [
    [{ type: 'label' as const, label: 'Read by people in this audience' }, ...inAudience.map(item)],
    ...(others.length ? [[{ type: 'label' as const, label: 'Other languages' }, ...others.map(item)]] : [])
  ]
})

function addLanguage(code: string) {
  if (!draft.value.versions[code]) {
    const version = isBuilder.value ? { subject: '', preheader: '', texts: {}, content: translationOf(code) } : marketingEmptyVersion()
    draft.value.versions = { ...draft.value.versions, [code]: version }
  }
  if (!added.value.includes(code)) added.value = [...added.value, code]
  active.value = code
}

async function removeLanguage(code: string) {
  const label = props.languages.find(l => l.code === code)?.label ?? code
  if (started(code) && !await confirmAction({ title: `Remove the ${label} version?`, description: `Its text is deleted, and people who read ${label} get the ${sourceLabel.value} version.`, confirmLabel: 'Remove', color: 'error' })) return
  draft.value.versions = Object.fromEntries(Object.entries(draft.value.versions).filter(([lang]) => lang !== code))
  added.value = added.value.filter(c => c !== code)
  active.value = draft.value.source_language
}

watch(() => draft.value.source_language, (lang) => {
  if (!props.languages.some(l => l.code === active.value)) active.value = lang
})
watch(() => props.languages, (langs) => {
  if (!langs.some(l => l.code === active.value)) active.value = draft.value.source_language
})

// The details step edits the source language; translations are written on the content step.
const shown = computed(() => props.step === 'details' ? draft.value.source_language : active.value)
const current = computed(() => draft.value.versions[shown.value] ?? marketingEmptyVersion())
const currentDir = computed(() => props.languages.find(l => l.code === shown.value)?.dir ?? 'ltr')

// The translation tab edits its own copy of the document; edits flow back as words.
watch([shown, isBuilder], ([lang]) => {
  if (isBuilder.value && lang !== draft.value.source_language) translationDoc.value = translationOf(lang)
}, { immediate: true })
watch(translationDoc, (doc) => {
  if (isBuilder.value && shown.value !== draft.value.source_language) setTranslation(shown.value, doc)
}, { deep: true })
const sourceLabel = computed(() => props.languages.find(l => l.code === draft.value.source_language)?.label ?? draft.value.source_language)

// ── AI translate ────────────────────────────────────────────────────────────
const translateAvailable = ref(false)
watch(() => props.translateHeaders, async (headers) => {
  const endpoint = appConfig.marketing?.translateEndpoint
  try {
    translateAvailable.value = !!endpoint && !!(await $fetch<{ available: boolean }>(endpoint, { headers })).available
  } catch {
    translateAvailable.value = false
  }
}, { immediate: true, deep: true })

const translating = ref(false)
async function translate() {
  const src = draft.value.versions[draft.value.source_language]
  if (!src || !appConfig.marketing?.translateEndpoint) return
  translating.value = true
  try {
    if (isBuilder.value && design.value) {
      await translateWords(src)
      return
    }
    const endpoint = appConfig.marketing.translateEndpoint
    const base = { from: draft.value.source_language, to: active.value }
    const [doc, texts] = await Promise.all([
      $fetch<{ doc: MarketingVersion['content'] }>(endpoint, { method: 'POST', body: { ...base, doc: src.content }, headers: props.translateHeaders }),
      $fetch<{ texts: string[] }>(endpoint, { method: 'POST', body: { ...base, texts: [src.subject || ' ', src.preheader || ' '] }, headers: props.translateHeaders })
    ])
    draft.value.versions = {
      ...draft.value.versions,
      [active.value]: { subject: (texts.texts[0] ?? '').trim(), preheader: (texts.texts[1] ?? '').trim(), content: doc.doc }
    }
    toast.add({ title: 'Translated. Please read it through before sending.', icon: 'i-lucide-languages', color: 'success' })
  } catch (err) {
    toast.add({ title: 'Translation failed', description: marketingErrorMessage(err), color: 'warning' })
  } finally {
    translating.value = false
  }
}

// A builder email's translation: the design's text blocks through the document
// translator (which keeps every block and its id), its blocks' text fields as
// plain texts.
async function translateWords(src: MarketingVersion) {
  const endpoint = appConfig.marketing!.translateEndpoint!
  const base = { from: draft.value.source_language, to: active.value }
  const pieces = extractTexts(design.value)
  const fieldKeys = Object.keys(pieces).filter(k => k.includes('.'))
  const [doc, texts] = await Promise.all([
    $fetch<{ doc: TiptapDoc }>(endpoint, { method: 'POST', body: { ...base, doc: design.value }, headers: props.translateHeaders }),
    $fetch<{ texts: string[] }>(endpoint, { method: 'POST', body: { ...base, texts: [src.subject || ' ', src.preheader || ' ', ...fieldKeys.map(k => String(pieces[k]))] }, headers: props.translateHeaders })
  ])
  const translated: TextPieces = {}
  for (const [k, piece] of Object.entries(extractTexts(doc.doc))) if (!k.includes('.') && k in pieces) translated[k] = piece
  fieldKeys.forEach((k, i) => {
    const t = (texts.texts[i + 2] ?? '').trim()
    if (t) translated[k] = t
  })
  draft.value.versions = {
    ...draft.value.versions,
    [active.value]: { subject: (texts.texts[0] ?? '').trim(), preheader: (texts.texts[1] ?? '').trim(), texts: translated, content: applyTexts(design.value!, translated) as unknown as MarketingVersion['content'] }
  }
  translationDoc.value = translationOf(active.value)
  toast.add({ title: 'Translated. Please read it through before sending.', icon: 'i-lucide-languages', color: 'success' })
}

// ── Preview and test ────────────────────────────────────────────────────────
const previewOpen = ref(false)
const previewing = ref(false)
const previewData = ref<MarketingPreview | null>(null)
let previewRequest = 0
async function loadPreview(): Promise<boolean> {
  const request = ++previewRequest
  previewing.value = true
  try {
    const data = await props.preview(active.value)
    if (request === previewRequest) previewData.value = data
    return true
  } catch (err) {
    toast.add({ title: 'Preview failed', description: marketingErrorMessage(err), color: 'error' })
    return false
  } finally {
    if (request === previewRequest) previewing.value = false
  }
}
async function openPreview() {
  if (await loadPreview()) previewOpen.value = true
}
// The review step shows the preview on the page, for the language tab in view.
watch([() => props.step, active, () => draft.value.versions], ([step]) => {
  if (step === 'review') loadPreview()
}, { immediate: true })

const testing = ref(false)
const testOpen = ref(false)
const activeLabel = computed(() => props.languages.find(l => l.code === active.value)?.label ?? active.value)
async function test() {
  if (props.testers) {
    testOpen.value = true
    return
  }
  testing.value = true
  try {
    const to = await props.sendTest(active.value)
    toast.add({ title: `Test sent to ${to}`, icon: 'i-lucide-send', color: 'success' })
  } catch (err) {
    toast.add({ title: 'Test failed', description: marketingErrorMessage(err), color: 'error' })
  } finally {
    testing.value = false
  }
}

// ── Templates ───────────────────────────────────────────────────────────────
interface MarketingTemplate { id?: string, key?: string, name: string, description?: string, versions: MarketingVersions, source_language: string, editor?: string | null }
const templatesOpen = ref(false)
const builtinTemplates = ref<MarketingTemplate[]>([])
const templates = ref<MarketingTemplate[]>([])
const saveOpen = ref(false)
const templateName = ref('')
const savingTemplate = ref(false)

async function openTemplates() {
  try {
    const res = props.loadTemplates
      ? await props.loadTemplates()
      : await $fetch<{ builtin: MarketingTemplate[], templates: MarketingTemplate[] }>('/api/marketing/templates')
    builtinTemplates.value = res.builtin
    templates.value = isBuilder.value ? res.templates : res.templates.filter(t => t.editor !== 'builder')
    templatesOpen.value = true
  } catch (err) {
    toast.add({ title: 'Could not load templates', description: marketingErrorMessage(err), color: 'error' })
  }
}

function useTemplate(t: MarketingTemplate) {
  const codes = props.languages.map(l => l.code)
  const versions: MarketingVersions = {}
  for (const [lang, v] of Object.entries(t.versions)) if (codes.includes(lang)) versions[lang] = v
  const source = codes.includes(t.source_language) ? t.source_language : draft.value.source_language
  if (!versions[source]) versions[source] = t.versions[t.source_language] ?? marketingEmptyVersion()
  draft.value = { ...draft.value, versions, source_language: source }
  active.value = source
  templatesOpen.value = false
  toast.add({ title: `Started from "${t.name}"`, color: 'success' })
}

async function saveTemplate() {
  savingTemplate.value = true
  try {
    await $fetch('/api/marketing/templates', { method: 'POST', body: { name: templateName.value, versions: draft.value.versions, source_language: draft.value.source_language, editor: props.editor } })
    saveOpen.value = false
    toast.add({ title: 'Saved to the templates', icon: 'i-lucide-bookmark', color: 'success' })
  } catch (err) {
    toast.add({ title: 'Could not save the template', description: marketingErrorMessage(err), color: 'error' })
  } finally {
    savingTemplate.value = false
  }
}
</script>

<template>
  <div class="marketing-composer space-y-4">
    <div
      v-if="!step || step === 'details'"
      class="flex flex-wrap items-end gap-3"
    >
      <UFormField
        label="Written in"
        class="w-56"
      >
        <USelect
          v-model="draft.source_language"
          :items="sourceItems"
          :icon="languages.find(l => l.code === draft.source_language)?.icon"
          :disabled="disabled"
          class="w-full"
        />
      </UFormField>
      <div class="flex-1" />
      <UButton
        v-if="!disabled"
        label="Start from a template"
        icon="i-lucide-layout-template"
        color="neutral"
        variant="ghost"
        @click="openTemplates"
      />
      <UButton
        v-if="!step && props.canSaveTemplate"
        label="Save as template"
        icon="i-lucide-bookmark-plus"
        color="neutral"
        variant="ghost"
        :disabled="!complete(draft.source_language)"
        @click="templateName = draft.versions[draft.source_language]?.subject ?? ''; saveOpen = true"
      />
    </div>

    <div
      v-if="!step || (step !== 'details' && languages.length > 1)"
      class="flex items-end gap-2"
    >
      <UTabs
        v-model="active"
        :items="tabs"
        :content="false"
        variant="link"
        class="min-w-0 flex-1"
        :ui="{ list: 'overflow-x-auto' }"
      />
      <UDropdownMenu
        v-if="!disabled && addItems.some(g => g.length)"
        :items="addItems"
        :content="{ align: 'end' }"
      >
        <UButton
          label="Add language"
          icon="i-lucide-plus"
          color="neutral"
          variant="ghost"
          size="sm"
          class="mb-1"
        />
      </UDropdownMenu>
    </div>

    <div
      v-if="step !== 'review'"
      :key="shown"
      class="marketing-composer-edit space-y-3"
    >
      <div
        v-if="shown !== draft.source_language"
        class="flex flex-wrap items-center gap-2 text-sm text-(--ui-text-muted)"
      >
        <UButton
          v-if="!disabled && translateAvailable"
          label="AI translate"
          icon="i-lucide-languages"
          variant="soft"
          size="sm"
          :loading="translating"
          :disabled="!complete(draft.source_language)"
          @click="translate"
        />
        <span>Leave this language empty and its readers get the {{ sourceLabel }} version.</span>
        <UButton
          v-if="!disabled"
          label="Remove language"
          icon="i-lucide-trash-2"
          color="neutral"
          variant="ghost"
          size="sm"
          class="ms-auto"
          @click="removeLanguage(shown)"
        />
      </div>
      <template v-if="step !== 'content' || shown !== draft.source_language">
        <UFormField label="Subject">
          <UInput
            v-model="current.subject"
            :dir="currentDir"
            :disabled="disabled"
            :maxlength="200"
            class="w-full"
          />
        </UFormField>
        <UFormField
          label="Preview text"
          help="Shown after the subject in most inboxes."
        >
          <UInput
            v-model="current.preheader"
            :dir="currentDir"
            :disabled="disabled"
            :maxlength="200"
            class="w-full"
          />
        </UFormField>
      </template>
      <template v-if="step !== 'details' && isBuilder">
        <MarketingBuilder
          v-if="shown === draft.source_language"
          v-model="current.content"
          :variables="variables"
          :dir="currentDir"
          :class="disabled ? 'pointer-events-none opacity-70' : ''"
        />
        <template v-else>
          <p class="text-sm text-(--ui-text-muted)">
            The layout follows the {{ sourceLabel }} version: change the words here.
            <span v-if="toTranslate(shown)">{{ toTranslate(shown) }} still in {{ sourceLabel }}; until they're done, readers get the {{ sourceLabel }} version.</span>
          </p>
          <MarketingBuilder
            :key="`translate-${shown}`"
            v-model="translationDoc"
            locked
            :dir="currentDir"
            :class="disabled ? 'pointer-events-none opacity-70' : ''"
          />
        </template>
      </template>
      <MarketingEditor
        v-else-if="step !== 'details'"
        v-model="current.content"
        :variables="variables"
        :dir="currentDir"
        :lang="active"
        :disabled="disabled"
      />
    </div>

    <div
      v-if="step === 'review'"
      class="rounded-lg border border-(--ui-border) overflow-hidden"
    >
      <div class="px-4 py-3 border-b border-(--ui-border)">
        <p class="font-medium">
          {{ previewData?.subject || 'No subject' }} <InfoTip text="Placeholders show sample values. The footer shows the site's unsubscribe link." />
        </p>
        <p
          v-if="previewData?.preheader"
          class="text-sm text-(--ui-text-muted) truncate"
        >
          {{ previewData.preheader }}
        </p>
      </div>
      <iframe
        v-if="previewData"
        :srcdoc="previewData.html"
        sandbox=""
        title="Email preview"
        class="block w-full h-[70vh] bg-white"
      />
      <USkeleton
        v-else
        class="h-[70vh] w-full rounded-none"
      />
    </div>

    <div
      v-if="!step || step === 'review'"
      class="flex flex-wrap gap-2"
    >
      <UButton
        v-if="!step"
        label="Preview"
        icon="i-lucide-eye"
        color="neutral"
        variant="outline"
        :loading="previewing"
        @click="openPreview"
      />
      <UButton
        :label="props.testers ? 'Send a test' : 'Send me a test'"
        icon="i-lucide-send"
        color="neutral"
        variant="outline"
        :loading="testing"
        :disabled="!complete(draft.source_language)"
        @click="test"
      />
      <MarketingTestModal
        v-if="props.testers"
        v-model:open="testOpen"
        :load="props.testers"
        :send="to => props.sendTest(active, to)"
        :language="activeLabel"
      />
      <UButton
        v-if="step && props.canSaveTemplate"
        label="Save as template"
        icon="i-lucide-bookmark-plus"
        color="neutral"
        variant="outline"
        :disabled="!complete(draft.source_language)"
        @click="templateName = draft.versions[draft.source_language]?.subject ?? ''; saveOpen = true"
      />
    </div>

    <UModal
      v-model:open="previewOpen"
      :title="previewData?.subject || 'Preview'"
      description="Placeholders show sample values. The footer shows the site's unsubscribe link."
      :ui="{ content: 'max-w-3xl' }"
    >
      <template #body>
        <iframe
          v-if="previewData"
          :srcdoc="previewData.html"
          sandbox=""
          title="Email preview"
          class="w-full h-[70vh] rounded border border-(--ui-border) bg-white"
        />
      </template>
    </UModal>

    <UModal
      v-model:open="templatesOpen"
      title="Start from a template"
    >
      <template #body>
        <div class="space-y-4">
          <template v-if="builtinTemplates.length">
            <USeparator label="Built-in" />
            <ul class="divide-y divide-(--ui-border)">
              <li
                v-for="t in builtinTemplates"
                :key="t.key"
                class="flex items-center justify-between gap-2 py-2"
              >
                <div class="min-w-0">
                  <p class="font-medium truncate">
                    {{ t.name }} <UBadge
                      label="Built-in"
                      color="neutral"
                      variant="subtle"
                      size="sm"
                    />
                  </p>
                  <p class="text-xs text-(--ui-text-muted) truncate">
                    {{ t.description ?? t.versions[t.source_language]?.subject }}
                  </p>
                </div>
                <UButton
                  label="Use"
                  size="sm"
                  @click="useTemplate(t)"
                />
              </li>
            </ul>
          </template>
          <USeparator label="Saved by your team" />
          <p
            v-if="!templates.length"
            class="text-sm text-(--ui-text-muted)"
          >
            None yet. Use "Save as template" on an email to add one.
          </p>
          <ul class="divide-y divide-(--ui-border)">
            <li
              v-for="t in templates"
              :key="t.id"
              class="flex items-center justify-between gap-2 py-2"
            >
              <div class="min-w-0">
                <p class="font-medium truncate">
                  {{ t.name }}
                </p>
                <p class="text-xs text-(--ui-text-muted) truncate">
                  {{ t.versions[t.source_language]?.subject }}
                </p>
              </div>
              <UButton
                label="Use"
                size="sm"
                @click="useTemplate(t)"
              />
            </li>
          </ul>
        </div>
      </template>
    </UModal>

    <UModal
      v-model:open="saveOpen"
      title="Save as template"
    >
      <template #body>
        <UFormField label="Template name">
          <UInput
            v-model="templateName"
            class="w-full"
            :maxlength="120"
          />
        </UFormField>
      </template>
      <template #footer>
        <div class="flex justify-end gap-2 w-full">
          <UButton
            label="Cancel"
            color="neutral"
            variant="ghost"
            @click="saveOpen = false"
          />
          <UButton
            label="Save"
            :loading="savingTemplate"
            :disabled="!templateName.trim()"
            @click="saveTemplate"
          />
        </div>
      </template>
    </UModal>
  </div>
</template>
