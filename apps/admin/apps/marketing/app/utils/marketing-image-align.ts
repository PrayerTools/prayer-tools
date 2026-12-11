// An image's alignment (`textAlign`: center or right; none is left), which the
// shared renderer applies in email. The editor shows it through `data-align`.
import { Extension, type Editor } from '@tiptap/vue-3'
import { NodeSelection } from '@tiptap/pm/state'
import type { EditorCustomHandlers } from '@nuxt/ui'

const ALIGNS = ['center', 'right']

export const MarketingImageAlign = Extension.create({
  name: 'marketingImageAlign',
  addGlobalAttributes() {
    return [{
      types: ['image'],
      attributes: {
        textAlign: {
          default: null,
          parseHTML: el => (ALIGNS.includes(el.dataset.align ?? '') ? el.dataset.align : null),
          renderHTML: a => (ALIGNS.includes(a.textAlign) ? { 'data-align': a.textAlign } : {})
        }
      }
    }]
  }
})

function selectedImage(editor: Editor) {
  const { selection } = editor.state
  return selection instanceof NodeSelection && selection.node.type.name === 'image' ? selection.node : null
}

/** The toolbar's Align buttons: text alignment, or the selected image's. */
export const marketingTextAlignHandler: EditorCustomHandlers[string] = {
  canExecute: (editor, cmd) => !!selectedImage(editor) || editor.can().setTextAlign(cmd.align),
  execute: (editor, cmd) => selectedImage(editor)
    ? editor.chain().focus().updateAttributes('image', { textAlign: ALIGNS.includes(cmd.align) ? cmd.align : null })
    : editor.chain().focus().setTextAlign(cmd.align),
  isActive: (editor, cmd) => {
    const image = selectedImage(editor)
    return image ? (image.attrs.textAlign ?? 'left') === cmd.align : editor.isActive({ textAlign: cmd.align })
  },
  isDisabled: (editor) => {
    const { selection } = editor.state
    return selection instanceof NodeSelection && selection.node.type.name === 'horizontalRule'
  }
}
