// Keep a checkout runnable after a pull: fetch the Nuxtinator layers whose
// locked ref moved (`sync-layers --if-stale`, no network when all are current),
// then `bun install`, which is quick when nothing changed. The root dev, test
// and typecheck scripts run this first; `bun run setup` stays the full refetch.
//
// Runs hold a lock, because two `bun install`s at once (dev:admin and
// dev:public started together) fail relinking bins with EEXIST. Install output
// is shown only when it fails.
// Usage: bun run ensure
import { mkdirSync, rmSync, statSync } from 'node:fs'
import * as path from 'node:path'

const root = path.resolve(import.meta.dirname, '..')
const lockDir = path.join(root, 'node_modules/.cache/pt-ensure.lock')
const STALE_MS = 5 * 60_000

async function acquire() {
  mkdirSync(path.dirname(lockDir), { recursive: true })
  for (;;) {
    try {
      mkdirSync(lockDir)
      return
    } catch (err) {
      if ((err as NodeJS.ErrnoException).code !== 'EEXIST') throw err
    }
    // A run that was killed leaves its lock behind; take it over once it's old.
    try {
      if (Date.now() - statSync(lockDir).mtimeMs > STALE_MS) rmSync(lockDir, { recursive: true, force: true })
    } catch {}
    await Bun.sleep(200)
  }
}

const release = () => rmSync(lockDir, { recursive: true, force: true })

await acquire()
for (const sig of ['SIGINT', 'SIGTERM'] as const) {
  process.on(sig, () => {
    release()
    process.exit(130)
  })
}

let code = 0
try {
  const layers = Bun.spawnSync(['bun', 'scripts/sync-layers.ts', '--if-stale'], {
    cwd: path.join(root, 'apps/admin'),
    stdio: ['inherit', 'inherit', 'inherit']
  })
  code = layers.exitCode ?? 1
  if (code === 0) {
    const install = Bun.spawnSync(['bun', 'install'], { cwd: root, stdout: 'pipe', stderr: 'pipe' })
    code = install.exitCode ?? 1
    if (code !== 0) {
      process.stdout.write(install.stdout)
      process.stderr.write(install.stderr)
    }
  }
} finally {
  release()
}
process.exit(code)
