<script setup lang="ts">
// The drag-and-drop email builder: a palette of blocks, the email canvas with
// drag handles, and the selected block's settings. `locked` is a translation:
// the layout stays as it is and only the words change.
import type { Editor, JSONContent } from '@tiptap/vue-3'
import type { EditorView } from '@tiptap/pm/view'
import type { Node as PmNode } from '@tiptap/pm/model'
import TextAlign from '@tiptap/extension-text-align'
import type { EditorToolbarItem } from '@nuxt/ui'
import type { MarketingDoc, MarketingVariable } from '../utils/marketing-ui'
import { marketingBlockIds, MarketingStructureLock } from '../utils/marketing-builder-extensions'
import { getMarketingExtensions, getMarketingInserters, type MarketingInserter } from '../utils/marketing-inserters'
import { marketingBlockExtensions } from '../utils/marketing-blocks-tiptap'
import { blockDefaults, emailBlock, emailBlocks } from '../../lib/blocks'
import MarketingBlockFields from './MarketingBlockFields.vue'
import MarketingCoreSettings from './MarketingCoreSettings.vue'

const props = withDefaults(defineProps<{ locked?: boolean, variables?: MarketingVariable[], dir?: 'ltr' | 'rtl' }>(), { locked: false, variables: () => [], dir: 'ltr' })
const model = defineModel<MarketingDoc>({ required: true })

const doc = computed({
  get: () => model.value as unknown as JSONContent,
  set: (v) => { model.value = v as unknown as MarketingDoc }
})

interface PaletteItem {
  id: string
  label: string
  icon: string
  group: 'Text' | 'Layout' | 'Content'
  content?: () => JSONContent
  inserter?: MarketingInserter
}

const para = (text: string): JSONContent => ({ type: 'paragraph', content: [{ type: 'text', text }] })
const LAYOUT = new Set(['mktSection', 'mktSpacer'])
const CORE_LABELS: Record<string, string> = { image: 'Image', columns: 'Columns' }

const blockDefs = emailBlocks()

const palette = computed<PaletteItem[]>(() => {
  const items: PaletteItem[] = [
    { id: 'heading', label: 'Heading', icon: 'i-lucide-heading-2', group: 'Text', content: () => ({ type: 'heading', attrs: { level: 2 }, content: [{ type: 'text', text: 'A heading' }] }) },
    { id: 'text', label: 'Text', icon: 'i-lucide-type', group: 'Text', content: () => para('Write something here.') },
    { id: 'list', label: 'List', icon: 'i-lucide-list', group: 'Text', content: () => ({ type: 'bulletList', content: [{ type: 'listItem', content: [para('First point')] }, { type: 'listItem', content: [para('Second point')] }] }) },
    { id: 'columns', label: 'Columns', icon: 'i-lucide-columns-2', group: 'Layout', content: () => ({ type: 'columns', content: [{ type: 'column', content: [para('Left column')] }, { type: 'column', content: [para('Right column')] }] }) },
    { id: 'divider', label: 'Divider', icon: 'i-lucide-minus', group: 'Layout', content: () => ({ type: 'horizontalRule' }) }
  ]
  for (const def of blockDefs) {
    items.push({
      id: def.type,
      label: def.label,
      icon: def.icon,
      group: LAYOUT.has(def.type) ? 'Layout' : 'Content',
      content: () => ({ type: def.type, attrs: blockDefaults(def), ...(def.slot ? { content: [para('Text inside the section.')] } : {}) })
    })
  }
  for (const ins of getMarketingInserters()) {
    if (ins.picker) items.push({ id: `ins:${ins.id}`, label: ins.label, icon: ins.icon, group: 'Content', inserter: ins })
  }
  return items
})

const groups = computed(() => (['Text', 'Layout', 'Content'] as const).map(g => ({ name: g, items: palette.value.filter(i => i.group === g) })))

