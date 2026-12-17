// One Tiptap node per registered component block, generated from its
// definition: attributes from its fields, content when it holds blocks, and a
// node view that renders the block's own render function.
import { Node, type Extensions } from '@tiptap/core'
import { VueNodeViewRenderer } from '@tiptap/vue-3'
import { emailBlocks, registerEmailBlock, type EmailBlockDef } from '../../lib/blocks'
import { builtinBlocks } from '../../lib/blocks-builtin'
import MarketingBlockView from '../components/MarketingBlockView.vue'

for (const block of builtinBlocks) registerEmailBlock(block)

function blockNode(def: EmailBlockDef) {
  return Node.create({
    name: def.type,
    group: 'block',
    atom: !def.slot,
    content: def.slot ? 'block+' : undefined,
    isolating: !!def.slot,
    draggable: true,
    selectable: true,
    addAttributes() {
      return Object.fromEntries(Object.entries(def.fields).map(([key, f]) => [key, {
        default: f.default ?? null,
        parseHTML: (el: HTMLElement) => el.getAttribute(`data-${key.toLowerCase()}`),
        renderHTML: (a: Record<string, unknown>) => (a[key] == null ? {} : { [`data-${key.toLowerCase()}`]: String(a[key]) })
      }]))
    },
    parseHTML() {
      return [{ tag: `div[data-block="${def.type}"]` }]
    },
    renderHTML({ HTMLAttributes }) {
      return def.slot ? ['div', { ...HTMLAttributes, 'data-block': def.type }, 0] : ['div', { ...HTMLAttributes, 'data-block': def.type }]
    },
    addNodeView() {
      return VueNodeViewRenderer(MarketingBlockView)
    }
  })
}

export function marketingBlockExtensions(): Extensions {
  return emailBlocks().map(blockNode)
}
