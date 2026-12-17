// Component blocks: an email block is one definition (its fields and a Vue
// render function with email-safe inline styles). The editor node, its
// settings form, the editor preview and the sent HTML all come from it.
// Plain TypeScript with `h()`, so the worker can render blocks without a
// Vue compiler.
import type { VNode, VNodeChild } from 'vue'

export type BlockFieldType = 'text' | 'textarea' | 'url' | 'color' | 'number' | 'select' | 'image'

export interface BlockField {
  type: BlockFieldType
  label: string
  default?: string | number
  help?: string
  options?: { label: string, value: string }[]
  min?: number
  max?: number
  step?: number
}

export type BlockProps = Record<string, string | number>

export interface EmailBlockDef {
  // Stored node type, unique across blocks.
  type: string
  label: string
  icon: string
  fields: Record<string, BlockField>
  // The block holds other blocks, passed to `render` as `slot`.
  slot?: boolean
  render: (props: BlockProps, slot: () => VNodeChild) => VNode
  // Plain-text version; `inner` is the text of the blocks it holds.
  text?: (props: BlockProps, inner: string) => string
}

export function defineEmailBlock(def: EmailBlockDef): EmailBlockDef {
  return def
}

const registry = new Map<string, EmailBlockDef>()

// A repeat registration with the same type replaces it.
export function registerEmailBlock(def: EmailBlockDef): void {
  registry.set(def.type, def)
}

export function emailBlocks(): EmailBlockDef[] {
  return [...registry.values()]
}

export function emailBlock(type: string | undefined): EmailBlockDef | undefined {
  return type ? registry.get(type) : undefined
}

export function blockDefaults(def: EmailBlockDef): BlockProps {
  const out: BlockProps = {}
  for (const [key, f] of Object.entries(def.fields)) if (f.default !== undefined) out[key] = f.default
  return out
}

// Stored attributes over the defaults, with `{placeholders}` filled in text
// fields when `vars` is given.
export function blockProps(def: EmailBlockDef, attrs: Record<string, unknown> | undefined, vars: Record<string, string> | null): BlockProps {
  const out = blockDefaults(def)
  for (const [key, f] of Object.entries(def.fields)) {
    const v = attrs?.[key]
    if (v === undefined || v === null || v === '') continue
    if (f.type === 'number') {
      const n = Number(v)
      if (Number.isFinite(n)) out[key] = Math.min(f.max ?? n, Math.max(f.min ?? n, n))
    } else {
      out[key] = String(v)
    }
  }
  if (vars) {
    for (const [key, f] of Object.entries(def.fields)) {
      if ((f.type === 'text' || f.type === 'textarea') && typeof out[key] === 'string') {
        out[key] = (out[key] as string).replace(/\{([a-z_]+)\}/g, (m, k: string) => (k in vars ? vars[k]! : m))
      }
    }
  }
  return out
}

export function safeHref(url: unknown): string {
  const u = typeof url === 'string' ? url.trim() : ''
  return /^(https?:|mailto:|tel:)/i.test(u) ? u : '#'
}

export function safeImage(url: unknown): string | null {
  const u = typeof url === 'string' ? url.trim() : ''
  return /^https?:\/\/\S+$/i.test(u) ? u : null
}

export function safeHex(color: unknown, fallback: string): string {
  const c = typeof color === 'string' ? color.trim() : ''
  return /^#[0-9a-f]{3}([0-9a-f]{3})?$/i.test(c) ? c : fallback
}
