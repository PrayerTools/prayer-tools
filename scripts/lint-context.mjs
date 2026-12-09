#!/usr/bin/env node
// Lints a repo's Markdown for privacy leaks and stale claims. Runs under Node or Bun with no dependencies,
// so the same file works in any repo and in CI. `node scripts/lint-context.mjs --help` lists the options.
import { execFileSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'

const HELP = `Usage: lint-context.mjs [options]

Checks every Markdown file git tracks (or would track) for:
  privacy  secrets, connection strings with passwords, local machine paths, denylisted terms,
           and in public mode also IP addresses, email addresses, UUIDs, long numeric IDs,
           and mentions of the private shared-context repo
  stale    broken relative links, backticked repo paths that don't exist, run commands whose
           script or file is missing, identifiers that no longer appear in the code,
           decision files without a status, docs whose linked code changed a lot since,
           and in private mode lessons whose "(seen YYYY-MM)" is over a year old

Options:
  --dir <path>      repo to lint (default: the git repo containing the current directory)
  --private         the repo is private: skip the public-only privacy checks
  --only <group>    privacy or stale
  --skip <rules>    comma-separated rule names to skip (e.g. identifier,doc-age)
  --files <list>    comma-separated Markdown files to lint instead of all of them
  --help            show this help

Denylist (private terms that must never appear; matches are reported by entry number, never by value):
  CONTEXT_LINT_DENYLIST       newline- or comma-separated terms
  CONTEXT_LINT_DENYLIST_FILE  file(s) with one term per line, separated by "${path.delimiter}"

Config: optional .lint-context.json at the repo root:
  { "allowEmailDomains": [], "allowIps": [], "ignoreFiles": [], "codeDirs": [] }
  codeDirs are extra (e.g. gitignored, fetched) folders searched for identifiers.

Ignore one line by putting "lint-context-ignore" on it or on the line above (e.g. in an HTML comment).
Exit code 1 when there are errors; warnings and notes don't fail.`

const args = process.argv.slice(2)
const opt = { dir: null, private: false, only: null, skip: new Set(), files: null }
for (let i = 0; i < args.length; i++) {
  const a = args[i]
  if (a === '--help' || a === '-h') { console.log(HELP); process.exit(0) }
  else if (a === '--dir') opt.dir = args[++i]
  else if (a === '--private') opt.private = true
  else if (a === '--only') opt.only = args[++i]
  else if (a === '--skip') for (const r of args[++i].split(',')) opt.skip.add(r.trim())
  else if (a === '--files') opt.files = args[++i].split(',').map(s => s.trim()).filter(Boolean)
  else { console.error(`Unknown option: ${a}\n\n${HELP}`); process.exit(2) }
}

const git = (cwd, ...a) => execFileSync('git', a, { cwd, encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'ignore'] })
const root = git(opt.dir ? path.resolve(opt.dir) : process.cwd(), 'rev-parse', '--show-toplevel').trim()
const config = (() => {
  const p = path.join(root, '.lint-context.json')
  return fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')) : {}
})()
const exists = p => fs.existsSync(p)
const ignoredCache = new Map()
const isIgnored = rel => {
  if (!ignoredCache.has(rel)) {
    let ignored = false
    try { git(root, 'check-ignore', '-q', '--no-index', rel); ignored = true } catch {}
    ignoredCache.set(rel, ignored)
  }
  return ignoredCache.get(rel)
}
const runs = group => !opt.only || opt.only === group
const on = rule => !opt.skip.has(rule)

// Files

const SKIP_PREFIXES = ['node_modules/', 'third_party/', 'vendor/', ...(config.ignoreFiles ?? [])]
const listed = git(root, 'ls-files', '-co', '--exclude-standard', '-z').split('\0').filter(Boolean)
const mdFiles = (opt.files
  ? opt.files.map(f => path.relative(root, path.isAbsolute(f) || !exists(path.join(root, f)) ? path.resolve(process.cwd(), f) : path.join(root, f)))
  : listed.filter(f => f.endsWith('.md'))
).filter(f => !SKIP_PREFIXES.some(p => f.startsWith(p) || f.includes(`/${p}`)) && exists(path.join(root, f)))

// Findings

const findings = []
const report = (file, line, col, level, rule, message) => findings.push({ file, line, col, level, rule, message })

// Privacy rules

