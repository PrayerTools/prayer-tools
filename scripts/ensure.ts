// Keep a checkout runnable after a pull: fetch the Nuxtinator layers whose
// locked ref moved (`sync-layers --if-stale`, no network when all are current),
// then `bun install`, which is quick when nothing changed. The root dev, test
// and typecheck scripts run this first; `bun run setup` stays the full refetch.
//
// Runs hold a lock, because two `bun install`s at once (dev:admin and
// dev:public started together) fail relinking bins with EEXIST. The lock
// records its owner's PID, and a waiting run takes it over only once that
// process is gone, however long the owner takes. Install output is shown only
// when it fails.
// Usage: bun run ensure
import { mkdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs'
import * as path from 'node:path'

const root = path.resolve(import.meta.dirname, '..')
const lockDir = path.join(root, 'node_modules/.cache/pt-ensure.lock')
const pidFile = path.join(lockDir, 'pid')
// Only the holder of this guard may remove a stale lock, and it checks again
// that the lock is stale while holding it. Otherwise two waiters could both
// judge a dead owner's lock stale, and the slower one would delete the lock the
// faster one had just taken.
const guardDir = `${lockDir}.takeover`
// The guard is held for a few milliseconds; one older than this was left by a
// run killed while holding it.
const GUARD_STALE_MS = 5_000
// A lock with no PID was left by a run killed between creating it and writing
// the PID; past this age it's taken over.
const NO_PID_STALE_MS = 10_000

function alive(pid: number) {
  try {
    process.kill(pid, 0)
    return true
  } catch (err) {
    // EPERM: the process exists but belongs to someone else.
    return (err as NodeJS.ErrnoException).code === 'EPERM'
  }
}

function isStale() {
  let pid: number
  try {
    pid = Number(readFileSync(pidFile, 'utf8'))
  } catch {
    return Date.now() - statSync(lockDir).mtimeMs > NO_PID_STALE_MS
  }
  return !Number.isInteger(pid) || pid <= 0 || !alive(pid)
}

function takeOverIfStale() {
  try {
    mkdirSync(guardDir)
  } catch {
    try {
      if (Date.now() - statSync(guardDir).mtimeMs > GUARD_STALE_MS) rmSync(guardDir, { recursive: true, force: true })
    } catch {}
    return
  }
  try {
    if (isStale()) rmSync(lockDir, { recursive: true, force: true })
  } catch {
    // The lock vanished (its owner released it): nothing to take over.
  } finally {
    rmSync(guardDir, { recursive: true, force: true })
  }
}

let held = false

async function acquire() {
  mkdirSync(path.dirname(lockDir), { recursive: true })
  for (;;) {
    try {
      mkdirSync(lockDir)
      held = true
      writeFileSync(pidFile, String(process.pid))
      return
    } catch (err) {
      if ((err as NodeJS.ErrnoException).code !== 'EEXIST') throw err
    }
    takeOverIfStale()
    await Bun.sleep(200)
  }
}

const release = () => {
  if (held) rmSync(lockDir, { recursive: true, force: true })
  held = false
}

// Children run with Bun.spawn, not spawnSync, so these handlers run as soon as
// the signal arrives: stop the child, free the lock, exit.
let child: ReturnType<typeof Bun.spawn> | undefined
for (const [sig, exitCode] of [['SIGINT', 130], ['SIGTERM', 143]] as const) {
  process.on(sig, () => {
    child?.kill(sig)
    release()
    process.exit(exitCode)
  })
}

async function run(cmd: string[], cwd: string, quiet: boolean) {
  child = Bun.spawn(cmd, {
    cwd,
    stdin: 'inherit',
    stdout: quiet ? 'pipe' : 'inherit',
    stderr: quiet ? 'pipe' : 'inherit'
  })
  const proc = child
  const [code, out, err] = await Promise.all([
    proc.exited,
    quiet ? new Response(proc.stdout as ReadableStream).text() : '',
    quiet ? new Response(proc.stderr as ReadableStream).text() : ''
  ])
  child = undefined
  return { code, out, err }
}

await acquire()

let code = 0
try {
  code = (await run(['bun', 'scripts/sync-layers.ts', '--if-stale'], path.join(root, 'apps/admin'), false)).code
  if (code === 0) {
    const install = await run(['bun', 'install'], root, true)
    code = install.code
    if (code !== 0) {
      process.stdout.write(install.out)
      process.stderr.write(install.err)
    }
  }
} finally {
  release()
}
process.exit(code)
