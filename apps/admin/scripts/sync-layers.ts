import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { downloadTemplate } from 'giget'
import { LAYERS } from '../layers'
import { sourceOf } from './lib/resolve'
import { readLock, resolveAll, writeLock } from './lib/lock'

// Fetch each selected layer into _layers/<id>/.
//
// Resolution (a range / 'latest' -> a concrete tag) is NOT done here — that's
// layers:update's job, and it records the result in layers.lock.json. This step
// just reads the lock and fetches the exact ref it pins, like `npm ci`, so a
// build is reproducible. On a first run with no lock (e.g. a fresh `bun run
// setup`), resolve once and write it so setup still works unattended — with no
// tags in the source yet, every layer resolves to `master`, i.e. today's behaviour.
//
// `--only <id>` fetches one layer at its locked ref and never resolves: the
// worker and public images use it to fetch the mail kernel alone.
//
// Each fetched layer gets a stamp, _layers/<id>/.layer-ref, holding the
// `<source>#<ref>` it was fetched from (written after the download, since
// giget's forceClean wipes the directory). `--if-stale` fetches only layers
// whose stamp is missing or differs from the lock, and makes no network calls
// when every layer is current: the root `ensure` script runs it before dev,
// test and typecheck so a pull that moves the lock can't leave Nuxt hanging on
// a layer it can't load.

const ifStale = process.argv.includes('--if-stale')

if (process.env.NUXTINATOR_SOURCE_DIR) {
  if (!ifStale) console.log(`NUXTINATOR_SOURCE_DIR is set — layers load from ${process.env.NUXTINATOR_SOURCE_DIR}, nothing to fetch.`)
  process.exit(0)
}

const onlyAt = process.argv.indexOf('--only')
const only = onlyAt >= 0 ? process.argv[onlyAt + 1] : null
if (onlyAt >= 0 && (!only || !LAYERS.some(l => l.id === only))) {
  console.error(`--only needs a layer id from layers.ts (${LAYERS.map(l => l.id).join(', ')})`)
  process.exit(1)
}

let lock = readLock()
if (only && !lock?.[only]) {
  console.error(`layers.lock.json has no entry for ${only}: run 'bun run layers:update' and commit the lock`)
  process.exit(1)
}
if (!lock) {
  console.log('No layers.lock.json — resolving once from layers.ts…')
  lock = resolveAll(LAYERS, process.env.LAYER_SOURCE_TOKEN).lock
  writeLock(lock)
}

const pinned = lock
const stampFile = (id: string) => `_layers/${id}/.layer-ref`
const readStamp = (id: string) => existsSync(stampFile(id)) ? readFileSync(stampFile(id), 'utf8').trim() : null
const refOf = (id: string) => pinned[id]?.ref ?? 'master'
const urlOf = (l: (typeof LAYERS)[number]) => `${sourceOf(l)}#${refOf(l.id)}`

const selected = (only ? LAYERS.filter(l => l.id === only) : LAYERS)
  .filter(l => !ifStale || readStamp(l.id) !== urlOf(l))
if (ifStale && selected.length === 0) process.exit(0)

for (const l of selected) {
  const ref = refOf(l.id)
  const url = urlOf(l)
  console.log(`Fetching ${l.id} @ ${ref}`)
  try {
    await downloadTemplate(url, { dir: `_layers/${l.id}`, forceClean: true })
  } catch (err) {
    console.error(`\nCould not fetch layer ${l.id} @ ${ref} (${url}):\n  ${err instanceof Error ? err.message : String(err)}`)
    if (ifStale) console.error(`\nThe admin app can't load without it. Run \`bun run setup\` once you're online.`)
    process.exit(1)
  }
  writeFileSync(stampFile(l.id), url + '\n')
}

if (ifStale) console.log(`Fetched ${selected.length} stale layer${selected.length === 1 ? '' : 's'}.`)
else console.log(`\nFetched ${selected.length} layer${selected.length === 1 ? '' : 's'}. Run 'bun install' to hoist their deps via workspaces.`)