const SECRET_PATTERNS = [
  ['private key', /-----BEGIN [A-Z ]*PRIVATE KEY-----/],
  ['Stripe key', /\b[sprk]k_(?:live|test)_[0-9A-Za-z]{16,}/],
  ['API key (sk-)', /\bsk-[A-Za-z0-9_-]{20,}/],
  ['GitHub token', /\b(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})/],
  ['Slack token', /\bxox[abprs]-[A-Za-z0-9-]{10,}/],
  ['AWS access key', /\bAKIA[0-9A-Z]{16}\b/],
  ['Mailgun key', /\bkey-[0-9a-f]{32}\b/],
  ['Google API key', /\bAIza[0-9A-Za-z_-]{35}\b/],
  ['DigitalOcean token', /\bdo[opr]_v1_[a-f0-9]{64}\b/],
  ['bearer token', /\bBearer\s+[A-Za-z0-9._~+/-]{30,}=*/],
]
const LOCAL_HOSTS = /^(localhost|127\.0\.0\.1|0\.0\.0\.0|\[?::1\]?|host\.docker\.internal|[a-z0-9_-]+)$/i
const PLACEHOLDER = /^(<[^>]*>|\$\{?[\w]*\}?|\*+|…|\.\.\.|x+|password|pass|pw|secret|changeme|example|test)$/i
const EMAIL_ALLOWED = d => /(^|\.)(example\.(com|org|net)|example|test|invalid|localhost)$/i.test(d)
  || d === 'users.noreply.github.com'
  || (config.allowEmailDomains ?? []).some(a => d === a || d.endsWith(`.${a}`))
const ipLevel = ip => {
  const o = ip.split('.').map(Number)
  if (o.some(n => n > 255)) return null
  if ((config.allowIps ?? []).includes(ip)) return null
  if (o[0] === 127 || ip === '0.0.0.0' || ip === '255.255.255.255') return null
  if ((o[0] === 192 && o[1] === 0 && o[2] === 2) || (o[0] === 198 && o[1] === 51 && o[2] === 100) || (o[0] === 203 && o[1] === 0 && o[2] === 113)) return null
  if (o[0] === 10 || (o[0] === 172 && o[1] >= 16 && o[1] <= 31) || (o[0] === 192 && o[1] === 168) || (o[0] === 100 && o[1] >= 64 && o[1] <= 127)) return 'warning'
  return 'error'
}
const denylist = (() => {
  const terms = []
  for (const t of (process.env.CONTEXT_LINT_DENYLIST ?? '').split(/[\n,]/)) terms.push(t)
  for (const f of (process.env.CONTEXT_LINT_DENYLIST_FILE ?? '').split(path.delimiter).filter(Boolean)) {
    if (exists(f)) terms.push(...fs.readFileSync(f, 'utf8').split('\n'))
  }
  return terms.map(t => t.trim()).filter(t => t && !t.startsWith('#')).map(t => t.toLowerCase())
})()

