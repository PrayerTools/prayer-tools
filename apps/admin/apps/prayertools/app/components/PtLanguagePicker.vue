<script setup lang="ts">
// The languages a site runs in and its default. Each of the site's languages is
// a row, and so is each `suggested` language; clicking one switches it on or
// off, and an enabled translated language has a second half that makes it the
// default. Other languages are added from the menu, translated ones first and
// each group alphabetical;
// content-only languages can't be the default.

const languages = defineModel<string[]>({ required: true })
const defaultLanguage = defineModel<string>('default', { required: true })
const props = defineProps<{ disabled?: boolean, suggested?: readonly string[] }>()

const { data: meta } = usePtMeta()
const uiLanguages = computed(() => meta.value?.uiLanguages ?? [])
const byCode = computed(() => new Map((meta.value?.languages ?? []).map(l => [l.code, l])))

// A language stays listed once shown, even when unticked, so a mis-click can be undone.
const shown = ref<string[]>([])
watch(languages, (codes) => {
  for (const c of [...codes, ...(props.suggested ?? [])]) if (!shown.value.includes(c)) shown.value.push(c)
}, { immediate: true })

const rows = computed(() => shown.value.map(code => ({
  code,
  name: byCode.value.get(code)?.name ?? code,
  native: byCode.value.get(code)?.native,
  translated: uiLanguages.value.includes(code),
  selected: languages.value.includes(code),
  isDefault: code === defaultLanguage.value
})))

interface AddItem { label: string, value?: string, type?: 'label' }

const addItems = computed<AddItem[][]>(() => {
  const rest = (meta.value?.languages ?? [])
    .filter(l => !shown.value.includes(l.code))
    .sort((a, b) => a.name.localeCompare(b.name, 'en'))
  const item = (l: { code: string, name: string, native: string }): AddItem => ({ label: `${l.name} — ${l.native}`, value: l.code })
  const translated = rest.filter(l => uiLanguages.value.includes(l.code)).map(item)
  const other = rest.filter(l => !uiLanguages.value.includes(l.code)).map(item)
  return [
    ...(translated.length ? [[{ type: 'label' as const, label: 'Translated' }, ...translated]] : []),
    ...(other.length ? [[{ type: 'label' as const, label: 'Content only' }, ...other]] : [])
  ]
})

function toggle(code: string, on: boolean) {
  if (on && !languages.value.includes(code)) languages.value = [...languages.value, code]
  if (!on) languages.value = languages.value.filter(c => c !== code)
}
function makeDefault(code: string) {
  if (!uiLanguages.value.includes(code)) return
  toggle(code, true)
  defaultLanguage.value = code
}

const adding = ref<string | undefined>()
watch(adding, (code) => {
  if (!code) return
  toggle(code, true)
  nextTick(() => {
    adding.value = undefined
  })
})
</script>

<template>
  <div class="space-y-3">
    <div class="grid sm:grid-cols-2 gap-2">
      <div
        v-for="r in rows"
        :key="r.code"
        class="flex rounded-lg border select-none"
        :class="r.selected ? 'border-(--ui-primary) bg-(--ui-primary)/5' : 'border-(--ui-border) opacity-40 hover:opacity-70'"
      >
        <button
          type="button"
          role="switch"
          :aria-checked="r.selected"
          :disabled="disabled || r.isDefault"
          class="flex flex-1 min-w-0 items-center gap-3 rounded-lg px-3 py-2 text-start focus-visible:outline-2 focus-visible:outline-(--ui-primary) enabled:cursor-pointer enabled:hover:bg-(--ui-bg-elevated)"
          @click="toggle(r.code, !r.selected)"
        >
          <PtLanguageFlag
            :code="r.code"
            class="size-5 shrink-0"
          />
          <span class="flex-1 min-w-0">
            <span class="block text-sm font-medium truncate">{{ r.name }}</span>
            <span
              v-if="r.native && r.native !== r.name"
              class="block text-xs text-(--ui-text-muted) truncate"
            >{{ r.native }}</span>
          </span>
          <UBadge
            v-if="!r.translated"
            label="Content only"
            color="neutral"
            variant="subtle"
            size="sm"
          />
        </button>
        <span
          v-if="r.isDefault"
          class="flex items-center border-s border-(--ui-primary)/40 px-3 text-xs font-medium text-(--ui-primary)"
        >Default</span>
        <button
          v-else-if="r.selected && r.translated"
          type="button"
          :disabled="disabled"
          class="flex items-center rounded-e-lg border-s border-(--ui-primary)/40 px-3 text-xs text-(--ui-text-muted) focus-visible:outline-2 focus-visible:outline-(--ui-primary) enabled:cursor-pointer enabled:hover:bg-(--ui-bg-elevated) enabled:hover:text-(--ui-text-highlighted)"
          @click="makeDefault(r.code)"
        >
          Make default
        </button>
      </div>
    </div>
    <USelectMenu
      v-if="addItems.length && !disabled"
      v-model="adding"
      :items="addItems"
      value-key="value"
      placeholder="Add another language"
      icon="i-lucide-plus"
      class="w-full sm:w-72"
    >
      <template #item-leading="{ item }">
        <PtLanguageFlag
          v-if="item.value"
          :code="item.value"
          class="size-5 shrink-0"
        />
      </template>
    </USelectMenu>
    <p
      v-if="rows.some(r => !r.translated)"
      class="text-xs text-(--ui-text-muted)"
    >
      Content-only languages are for your own content; the site's buttons, forms and emails show in English for them.
    </p>
  </div>
</template>
