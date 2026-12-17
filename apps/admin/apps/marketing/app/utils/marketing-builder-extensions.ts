// Builder-only Tiptap extensions:
// - block ids: every text block and component block carries a `uid`, unique in
//   the document, which translations key their words by;
// - structure lock: a translation edits words only, so a change that adds,
//   removes or reorders blocks is refused.
import { Extension } from '@tiptap/core'
import { Plugin, PluginKey, type EditorState, type Transaction } from '@tiptap/pm/state'
import type { Node as PmNode } from '@tiptap/pm/model'
import { emailBlocks } from '../../lib/blocks'
import { TEXT_BLOCK_TYPES } from '../../lib/builder-content'

function newUid(): string {
  return Math.random().toString(36).slice(2, 10)
}

function idTypes(): string[] {
  return [...TEXT_BLOCK_TYPES, ...emailBlocks().map(b => b.type)]
}

export function marketingBlockIds() {
  const types = idTypes()
  return Extension.create({
    name: 'marketingBlockIds',
    addGlobalAttributes() {
      return [{
        types,
        attributes: {
          uid: {
            default: null,
            parseHTML: (el: HTMLElement) => el.getAttribute('data-uid'),
            renderHTML: (a: Record<string, unknown>) => (a.uid ? { 'data-uid': String(a.uid) } : {})
          }
        }
      }]
    },
    addProseMirrorPlugins() {
      // Gives blocks without an id, or with one another block already has, a new one.
      const assign = (state: EditorState): Transaction | null => {
        const seen = new Set<string>()
        const tr = state.tr
        state.doc.descendants((node, pos) => {
          if (!types.includes(node.type.name)) return
          const uid = node.attrs.uid as string | null
          if (uid && !seen.has(uid)) {
            seen.add(uid)
            return
          }
          const fresh = newUid()
          seen.add(fresh)
          tr.setNodeAttribute(pos, 'uid', fresh)
        })
        return tr.docChanged ? tr : null
      }
      return [new Plugin({
        key: new PluginKey('marketingBlockIds'),
        appendTransaction: (transactions, _old, state) => transactions.some(t => t.docChanged) ? assign(state) : null,
        view(view) {
          queueMicrotask(() => {
            if (view.isDestroyed) return
            const tr = assign(view.state)
            if (tr) view.dispatch(tr)
          })
          return {}
        }
      })]
    }
  })
}

// Every block's type and id, in order: what a translation may not change.
function structure(doc: PmNode): string {
  const parts: string[] = []
  doc.descendants((node) => {
    if (node.isText || node.type.name === 'hardBreak') return false
    parts.push(`${node.type.name}:${node.attrs.uid ?? ''}`)
  })
  return parts.join('|')
}

export const MarketingStructureLock = Extension.create({
  name: 'marketingStructureLock',
  addProseMirrorPlugins() {
    return [new Plugin({
      key: new PluginKey('marketingStructureLock'),
      filterTransaction(tr, state) {
        return !tr.docChanged || structure(tr.doc) === structure(state.doc)
      }
    })]
  }
})
