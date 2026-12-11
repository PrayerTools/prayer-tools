<script setup lang="ts">
import type { Editor, JSONContent } from '@tiptap/vue-3'
import TextAlign from '@tiptap/extension-text-align'
import type { EditorCustomHandlers, EditorSuggestionMenuItem, EditorToolbarItem } from '@nuxt/ui'
import type { MarketingDoc, MarketingVariable } from '../utils/marketing-ui'
import type { EditorView } from '@tiptap/pm/view'
import { MarketingImageAlign, marketingTextAlignHandler } from '../utils/marketing-image-align'
import { getMarketingExtensions, getMarketingImageUpload, getMarketingInserters, marketingFitContent, type MarketingInsert, type MarketingInsertItem, type MarketingInserter } from '../utils/marketing-inserters'

const props = withDefaults(defineProps<{
  variables?: MarketingVariable[]
  dir?: 'ltr' | 'rtl'
  // The language of the version being edited, passed to inserters' pickers.
  lang?: string
  disabled?: boolean
}>(), { variables: () => [], dir: 'ltr', lang: 'en', disabled: false })

const model = defineModel<MarketingDoc>({ required: true })

// UEditor types its JSON as Tiptap's `Content`; the stored shape is the same document.
const doc = computed({
  get: () => model.value as unknown as JSONContent,
  set: (v) => { model.value = v as unknown as MarketingDoc }
})

const items: EditorToolbarItem[][] = [
  [
    { 'kind': 'undo', 'icon': 'i-lucide-undo', 'aria-label': 'Undo' },
    { 'kind': 'redo', 'icon': 'i-lucide-redo', 'aria-label': 'Redo' }
  ],
  [
    {
      'icon': 'i-lucide-heading',
      'aria-label': 'Text style',
      'content': { align: 'start' },
      'items': [
        { kind: 'paragraph', label: 'Paragraph', icon: 'i-lucide-type' },
        { kind: 'heading', level: 2, label: 'Heading', icon: 'i-lucide-heading-2' },
        { kind: 'heading', level: 3, label: 'Subheading', icon: 'i-lucide-heading-3' }
      ]
    } as EditorToolbarItem,
    { 'kind': 'mark', 'mark': 'bold', 'icon': 'i-lucide-bold', 'aria-label': 'Bold' },
    { 'kind': 'mark', 'mark': 'italic', 'icon': 'i-lucide-italic', 'aria-label': 'Italic' },
    { 'kind': 'mark', 'mark': 'underline', 'icon': 'i-lucide-underline', 'aria-label': 'Underline' },
    { 'kind': 'link', 'icon': 'i-lucide-link', 'aria-label': 'Link' },
    {
      'icon': 'i-lucide-align-left',
      'aria-label': 'Align',
      'content': { align: 'start' },
      'items': [
        { kind: 'textAlign', align: 'left', label: 'Left', icon: 'i-lucide-align-left' },
        { kind: 'textAlign', align: 'center', label: 'Centre', icon: 'i-lucide-align-center' },
        { kind: 'textAlign', align: 'right', label: 'Right', icon: 'i-lucide-align-right' }
      ]
    } as EditorToolbarItem
  ],
  [
    { 'kind': 'bulletList', 'icon': 'i-lucide-list', 'aria-label': 'Bullet list' },
    { 'kind': 'orderedList', 'icon': 'i-lucide-list-ordered', 'aria-label': 'Numbered list' },
    { 'kind': 'blockquote', 'icon': 'i-lucide-text-quote', 'aria-label': 'Quote' },
    { 'kind': 'horizontalRule', 'icon': 'i-lucide-minus', 'aria-label': 'Divider' }
  ]
]

// Images get corner handles to drag them smaller or larger; the chosen width is sent with the email.
// With an image selected, the Align buttons place it left, centred or right.
const image = { resize: { enabled: true, alwaysPreserveAspectRatio: true, minWidth: 48 } }

function insert(editor: Editor, key: string) {
  editor.chain().focus().insertContent(`{${key}}`).run()
}

const toast = useToast()
const inserters = getMarketingInserters()
const extensions = [
  TextAlign.configure({ types: ['heading', 'paragraph'], alignments: ['left', 'center', 'right'] }),
  MarketingImageAlign,
  ...getMarketingExtensions().filter(e => e.name !== 'textAlign')
]
const pickerOpen = ref<string | null>(null)
const menuItems = ref<Record<string, MarketingInsertItem[]>>({})
let pickerEditor: Editor | null = null

watch(() => props.disabled, async (disabled) => {
  if (disabled) return
  for (const ins of inserters) {
    if (!ins.items || menuItems.value[ins.id]) continue
    menuItems.value[ins.id] = await ins.items().catch(() => [])
  }
}, { immediate: true })

function openPicker(editor: Editor, ins: MarketingInserter) {
  if (props.disabled) return
  pickerEditor = editor
  pickerOpen.value = ins.id
}

