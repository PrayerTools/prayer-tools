// Builder emails keep one design (the source language's document, every text
// block and component block carrying a `uid`) and, for each other language,
// only its words: the inline content of a text block by `uid`, and a component
// block's text fields by `uid.field`. A language's document is the design with
// its words put in; a word not translated keeps the source text.
import { emailBlock } from './blocks'
import type { EmailVersions, TiptapDoc, TiptapNode } from './types'

export const TEXT_BLOCK_TYPES = ['paragraph', 'heading']

export type TextPieces = Record<string, TiptapNode[] | string>

function uidOf(n: TiptapNode): string | null {
  const uid = n.attrs?.uid
  return typeof uid === 'string' && uid ? uid : null
}

// The words of a document, by block id.
export function extractTexts(doc: TiptapDoc | undefined): TextPieces {
  const out: TextPieces = {}
  const walk = (nodes: TiptapNode[] | undefined) => {
    for (const n of nodes ?? []) {
      const uid = uidOf(n)
      if (uid && TEXT_BLOCK_TYPES.includes(n.type) && n.content?.length) out[uid] = n.content
      const def = uid ? emailBlock(n.type) : undefined
      if (def) {
        for (const [key, f] of Object.entries(def.fields)) {
          const v = n.attrs?.[key]
          if ((f.type === 'text' || f.type === 'textarea') && typeof v === 'string' && v.trim()) out[`${uid}.${key}`] = v
        }
      }
      walk(n.content)
    }
  }
  walk(doc?.content)
  return out
}

// The design with `texts` put in where they exist.
export function applyTexts(design: TiptapDoc, texts: TextPieces): TiptapDoc {
  const map = (n: TiptapNode): TiptapNode => {
    const uid = uidOf(n)
    let out: TiptapNode = n
    if (uid) {
      const inline = texts[uid]
      if (Array.isArray(inline) && TEXT_BLOCK_TYPES.includes(n.type)) out = { ...out, content: inline }
      const fields = Object.entries(texts).filter(([k]) => k.startsWith(`${uid}.`))
      if (fields.length) out = { ...out, attrs: { ...out.attrs, ...Object.fromEntries(fields.map(([k, v]) => [k.slice(uid.length + 1), v])) } }
    }
    return out.content ? { ...out, content: out.content.map(map) } : out
  }
  return { ...design, content: (design.content ?? []).map(map) }
}

// How many of the design's words `texts` leaves untranslated.
export function untranslatedCount(design: TiptapDoc | undefined, texts: TextPieces | undefined): number {
  const have = texts ?? {}
  return Object.keys(extractTexts(design)).filter(k => have[k] === undefined).length
}

// Each translation's document rebuilt from the source design and its words.
export function deriveTranslations(versions: EmailVersions, source: string): EmailVersions {
  const design = versions[source]?.content
  if (!design) return versions
  return Object.fromEntries(Object.entries(versions).map(([lang, v]) =>
    [lang, lang === source || !v.texts ? v : { ...v, content: applyTexts(design, v.texts) }]))
}
