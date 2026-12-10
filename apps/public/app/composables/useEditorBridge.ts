import type { Ref } from 'vue'
import type { ViewResponse } from '~~/shared/view'

interface EditorMessage {
  source: 'pt-editor'
  type: 'draft' | 'focus'
  landing?: unknown
  description?: unknown
  branding?: unknown
  brand?: unknown
  strings?: unknown
  campaign?: unknown
  languages?: unknown
  section?: string
  id?: string
  // A part of a section or of the site header, such as the title or the logo.
  part?: string
  afterRender?: boolean
}

// Inside the admin landing-page editor's frame: renders the editor's unsaved
// changes, outlines sections on hover and tells the editor which section was
// clicked. The editor can outline a part (`data-pt-part`) instead of a section. Links and forms do nothing in the frame.
export function useEditorBridge(view: Ref<ViewResponse | undefined>) {
  if (import.meta.server) return
  const admin = view.value?.host === 'site' ? view.value.site.editor?.adminOrigin : null
  if (!admin || window.parent === window) return
  const token = new URLSearchParams(location.search).get('pt_edit')
  let seq = 0
  // A section the page doesn't show yet, such as one just added, is scrolled to after the next render.
  let pendingFocus: EditorMessage | null = null

  function post(msg: Record<string, unknown>) {
    window.parent.postMessage({ source: 'pt-preview', ...msg }, admin!)
  }

  async function render(msg: EditorMessage) {
    const n = ++seq
    try {
      const next = await $fetch<ViewResponse>('/api/editor/view', {
        method: 'POST',
        query: { pt_edit: token },
        body: { path: location.pathname, landing: msg.landing, description: msg.description, branding: msg.branding, brand: msg.brand, strings: msg.strings, campaign: msg.campaign, languages: msg.languages }
      })
      if (n === seq) {
        view.value = next
        if (pendingFocus) {
          const msg = pendingFocus
          void nextTick(() => focus(msg))
        }
      }
    } catch (err) {
      if ((err as { statusCode?: number }).statusCode === 403) post({ type: 'expired' })
    }
  }

  // The selected section keeps its outline through re-renders: a style rule
  // targets it by attribute instead of a class on the element.
  let selectedStyle: HTMLStyleElement | null = null
  function selectorFor(section: string | undefined, id: string | undefined, part?: string) {
    if (part) return `[data-pt-part="${CSS.escape(part)}"]`
    return id ? `[data-pt-custom="${CSS.escape(id)}"]` : `[data-pt-section="${CSS.escape(section ?? '')}"]`
  }
  // The editor's yellow (amber-400), the color of the open section in the
  // admin beside the frame. A section is outlined inside its edges; a part,
  // which may be a line of text on a photo or the brand color, just outside
  // with a glow.
  function markSelected(selector: string, part = false) {
    selectedStyle ??= document.head.appendChild(document.createElement('style'))
    selectedStyle.textContent = part
      ? `.pt-editor ${selector} { outline: 3px solid #fbbf24; outline-offset: 6px; border-radius: 8px; box-shadow: 0 0 24px 8px rgb(251 191 36 / 0.45); }`
      : `.pt-editor ${selector} { outline: 3px solid #fbbf24; outline-offset: -4px; }`
  }

  function focus(msg: EditorMessage) {
    const selector = selectorFor(msg.section, msg.id, msg.part)
    markSelected(selector, !!msg.part)
    if (msg.afterRender) {
      pendingFocus = { ...msg, afterRender: false }
      return
    }
    // scrollIntoView would also scroll the admin page around the frame. The
    // section lands just below the site's header, which stays at the top.
    const el = document.querySelector<HTMLElement>(selector)
    pendingFocus = el ? null : msg
    const header = document.querySelector('[data-pt-site-header]')?.getBoundingClientRect().height ?? 0
    if (el) window.scrollTo({ top: el.getBoundingClientRect().top + window.scrollY - header - 16, behavior: 'smooth' })
  }

  function onMessage(e: MessageEvent) {
    const msg = e.data as EditorMessage | null
    if (e.origin !== admin || msg?.source !== 'pt-editor') return
    if (msg.type === 'draft') void render(msg)
    else if (msg.type === 'focus') focus(msg)
  }

  function onClick(e: MouseEvent) {
    e.preventDefault()
    e.stopPropagation()
    const el = (e.target as Element | null)?.closest?.<HTMLElement>('[data-pt-custom], [data-pt-section]')
    if (!el) return
    const id = el.dataset.ptCustom
    const section = id ? 'custom' : el.dataset.ptSection
    markSelected(selectorFor(section, id))
    post({ type: 'select', section, id })
  }

  function onSubmit(e: Event) {
    e.preventDefault()
    e.stopPropagation()
  }

  onMounted(() => {
    document.documentElement.classList.add('pt-editor')
    window.addEventListener('message', onMessage)
    document.addEventListener('click', onClick, true)
    document.addEventListener('submit', onSubmit, true)
    post({ type: 'ready', defaults: view.value?.host === 'site' ? view.value.site.editor?.defaults : {} })
  })
  onBeforeUnmount(() => {
    window.removeEventListener('message', onMessage)
    document.removeEventListener('click', onClick, true)
    document.removeEventListener('submit', onSubmit, true)
  })
}