const extensions = [
  TextAlign.configure({ types: ['heading', 'paragraph'], alignments: ['left', 'center', 'right'] }),
  ...getMarketingExtensions().filter(e => e.name !== 'textAlign'),
  ...marketingBlockExtensions(),
  marketingBlockIds(),
  ...(props.locked ? [MarketingStructureLock] : [])
]

function insertVariable(key: string) {
  editor.value?.chain().focus().insertContent(`{${key}}`).run()
}

const bubbleItems: EditorToolbarItem[][] = [[
  { 'kind': 'mark', 'mark': 'bold', 'icon': 'i-lucide-bold', 'aria-label': 'Bold' },
  { 'kind': 'mark', 'mark': 'italic', 'icon': 'i-lucide-italic', 'aria-label': 'Italic' },
  { 'kind': 'mark', 'mark': 'underline', 'icon': 'i-lucide-underline', 'aria-label': 'Underline' },
  { 'kind': 'link', 'icon': 'i-lucide-link', 'aria-label': 'Link' }
], [
  { 'kind': 'textAlign', 'align': 'left', 'icon': 'i-lucide-align-left', 'aria-label': 'Left' },
  { 'kind': 'textAlign', 'align': 'center', 'icon': 'i-lucide-align-center', 'aria-label': 'Centre' }
]]

const image = { resize: { enabled: true, alwaysPreserveAspectRatio: true, minWidth: 48 } }
const editorRef = useTemplateRef<{ editor: Editor | undefined }>('editorRef')
const editor = computed(() => editorRef.value?.editor)

// ── Selected block ──────────────────────────────────────────────────────────

function configurable(type: string): boolean {
  if (type === 'image' || type === 'columns') return true
  return !!emailBlock(type)
}

function labelOf(type: string): string {
  return CORE_LABELS[type] ?? emailBlock(type)?.label ?? type
}

const selected = shallowRef<{ type: string, pos: number, attrs: Record<string, unknown> } | null>(null)

function findSelected(e: Editor) {
  const { selection } = e.state
  const picked = (selection as { node?: PmNode }).node
  if (picked && configurable(picked.type.name)) {
    return { type: picked.type.name, pos: selection.from, attrs: { ...picked.attrs } }
  }
  const { $from } = selection
  for (let d = $from.depth; d > 0; d--) {
    const node = $from.node(d)
    if (configurable(node.type.name)) return { type: node.type.name, pos: $from.before(d), attrs: { ...node.attrs } }
  }
  return null
}

function refresh() {
  if (editor.value) selected.value = findSelected(editor.value)
}

watch(editor, (e, old) => {
  old?.off('transaction', refresh)
  e?.on('transaction', refresh)
}, { immediate: true })

function updateAttrs(patch: Record<string, unknown>) {
  const e = editor.value
  const s = selected.value
  if (!e || !s) return
  const tr = e.state.tr
  for (const [key, value] of Object.entries(patch)) tr.setNodeAttribute(s.pos, key, value)
  e.view.dispatch(tr)
}

function removeSelected() {
  const e = editor.value
  const s = selected.value
  const node = s ? e?.state.doc.nodeAt(s.pos) : null
  if (!e || !s || !node) return
  e.view.dispatch(e.state.tr.delete(s.pos, s.pos + node.nodeSize))
  selected.value = null
}

function duplicateSelected() {
  const e = editor.value
  const s = selected.value
  const node = s ? e?.state.doc.nodeAt(s.pos) : null
  if (!e || !s || !node) return
  e.view.dispatch(e.state.tr.insert(s.pos + node.nodeSize, node.copy(node.content)))
}

// ── Inserting from the palette ──────────────────────────────────────────────

const pickerOpen = ref<string | null>(null)
let pickerPos: number | null = null

// After the top-level block holding the cursor, or at the end.
function cursorPos(e: Editor): number {
  const { $from } = e.state.selection
  return $from.depth >= 1 ? $from.after(1) : e.state.doc.content.size
}