function privacy(file, lineNo, text) {
  const at = (re, fn) => { for (const m of text.matchAll(re)) fn(m, m.index + 1) }
  if (on('secret')) for (const [kind, re] of SECRET_PATTERNS) {
    at(new RegExp(re.source, 'g'), (_, col) => report(file, lineNo, col, 'error', 'secret', `possible ${kind}`))
  }
  if (on('conn-password')) at(/\b[a-z][a-z0-9+.-]*:\/\/([^\s/:@`'"]+):([^\s/@`'"]+)@([^\s/:`'"?#]+)/gi, (m, col) => {
    const [, , pass, host] = m
    if (!LOCAL_HOSTS.test(host) && !PLACEHOLDER.test(pass)) report(file, lineNo, col, 'error', 'conn-password', 'connection string with a password for a non-local host')
  })
  if (on('local-path')) {
    at(/(?:\/Users|\/home)\/[A-Za-z0-9._-]+\/|[A-Z]:\\Users\\/g, (_, col) => report(file, lineNo, col, 'error', 'local-path', 'path on someone\'s machine'))
    at(/(?<![\w/])~\/[A-Za-z0-9._-]/g, (_, col) => report(file, lineNo, col, 'warning', 'local-path', 'home-directory path: fine for user-facing tool docs, not for anyone\'s own setup'))
  }
  if (denylist.length && on('denylist')) {
    const lower = text.toLowerCase()
    denylist.forEach((term, i) => {
      let idx = lower.indexOf(term)
      while (idx !== -1) { report(file, lineNo, idx + 1, 'error', 'denylist', `matches denylist entry #${i + 1}`); idx = lower.indexOf(term, idx + 1) }
    })
  }
  if (opt.private) return
  if (on('ip')) at(/(?<![\w.])(\d{1,3}(?:\.\d{1,3}){3})(?![\w.]*\d)/g, (m, col) => {
    if (/v$/i.test(text.slice(0, col - 1))) return
    const level = ipLevel(m[1])
    if (level) report(file, lineNo, col, level, 'ip', level === 'error' ? 'public IP address' : 'private network address (reveals infrastructure layout)')
  })
  if (on('email')) at(/(?<![\w.+-])([A-Za-z0-9._%+-]+)@([A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,})\b/g, (m, col) => {
    if (m[1] !== 'git' && !EMAIL_ALLOWED(m[2])) report(file, lineNo, col, 'error', 'email', 'email address')
  })
  if (on('uuid')) at(/\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b/gi, (_, col) => report(file, lineNo, col, 'warning', 'uuid', 'UUID (resource ID?)'))
  if (on('long-id')) at(/(?<![\w.-])\d{9,}(?![\w.-])/g, (_, col) => report(file, lineNo, col, 'warning', 'long-id', 'long number (resource ID?)'))
  if (on('shared-context')) at(/shared-context/gi, (_, col) => report(file, lineNo, col, 'error', 'shared-context', 'public repo mentions the private shared-context repo'))
}

// Stale rules

const CODE_EXT = /\.(m?[jt]sx?|cjs|vue|dart|sql|json|ya?ml|sh|toml|php|py|go|rs|swift|kt|css|html|env|example|conf|ini|xml|plist|pbxproj|xcconfig|entitlements|gradle|kts|arb|properties)$|(^|\/)(Dockerfile|Caddyfile|compose\.ya?ml|\.env\.example)$/
let corpus = null
const codeCorpus = () => {
  if (corpus) return corpus
  corpus = new Set()
  const add = f => {
    try {
      const stat = fs.statSync(f)
      if (stat.size > 2_000_000) return
      for (const w of fs.readFileSync(f, 'utf8').matchAll(/[A-Za-z_$][\w$]*/g)) corpus.add(w[0])
    } catch {}
  }
  for (const f of listed) if (CODE_EXT.test(f) && !f.endsWith('.md')) add(path.join(root, f))
  const walk = d => {
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      if (e.name === 'node_modules' || e.name === '.git' || e.name.startsWith('.nuxt') || e.name === '.output') continue
      const p = path.join(d, e.name)
      if (e.isDirectory()) walk(p)
      else if (CODE_EXT.test(e.name)) add(p)
    }
  }
  for (const d of config.codeDirs ?? []) if (exists(path.join(root, d))) walk(path.join(root, d))
  return corpus
}
const IDENT = [
  /^(?:[A-Za-z_$][\w$]*\.)*([A-Za-z_$][\w$]*)\(.*\)$/,     // fn() / obj.fn(a, b)
  /^([a-z][a-z0-9]*(?:[A-Z][a-z0-9]*)+)$/,                  // camelCase
  /^([A-Z][a-z0-9]+(?:[A-Z][a-z0-9]+)+)$/,                  // PascalCase
  /^([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+)(?:=.*)?$/,              // ENV_VAR or ENV_VAR=value
  /^([a-z][a-z0-9]*(?:_[a-z0-9]+)+)$/,                      // snake_case (tables, columns)
]
const pkgScripts = new Map()
const scriptsAt = dir => {
  if (!pkgScripts.has(dir)) {
    const p = path.join(root, dir, 'package.json')
    pkgScripts.set(dir, exists(p) ? Object.keys(JSON.parse(fs.readFileSync(p, 'utf8')).scripts ?? {}) : null)
  }
  return pkgScripts.get(dir)
}
const relExists = (fileDir, p) => {
  const clean = p.replace(/\/$/, '')
  return exists(path.join(root, clean)) || exists(path.join(root, fileDir, clean))
}
const pathAnchored = (fileDir, p) => {
  const first = p.replace(/^\.\//, '').split('/')[0]
  return p.startsWith('../') || exists(path.join(root, first)) || exists(path.join(root, fileDir, first)) || isIgnored(first)
}

function commands(file, lineNo, text) {
  const fileDir = path.dirname(file)
  for (const m of text.matchAll(/\b(?:bun|npm|pnpm|yarn) run\s+([^`|&;]*)/g)) {
    const toks = m[1].trim().split(/\s+/)
    let cwd = '.', name = null
    for (let i = 0; i < toks.length; i++) {
      if (toks[i] === '--cwd') { cwd = toks[++i]; continue }
      if (toks[i].startsWith('-')) continue
      name = toks[i]; break
    }
    if (!name || /^["'<$]/.test(name) || !cwd || /[<$]/.test(cwd)) continue
    const col = m.index + 1
    if (name.includes('/') || /\.(m?[jt]s|cjs)$/.test(name)) {
      if (!exists(path.join(root, cwd, name)) && !exists(path.join(root, fileDir, name))) report(file, lineNo, col, 'error', 'command', `run target not found: ${path.join(cwd, name)}`)
      continue
    }
    const scripts = scriptsAt(cwd)
    if (!scripts || scripts.includes(name)) continue
    const bins = path.join(root, cwd, 'node_modules', '.bin')
    const rootBins = path.join(root, 'node_modules', '.bin')
    if (exists(path.join(bins, name)) || exists(path.join(rootBins, name))) continue
    const level = exists(bins) || exists(rootBins) ? 'error' : 'warning'
    report(file, lineNo, col, level, 'command', `no "${name}" script in ${path.join(cwd, 'package.json')}`)
  }
  for (const m of text.matchAll(/\b(?:bun|node|tsx)\s+((?:\.{1,2}\/)?[\w@./-]+\.(?:m?[jt]s|cjs))\b/g)) {
    const before = text.slice(0, m.index)
    const cd = [...before.matchAll(/\bcd\s+([^\s&;]+)/g)].pop()?.[1]
    const base = cd && !/[<$~]/.test(cd) ? cd : '.'
    if (!exists(path.join(root, base, m[1])) && !exists(path.join(root, fileDir, m[1]))) {
      report(file, lineNo, m.index + 1, cd ? 'warning' : 'error', 'command', `script file not found: ${path.join(base, m[1])}`)
    }
  }
}

function stale(file, lineNo, text, inFence, isDecision) {
  const fileDir = path.dirname(file)
  if (on('command') && !opt.private) commands(file, lineNo, text)
  if (inFence) return
  const noCode = text.replace(/`[^`]*`/g, s => ' '.repeat(s.length))
  if (on('link')) for (const m of noCode.matchAll(/!?\[[^\]]*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)|^\s*\[[^\]]+\]:\s*<?(\S+?)>?(?:\s|$)/g)) {
    let target = m[1] ?? m[2]
    if (/^([a-z][a-z0-9+.-]*:|#|\/\/)/i.test(target) || /[{<]/.test(target)) continue
    target = target.split('#')[0].split('?')[0]
    if (!target) continue
    try { target = decodeURI(target) } catch {}
    const abs = target.startsWith('/') ? path.join(root, target) : path.join(root, fileDir, target)
    const rel = path.relative(root, abs)
    if (!exists(abs) && !rel.startsWith('..') && !isIgnored(rel)) report(file, lineNo, m.index + 1, 'error', 'link', `broken link: ${m[1] ?? m[2]}`)
    if (!exists(abs) && rel.startsWith('..')) report(file, lineNo, m.index + 1, 'error', 'link', `link points outside the repo: ${m[1] ?? m[2]}`)
  }
  if (opt.private || isDecision) return
  for (const m of text.matchAll(/`([^`]+)`/g)) {
    const span = m[1].trim(), col = m.index + 1
    if (on('path') && /^[\w.@[\]-]+(\/[\w.@[\]-]*)+$/.test(span) && !span.startsWith('@') && pathAnchored(fileDir, span)) {
      const clean = span.replace(/^\.\//, '')
      if (!relExists(fileDir, clean) && !isIgnored(clean.replace(/\/$/, '')) && !isIgnored(path.join(fileDir, clean).replace(/\/$/, ''))) {
        report(file, lineNo, col, 'error', 'path', `path not found: ${span}`)
      }
      continue
    }
    if (on('identifier')) for (const re of IDENT) {
      const im = span.match(re)
      if (!im) continue
      if (!codeCorpus().has(im[1])) report(file, lineNo, col, 'warning', 'identifier', `not found in the code: ${im[1]}`)
      break
    }
  }
}

// Doc age: linked code that changed a lot since the doc's last commit.

const commitCount = new Map()
function docAge(file, text) {
  let last
  try { last = git(root, 'log', '-1', '--format=%H %cs', '--', file).trim() } catch { return }
  if (!last) return
  const [sha, date] = last.split(' ')
  const fileDir = path.dirname(file)
  const targets = new Set()
  for (const m of text.matchAll(/\]\(([^)#\s]+)/g)) if (!/^[a-z]+:/i.test(m[1])) targets.add(path.relative(root, path.join(root, fileDir, m[1])))
  for (const m of text.matchAll(/`([\w.@[\]-]+(?:\/[\w.@[\]-]*)+)`/g)) {
    const p = m[1].replace(/\/$/, '')
    if (exists(path.join(root, p))) targets.add(p)
    else if (exists(path.join(root, fileDir, p))) targets.add(path.join(fileDir, p))
  }
  const counts = []
  for (const t of targets) {
    if (t.startsWith('..') || t === file || t.endsWith('.md') || !exists(path.join(root, t)) || !fs.statSync(path.join(root, t)).isFile() || isIgnored(t)) continue
    const key = `${sha}:${t}`
    if (!commitCount.has(key)) {
      let n = 0
      try { n = Number(git(root, 'rev-list', '--count', `${sha}..HEAD`, '--', t).trim()) } catch {}
      commitCount.set(key, n)
    }
    if (commitCount.get(key) > 0) counts.push([t, commitCount.get(key)])
  }
  const total = counts.reduce((s, [, n]) => s + n, 0)
  if (counts.some(([, n]) => n >= 5) || total >= 15) {
    const top = counts.sort((a, b) => b[1] - a[1]).slice(0, 3).map(([t, n]) => `${t} (${n})`).join(', ')
    report(file, 1, 1, 'note', 'doc-age', `last updated ${date}; linked code has ${total} commits since: ${top}`)
  }
}

// Run

const today = new Date()
for (const file of mdFiles) {
  const text = fs.readFileSync(path.join(root, file), 'utf8')
  const lines = text.split('\n')
  const isDecision = /(^|\/)context\/decisions\//.test(file)
  if (runs('stale') && isDecision && on('decision-status')) {
    if (!/^\*\*Status:\*\*/m.test(text)) report(file, 1, 1, 'warning', 'decision-status', 'decision file has no **Status:** line')
    if (!/^\d{4}-\d{2}-\d{2}-[a-z0-9-]+\.md$/.test(path.basename(file)) && path.basename(file) !== 'README.md') report(file, 1, 1, 'warning', 'decision-status', 'decision file name is not YYYY-MM-DD-<slug>.md')
  }
  let fence = null
  lines.forEach((line, i) => {
    const fm = line.match(/^\s*(```|~~~)/)
    const ignored = line.includes('lint-context-ignore') || (i > 0 && lines[i - 1].includes('lint-context-ignore'))
    if (!ignored) {
      if (runs('privacy')) privacy(file, i + 1, line)
      if (runs('stale') && !fm) stale(file, i + 1, line, fence !== null, isDecision)
      if (runs('stale') && opt.private && on('seen-date')) for (const m of line.matchAll(/\(seen (\d{4})-(\d{2})\)/g)) {
        const months = (today.getFullYear() - Number(m[1])) * 12 + today.getMonth() + 1 - Number(m[2])
        if (months > 12) report(file, i + 1, m.index + 1, 'warning', 'seen-date', `lesson last confirmed ${m[1]}-${m[2]}: re-check it`)
      }
    }
    if (fm) fence = fence === null ? fm[1] : (fm[1] === fence ? null : fence)
  })
  if (runs('stale') && !opt.private && !isDecision && on('doc-age')) docAge(file, text)
}

findings.sort((a, b) => a.file.localeCompare(b.file) || a.line - b.line || a.col - b.col)
let current = null
for (const f of findings) {
  if (f.file !== current) { console.log(`\n${f.file}`); current = f.file }
  console.log(`  ${`${f.line}:${f.col}`.padEnd(8)} ${f.level.padEnd(8)} ${f.rule.padEnd(15)} ${f.message}`)
}
const n = l => findings.filter(f => f.level === l).length
console.log(`\n${mdFiles.length} files: ${n('error')} errors, ${n('warning')} warnings, ${n('note')} notes`)
process.exit(n('error') ? 1 : 0)
