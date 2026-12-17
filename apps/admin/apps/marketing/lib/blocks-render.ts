// Renders component blocks inside any host's body renderer: each block is
// swapped for a token paragraph, the host renders the rest, and the tokens
// are replaced by the block's server-rendered HTML. A block's inner blocks go
// through the host first, so they keep the host's styles.
import { randomUUID } from 'node:crypto'
import { createSSRApp, h } from 'vue'
import { renderToString } from 'vue/server-renderer'
import { blockProps, emailBlock, registerEmailBlock, type EmailBlockDef, type BlockProps } from './blocks'
import { builtinBlocks } from './blocks-builtin'
import type { TiptapDoc, TiptapNode } from './types'

type Rendered = { html: string, text: string }

for (const block of builtinBlocks) registerEmailBlock(block)

function hasBlocks(nodes: TiptapNode[] | undefined): boolean {
  return (nodes ?? []).some(n => !!emailBlock(n.type) || hasBlocks(n.content))
}

async function blockHtml(def: EmailBlockDef, props: BlockProps, innerHtml: string | null): Promise<string> {
  const app = createSSRApp({ render: () => def.render(props, () => innerHtml === null ? null : h('div', { innerHTML: innerHtml })) })
  return await renderToString(app)
}

export async function renderWithBlocks(doc: TiptapDoc, vars: Record<string, string>, renderDoc: (doc: TiptapDoc) => Promise<Rendered>): Promise<Rendered> {
  if (!hasBlocks(doc.content)) return await renderDoc(doc)
  const prefix = `mkt${randomUUID().replace(/-/g, '').slice(0, 12)}x`
  const html = new Map<string, string>()
  const text = new Map<string, string>()

  async function swap(nodes: TiptapNode[]): Promise<TiptapNode[]> {
    const out: TiptapNode[] = []
    for (const node of nodes) {
      const def = emailBlock(node.type)
      if (!def) {
        out.push(node.content ? { ...node, content: await swap(node.content) } : node)
        continue
      }
      const props = blockProps(def, node.attrs, vars)
      const inner = def.slot ? await fragment(node.content ?? []) : null
      const token = `${prefix}${html.size}`
      html.set(token, await blockHtml(def, props, inner?.html ?? null))
      text.set(token, def.text ? def.text(props, inner?.text ?? '') : inner?.text ?? '')
      out.push({ type: 'paragraph', content: [{ type: 'text', text: token }] })
    }
    return out
  }

  async function fragment(nodes: TiptapNode[]): Promise<Rendered> {
    const r = await renderDoc({ type: 'doc', content: await swap(nodes) })
    return {
      html: r.html.replace(new RegExp(`<p\\b[^>]*>(${prefix}\\d+)</p>`, 'g'), (m, t: string) => html.get(t) ?? m),
      text: r.text.replace(new RegExp(`${prefix}\\d+`, 'g'), t => (text.get(t) ?? t).trim())
    }
  }

  return await fragment(doc.content ?? [])
}