function insertAt(pos: number, content: JSONContent) {
  const e = editor.value
  if (!e) return
  e.chain().focus().insertContentAt(pos, content).run()
  const node = e.state.doc.nodeAt(pos)
  if (node?.isAtom) e.commands.setNodeSelection(pos)
}

function place(item: PaletteItem, pos: number) {
  if (item.inserter) {
    pickerPos = pos
    pickerOpen.value = item.inserter.id
  } else if (item.content) {
    insertAt(pos, item.content())
  }
}

function onPaletteClick(item: PaletteItem) {
  if (editor.value) place(item, cursorPos(editor.value))
}

function onPicked(ins: MarketingInserter, picked: unknown) {
  pickerOpen.value = null
  if (pickerPos !== null && ins.picker) {
    const content = ins.picker.toInsert(picked as never).content
    for (const [i, c] of content.entries()) insertAt(pickerPos + i, c)
  }
  pickerPos = null
}

const DRAG_TYPE = 'application/x-marketing-block'

function onDragStart(e: DragEvent, item: PaletteItem) {
  e.dataTransfer?.setData(DRAG_TYPE, item.id)
  if (e.dataTransfer) e.dataTransfer.effectAllowed = 'copy'
}

// Where a dragged block lands: before or after the block under the pointer,
// inside sections and columns when the pointer is well inside them.
function dropTarget(view: EditorView, x: number, y: number): { pos: number, line: { top: number, left: number, width: number } | null } {
  let parent: PmNode = view.state.doc
  let parentPos = -1
  for (;;) {
    const children: { node: PmNode, pos: number, rect: DOMRect | null }[] = []
    parent.forEach((node, offset) => {
      const pos = parentPos + 1 + offset
      const dom = view.nodeDOM(pos)
      children.push({ node, pos, rect: dom instanceof HTMLElement ? dom.getBoundingClientRect() : null })
    })
    if (!children.length) return { pos: parentPos + 1, line: null }
    const horizontal = parent.type.name === 'columns'
    const target = horizontal
      ? children.find(c => c.rect && x >= c.rect.left && x <= c.rect.right) ?? children.at(-1)!
      : children.find(c => c.rect && y <= c.rect.bottom) ?? children.at(-1)!
    const holdsBlocks = target.node.type.name === 'columns' || /block/.test(target.node.type.spec.content ?? '')
    const inside = !!target.rect && y > target.rect.top + 14 && y < target.rect.bottom - 14
    if (horizontal || (holdsBlocks && inside && target.node.type.name !== 'bulletList' && target.node.type.name !== 'orderedList')) {
      parent = target.node
      parentPos = target.pos
      continue
    }
    const before = !!target.rect && y < target.rect.top + target.rect.height / 2
    const r = target.rect
    return { pos: before ? target.pos : target.pos + target.node.nodeSize, line: r ? { top: before ? r.top : r.bottom, left: r.left, width: r.width } : null }
  }
}

const canvas = useTemplateRef<HTMLElement>('canvas')
const dropLine = ref<{ top: number, left: number, width: number } | null>(null)

function canvasLine(line: { top: number, left: number, width: number } | null) {
  const box = canvas.value?.getBoundingClientRect()
  if (!line || !box) return null
  return { top: line.top - box.top + (canvas.value?.scrollTop ?? 0), left: line.left - box.left, width: line.width }
}

const editorProps = {
  handleDOMEvents: {
    dragover(view: EditorView, e: DragEvent) {
      if (!e.dataTransfer?.types.includes(DRAG_TYPE)) return false
      e.preventDefault()
      e.dataTransfer.dropEffect = 'copy'
      dropLine.value = canvasLine(dropTarget(view, e.clientX, e.clientY).line)
      return true
    },
    dragleave() {
      dropLine.value = null
      return false
    }
  },
  handleDrop(view: EditorView, e: DragEvent) {
    const id = e.dataTransfer?.getData(DRAG_TYPE)
    dropLine.value = null
    if (!id) return false
    const item = palette.value.find(i => i.id === id)
    if (!item) return false
    e.preventDefault()
    place(item, dropTarget(view, e.clientX, e.clientY).pos)
    return true
  }
}

