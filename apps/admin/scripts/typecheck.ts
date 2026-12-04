// `nuxt typecheck`, failing only on errors in this repo's code. Errors inside
// the fetched Nuxtinator layers (or a NUXTINATOR_SOURCE_DIR checkout) are
// counted and reported but don't fail the check, since they're fixed upstream.
import * as path from 'node:path'

const appDir = path.resolve(import.meta.dirname, '..')
const repoRoot = path.resolve(appDir, '../..')
const layersDir = path.join(appDir, '_layers')

const proc = Bun.spawn(['bunx', 'nuxt', 'typecheck'], { cwd: appDir, stdout: 'pipe', stderr: 'pipe' })
const [out, err, code] = await Promise.all([new Response(proc.stdout).text(), new Response(proc.stderr).text(), proc.exited])

const ERROR = /^(.+?)\(\d+,\d+\): error TS\d+:/
const inRepoCode = (file: string): boolean => {
  const abs = path.resolve(appDir, file)
  return abs.startsWith(repoRoot + path.sep) && !abs.startsWith(layersDir + path.sep) && !abs.includes(`${path.sep}node_modules${path.sep}`)
}

// vue-tsc can print the same error twice; each error's detail lines follow it indented.
const own = new Map<string, string[]>()
const skipped = new Set<string>()
let current: string[] | null = null
for (const line of `${out}\n${err}`.split('\n')) {
  const m = line.match(ERROR)
  if (m) {
    current = null
    if (!inRepoCode(m[1]!)) skipped.add(m[0])
    else if (!own.has(m[0])) own.set(m[0], current = [line])
  } else if (current && /^\s+\S/.test(line)) {
    current.push(line)
  } else {
    current = null
  }
}

for (const block of own.values()) console.error(block.join('\n'))
if (skipped.size) console.log(`Skipped ${skipped.size} type error(s) inside Nuxtinator layers.`)

if (own.size) {
  console.error(`${own.size} type error(s) in the admin app.`)
  process.exit(1)
}
// A failure with no parseable errors (a crash, a config error) still fails.
if (code !== 0 && !skipped.size) {
  console.error(out, err)
  process.exit(code)
}
console.log('Admin typecheck passed.')