function onPicked(ins: MarketingInserter, picked: unknown) {
  pickerOpen.value = null
  if (pickerEditor && ins.picker) insertContent(pickerEditor, ins.picker.toInsert(picked as never))
}

// Pasted image files are uploaded through the host and inserted where the cursor is once stored.
const imageUpload = getMarketingImageUpload()
const editorProps = {
  handlePaste(view: EditorView, event: ClipboardEvent) {
    const files = [...(event.clipboardData?.files ?? [])].filter(f => f.type.startsWith('image/'))
    if (!files.length || !imageUpload || props.disabled) return false
    event.preventDefault()
    for (const file of files) void pasteImage(view, file, imageUpload)
    return true
  }
}

async function pasteImage(view: EditorView, file: File, upload: NonNullable<typeof imageUpload>) {
  const pending = toast.add({ title: 'Uploading image…', icon: 'i-lucide-loader-circle', color: 'neutral', duration: 0 })
  try {
    const { url, alt } = await upload(file)
    const node = view.state.schema.nodes.image?.create({ src: url, alt: alt ?? '' })
    if (node && !view.isDestroyed) view.dispatch(view.state.tr.replaceSelectionWith(node).scrollIntoView())
  } catch (err) {
    toast.add({ title: 'The image could not be uploaded.', description: err instanceof Error ? err.message : undefined, icon: 'i-lucide-circle-alert', color: 'error' })
  } finally {
    toast.remove(pending.id)
  }
}

// The "/" menu: the toolbar's blocks, then the host's inserters and the placeholders.
type SlashItem = EditorSuggestionMenuItem & { inserterId?: string, itemId?: string, variableKey?: string }

const handlers: EditorCustomHandlers = {
  textAlign: marketingTextAlignHandler,
  marketingPicker: {
    canExecute: () => !props.disabled,
    execute: (editor: Editor, item?: SlashItem) => {
      const ins = inserters.find(i => i.id === item?.inserterId)
      if (ins) openPicker(editor, ins)
      return editor.chain()
    },
    isActive: () => false
  },
  marketingInsertItem: {
    canExecute: () => !props.disabled,
    execute: (editor: Editor, item?: SlashItem) => {
      const found = menuItems.value[item?.inserterId ?? '']?.find(i => i.id === item?.itemId)
      if (found) insertContent(editor, found.insert())
      return editor.chain()
    },
    isActive: () => false
  },
  marketingVariable: {
    canExecute: () => !props.disabled,
    execute: (editor: Editor, item?: SlashItem) => {
      if (item?.variableKey) insert(editor, item.variableKey)
      return editor.chain()
    },
    isActive: () => false
  }
}

const slashItems = computed(() => {
  const groups: SlashItem[][] = [[
    { type: 'label', label: 'Text' },
    { kind: 'paragraph', label: 'Paragraph', icon: 'i-lucide-type' },
    { kind: 'heading', level: 2, label: 'Heading', icon: 'i-lucide-heading-2' },
    { kind: 'heading', level: 3, label: 'Subheading', icon: 'i-lucide-heading-3' },
    { kind: 'bulletList', label: 'Bullet list', icon: 'i-lucide-list' },
    { kind: 'orderedList', label: 'Numbered list', icon: 'i-lucide-list-ordered' },
    { kind: 'blockquote', label: 'Quote', icon: 'i-lucide-text-quote' },
    { kind: 'horizontalRule', label: 'Divider', icon: 'i-lucide-minus' }
  ] as SlashItem[]]
  for (const ins of inserters) {
    if (ins.picker) {
      groups.push([{ kind: 'marketingPicker', inserterId: ins.id, label: ins.label, icon: ins.icon } as SlashItem])
    } else if (menuItems.value[ins.id]?.length) {
      groups.push([
        { type: 'label', label: ins.label },
        ...menuItems.value[ins.id]!.map(i => ({ kind: 'marketingInsertItem', inserterId: ins.id, itemId: i.id, label: i.label, icon: ins.icon }) as SlashItem)
      ])
    }
  }
  if (props.variables.length) {
    groups.push([
      { type: 'label', label: 'Placeholders' },
      ...props.variables.map(v => ({ kind: 'marketingVariable', variableKey: v.key, label: v.label, description: `{${v.key}}`, icon: 'i-lucide-braces' }) as SlashItem)
    ])
  }
  return groups as EditorSuggestionMenuItem[][]
})

function insertContent(editor: Editor, insert: MarketingInsert) {
  if (props.disabled) return
  const { schema } = editor
  const { content, changed } = marketingFitContent(
    insert.content,
    (type) => {
      const node = schema.nodes[type]
      return !node ? undefined : node.isInline ? 'inline' : node.isTextblock ? 'textblock' : 'block'
    },
    type => !!schema.marks[type]
  )
  if (!content.length) return
  const inserted = editor.chain().focus()
    .command(({ tr, commands }) => commands.insertContentAt({ from: tr.selection.from, to: tr.selection.to }, content, { errorOnInvalidContent: true }))
    .run()
  if (!inserted) {
    toast.add({ title: 'This can\'t be added to an email.', icon: 'i-lucide-circle-alert', color: 'warning' })
    return
  }
  const notes = [insert.note, changed ? 'Some parts can\'t be shown in email and were simplified.' : ''].filter(Boolean)
  if (notes.length) toast.add({ title: notes.join(' '), icon: 'i-lucide-info', color: 'neutral' })
}
</script>