const settingsKind = computed(() => {
  const s = selected.value
  if (!s) return null
  if (props.locked) return emailBlock(s.type) ? 'fields' : null
  return s.type === 'image' || s.type === 'columns' ? 'core' : 'fields'
})

// A translation changes a block's words only.
const shownFields = computed(() => {
  const fields = selected.value ? emailBlock(selected.value.type)?.fields ?? {} : {}
  return props.locked ? Object.fromEntries(Object.entries(fields).filter(([, f]) => f.type === 'text' || f.type === 'textarea')) : fields
})
</script>

<template>
  <div
    class="marketing-builder grid grid-cols-[minmax(0,1fr)_16rem] gap-4 items-start"
    :class="props.locked ? '' : 'xl:grid-cols-[10rem_minmax(0,1fr)_16rem]'"
  >
    <aside
      v-if="!props.locked"
      class="col-span-2 flex flex-wrap gap-4 xl:col-span-1 xl:sticky xl:top-[73px] xl:block xl:max-h-[calc(100vh-89px)] xl:space-y-4 xl:overflow-y-auto"
    >
      <div
        v-for="g in groups"
        :key="g.name"
      >
        <p class="mb-1.5 text-xs font-medium uppercase tracking-wide text-(--ui-text-dimmed)">
          {{ g.name }}
        </p>
        <div class="grid grid-cols-2 gap-1.5">
          <button
            v-for="item in g.items"
            :key="item.id"
            type="button"
            draggable="true"
            class="flex flex-col items-center gap-1 rounded-md border border-(--ui-border) bg-(--ui-bg-elevated)/50 px-1 py-2 text-xs hover:bg-(--ui-bg-elevated) cursor-grab active:cursor-grabbing dark:border-(--ui-border-accented)"
            :title="`Drag into the email, or click to add after the selected block`"
            @dragstart="e => onDragStart(e, item)"
            @click="onPaletteClick(item)"
          >
            <UIcon
              :name="item.icon"
              class="size-5 text-(--ui-text-toned)"
            />
            <span class="text-center leading-tight">{{ item.label }}</span>
          </button>
        </div>
      </div>
      <div v-if="props.variables.length">
        <p class="mb-1.5 text-xs font-medium uppercase tracking-wide text-(--ui-text-dimmed)">
          Placeholders
        </p>
        <div class="flex flex-wrap gap-1">
          <UButton
            v-for="v in props.variables"
            :key="v.key"
            :label="v.label"
            color="neutral"
            variant="outline"
            size="xs"
            :title="`Insert {${v.key}} where the cursor is`"
            @click="insertVariable(v.key)"
          />
        </div>
      </div>
    </aside>

    <div
      ref="canvas"
      class="marketing-canvas relative rounded-lg bg-(--ui-bg-muted) p-6"
    >
      <div
        v-if="dropLine"
        class="pointer-events-none absolute z-20 h-0.5 rounded bg-(--ui-primary)"
        :style="{ top: `${dropLine.top}px`, left: `${dropLine.left}px`, width: `${dropLine.width}px` }"
      />
      <div class="mx-auto max-w-[600px] rounded-md bg-white text-zinc-900 shadow-sm">
        <UEditor
          ref="editorRef"
          v-slot="{ editor: e }"
          v-model="doc"
          content-type="json"
          :placeholder="props.locked ? '' : 'Drag blocks here from the left, or start typing…'"
          :text-direction="props.dir"
          :extensions="extensions"
          :image="image"
          :editor-props="editorProps"
          :ui="{ base: 'px-7 py-6 min-h-96 focus:outline-none text-[16px] leading-relaxed' }"
        >
          <UEditorDragHandle
            v-if="!props.locked"
            :editor="e"
            nested
          />
          <UEditorToolbar
            :editor="e"
            :items="bubbleItems"
            layout="bubble"
          />
        </UEditor>
      </div>
    </div>

    <aside class="sticky top-[65px] max-h-[calc(100vh-81px)] overflow-y-auto lg:top-[73px] lg:max-h-[calc(100vh-89px)]">
      <UCard v-if="selected && settingsKind">
        <template #header>
          <div class="flex items-center justify-between gap-2">
            <span class="font-medium">{{ labelOf(selected.type) }}</span>
            <div
              v-if="!props.locked"
              class="flex gap-1"
            >
              <UButton
                icon="i-lucide-copy"
                color="neutral"
                variant="ghost"
                size="sm"
                aria-label="Duplicate block"
                @click="duplicateSelected"
              />
              <UButton
                icon="i-lucide-trash-2"
                color="error"
                variant="ghost"
                size="sm"
                aria-label="Remove block"
                @click="removeSelected"
              />
            </div>
          </div>
        </template>
        <MarketingCoreSettings
          v-if="settingsKind === 'core'"
          :type="selected.type"
          :attrs="selected.attrs"
          @update="updateAttrs"
        />
        <MarketingBlockFields
          v-else-if="settingsKind === 'fields'"
          :fields="shownFields"
          :values="selected.attrs"
          @update="(key, value) => updateAttrs({ [key]: value })"
        />
      </UCard>
      <p
        v-else
        class="px-1 text-sm text-(--ui-text-muted)"
      >
        {{ props.locked ? 'Click text to translate it. Select a button or card to translate its words.' : 'Select a block to change it.' }}
      </p>
    </aside>

    <template
      v-for="ins in getMarketingInserters()"
      :key="ins.id"
    >
      <component
        :is="ins.picker.component"
        v-if="ins.picker"
        :open="pickerOpen === ins.id"
        language="en"
        @update:open="(o: boolean) => { if (!o && pickerOpen === ins.id) pickerOpen = null }"
        @select="(picked: unknown) => onPicked(ins, picked)"
      />
    </template>
  </div>
