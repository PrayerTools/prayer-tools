// Turns a WordPress export (WXR) of one campaign's prayer fuel, as offered for
// download by the prayerpoints.prayer.tools libraries, into a content pack
// folder for `pt libraries push`. Each published `landing` post is one entry:
// its day counts from the earliest post date (day 1), its language comes from
// `post_language`, and its body goes through the WordPress importer's
// Gutenberg-to-Tiptap conversion.
// Usage: bun run scripts/wxr-fuel-pack.ts <export.xml> <out-dir> --key <key> --title <title>
//   [--description …] [--series …] [--edition …] [--license own] [--license-note …]
//   [--credit Prayer.Tools] [--topic ramadan]… [--template ramadan]…
import { readFileSync } from 'node:fs'
import { parseArgs } from 'node:util'
import { parseDocument, DomUtils } from 'htmlparser2'
import type { Element } from 'domhandler'
import type { TiptapDoc, TiptapNode } from '@prayertools/shared/db/schema'
import { isLanguage } from '@prayertools/shared/languages'
import { LICENSES } from '@prayertools/shared/content'
import { htmlToDoc } from './wp-import/fuel'
import { languageOf } from './wp-import/wp'
import { writePackFolder } from '../apps/cli/src/packs'

const { values: opts, positionals } = parseArgs({
  allowPositionals: true,
  options: {
    'key': { type: 'string' },
    'title': { type: 'string' },
    'description': { type: 'string' },
    'series': { type: 'string' },
    'edition': { type: 'string' },
    'license': { type: 'string', default: 'own' },
    'license-note': { type: 'string' },
    'credit': { type: 'string', default: 'Prayer.Tools' },
    'topic': { type: 'string', multiple: true, default: [] },
    'template': { type: 'string', multiple: true, default: [] }
  }
})
const [xmlPath, outDir] = positionals
if (!xmlPath || !outDir || !opts.key || !opts.title) {
  throw new Error('Usage: bun run scripts/wxr-fuel-pack.ts <export.xml> <out-dir> --key <key> --title <title> […]')
}
if (!(LICENSES as readonly string[]).includes(opts.license!)) throw new Error(`--license must be one of ${LICENSES.join(', ')}`)

const child = (el: Element, name: string) => DomUtils.getElementsByTagName(name, el.children, false, 1)[0]
const text = (el: Element, name: string) => {
  const c = child(el, name)
  return c ? DomUtils.textContent(c).trim() : ''
}

const rss = parseDocument(readFileSync(xmlPath, 'utf8'), { xmlMode: true })
const posts = DomUtils.getElementsByTagName('item', rss).flatMap((item) => {
  if (text(item, 'wp:post_type') !== 'landing' || text(item, 'wp:status') !== 'publish') return []
  const meta = new Map(DomUtils.getElementsByTagName('wp:postmeta', item.children, false)
    .map(pm => [text(pm, 'wp:meta_key'), text(pm, 'wp:meta_value')]))
  const date = text(item, 'wp:post_date').slice(0, 10)
  const html = child(item, 'content:encoded')
  return [{ title: text(item, 'title'), date, language: languageOf(meta.get('post_language') || 'en_US'), html: html ? DomUtils.textContent(html) : '' }]
})
if (!posts.length) throw new Error(`No published landing posts in ${xmlPath}`)

// Authors typed "---" as a separator, often beside a real one: those become
// one horizontal rule. A link written as "(https://…)" loses its brackets.
function tidyDoc(doc: TiptapDoc): TiptapDoc {
  const isDashes = (b: TiptapNode) => (b.type === 'paragraph' || b.type === 'heading')
    && b.content?.length === 1 && /^\s*[-–—]{3,}\s*$/.test(b.content[0]!.text ?? '')
  const blocks = (doc.content ?? []).map(b => isDashes(b) ? { type: 'horizontalRule' } : fixLinks(b))
    .filter((b, i, all) => b.type !== 'horizontalRule' || (i > 0 && all[i - 1]!.type !== 'horizontalRule'))
  while (blocks.at(-1)?.type === 'horizontalRule') blocks.pop()
  return { ...doc, content: blocks }
}

function fixLinks(node: TiptapNode): TiptapNode {
  const marks = node.marks?.map(m => m.type === 'link' && typeof m.attrs?.href === 'string'
    ? { ...m, attrs: { ...m.attrs, href: m.attrs.href.replace(/^(?:https?:\/\/)?\((https?:\/\/[^)\s]+)\)$/, '$1') } }
    : m)
  return { ...node, ...(marks ? { marks } : {}), ...(node.content ? { content: node.content.map(fixLinks) } : {}) }
}

const DAY_MS = 86_400_000
const first = Math.min(...posts.map(p => Date.parse(`${p.date}T00:00:00Z`)))
const entries: { day: number, language: string, doc: unknown }[] = []
const seen = new Set<string>()
const report: string[] = []
for (const p of posts.sort((a, b) => a.date.localeCompare(b.date))) {
  const day = Math.round((Date.parse(`${p.date}T00:00:00Z`) - first) / DAY_MS) + 1
  if (!isLanguage(p.language)) {
    report.push(`skipped "${p.title}": ${p.language} isn't a prayer.tools language`)
    continue
  }
  if (seen.has(`${day}:${p.language}`)) throw new Error(`Day ${day} (${p.language}) appears twice: "${p.title}"`)
  seen.add(`${day}:${p.language}`)
  const { doc, unknown } = htmlToDoc(p.html)
  if (unknown.length) report.push(`day ${day} ${p.language}: dropped or approximated ${unknown.join(', ')}`)
  entries.push({ day, language: p.language, doc: tidyDoc(doc) })
}

const pack = {
  key: opts.key,
  title: opts.title,
  ...(opts.series ? { series: opts.series } : {}),
  ...(opts.edition ? { edition: opts.edition } : {}),
  description: opts.description ?? null,
  cadence: 'daily',
  source_language: 'en',
  license: opts.license,
  license_note: opts['license-note'] ?? null,
  credit: opts.credit,
  topics: opts.topic,
  template_keys: opts.template,
  entries
}
writePackFolder(outDir, pack, [])
const counts = Object.entries(Object.groupBy(entries, e => e.language)).map(([l, es]) => `${l}: ${es!.length} days`)
console.error(`${opts.title} → ${outDir}\n  ${[...counts, ...report].join('\n  ')}`)