<template>
  <div
    class="marketing-editor rounded-md border border-(--ui-border) bg-(--ui-bg)"
    :class="props.disabled ? 'opacity-70 pointer-events-none' : ''"
  >
    <UEditor
      v-slot="{ editor }"
      v-model="doc"
      content-type="json"
      placeholder="Write your email, or type / to add a heading, image or placeholder…"
      :extensions="extensions"
      :handlers="handlers"
      :image="image"
      :editor-props="editorProps"
      :editable="!props.disabled"
      :text-direction="props.dir"
      :ui="{ base: 'px-4 py-3 prose-sm max-w-none focus:outline-none min-h-64' }"
    >
      <div class="flex flex-wrap items-center gap-1 border-b border-(--ui-border) px-2 py-1 sticky top-0 bg-(--ui-bg) z-10">
        <UEditorToolbar
          :editor="editor"
          :items="items"
        />
        <template
          v-for="ins in inserters"
          :key="ins.id"
        >
          <UButton
            v-if="ins.picker"
            :icon="ins.icon"
            color="neutral"
            variant="ghost"
            size="sm"
            :label="ins.label"
            :disabled="props.disabled"
            @click="openPicker(editor, ins)"
          />
          <UDropdownMenu
            v-else-if="menuItems[ins.id]?.length"
            :items="menuItems[ins.id]!.map(item => ({ label: item.label, onSelect: () => insertContent(editor, item.insert()) }))"
          >
            <UButton
              :icon="ins.icon"
              color="neutral"
              variant="ghost"
              size="sm"
              :label="ins.label"
              :disabled="props.disabled"
            />
          </UDropdownMenu>
        </template>
        <UDropdownMenu
          v-if="props.variables.length"
          :items="props.variables.map(v => ({ label: `${v.label}  {${v.key}}`, onSelect: () => insert(editor, v.key) }))"
        >
          <UButton
            icon="i-lucide-braces"
            color="neutral"
            variant="ghost"
            size="sm"
            label="Insert"
            aria-label="Insert a placeholder"
          />
        </UDropdownMenu>
      </div>
      <UEditorSuggestionMenu
        :editor="editor"
        :items="slashItems"
        plugin-key="marketingSlashMenu"
      />
    </UEditor>
    <template
      v-for="ins in inserters"
      :key="ins.id"
    >
      <component
        :is="ins.picker.component"
        v-if="ins.picker"
        :open="pickerOpen === ins.id"
        :language="props.lang"
        @update:open="(o: boolean) => { if (!o && pickerOpen === ins.id) pickerOpen = null }"
        @select="(picked: unknown) => onPicked(ins, picked)"
      />
    </template>
  </div>
</template>

<style>
.marketing-editor [data-resize-wrapper] {
  max-width: 100%;
}
/* The stored width may be wider than the editor; the height follows it so the image keeps its shape. */
.marketing-editor [data-resize-wrapper] img {
  height: auto !important;
}
.marketing-editor [data-resize-container]:has(img[data-align="center"]) {
  justify-content: center;
}
.marketing-editor [data-resize-container]:has(img[data-align="right"]) {
  justify-content: flex-end;
}
.marketing-editor [data-resize-container].ProseMirror-selectednode {
  background: transparent;
}
.marketing-editor [data-resize-container].ProseMirror-selectednode img,
.marketing-editor [data-resize-container][data-resize-state="true"] img {
  outline: 2px solid var(--ui-primary);
}
.marketing-editor [data-resize-handle] {
  width: 12px;
  height: 12px;
  border-radius: 9999px;
  border: 2px solid var(--ui-bg);
  background: var(--ui-primary);
  opacity: 0;
  transition: opacity 0.15s;
}
.marketing-editor [data-resize-wrapper]:hover [data-resize-handle],
.marketing-editor [data-resize-container].ProseMirror-selectednode [data-resize-handle],
.marketing-editor [data-resize-container][data-resize-state="true"] [data-resize-handle] {
  opacity: 1;
}
.marketing-editor [data-resize-handle="top-left"] {
  transform: translate(-50%, -50%);
  cursor: nwse-resize;
}
.marketing-editor [data-resize-handle="bottom-right"] {
  transform: translate(50%, 50%);
  cursor: nwse-resize;
}
.marketing-editor [data-resize-handle="top-right"] {
  transform: translate(50%, -50%);
  cursor: nesw-resize;
}
.marketing-editor [data-resize-handle="bottom-left"] {
  transform: translate(-50%, 50%);
  cursor: nesw-resize;
}
</style>