</template>

<style>
.marketing-canvas .ProseMirror-selectednode,
.marketing-canvas .mkt-block.is-selected {
  outline: 2px solid var(--ui-primary);
  outline-offset: 2px;
  border-radius: 4px;
}
.marketing-canvas .mkt-block :is(table, tbody, tr, td) {
  border: 0;
  margin-top: 0;
  margin-bottom: 0;
}
.marketing-canvas .mkt-block td {
  padding: 0;
}
.marketing-canvas .mkt-block > table {
  margin: 16px 0;
}
.marketing-canvas [data-node-view-content] > * + * {
  margin-top: 0.75em;
}
.marketing-canvas .pt-columns,
.marketing-canvas [data-type="columns"] {
  display: grid;
  gap: 16px;
}
.marketing-canvas [data-type="column"] {
  outline: 1px dashed rgb(0 0 0 / 0.12);
  padding: 4px;
}
.marketing-canvas .ProseMirror,
.marketing-canvas .ProseMirror :is(h1, h2, h3, h4, p, li, strong) {
  color: #18181b;
}
.marketing-canvas h3 {
  font-size: 19px;
  font-weight: 600;
  margin: 0 0 12px;
}
.marketing-canvas h2 {
  font-size: 22px;
  font-weight: 600;
  margin: 24px 0 12px;
}
.marketing-canvas p {
  margin: 0 0 16px;
}
.marketing-canvas ul {
  list-style: disc;
  padding-left: 24px;
  margin: 0 0 16px;
}
.marketing-canvas hr {
  border-top: 1px solid #e4e4e7;
  margin: 24px 0;
}
</style>
