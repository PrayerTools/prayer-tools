// Records real responses from a running public server as the mobile app's
// bundled sample data, so the app is built against the API's actual shapes.
//
// For every site in the directory it saves, unchanged:
//   GET /v1/directory                          (all pages, merged)
//   GET /v1/sites/<slug>
//   GET /v1/sites/<slug>/content/<day>?campaign=<campaign>   (day 1 on, until a 404:
//       the server shows no day past today's)
//   GET /api/view?path=/<campaign> and /<campaign>/about     (on the site's host)
// The landing and about pages come from the website's own view endpoint,
// which /v1 doesn't cover yet. Only each site's default language is recorded.
//
// Writes apps/mobile/assets/sample/api/directory.json and one file per site,
// apps/mobile/assets/sample/api/sites/<slug>.json, holding each response under
// its request path. Re-run after reseeding or after an API change.
//
// Usage: bun run scripts/record-mobile-sample.ts [site base host, default localhost:3380]
// Sites must be listed in the directory (site Settings, then Operator → Directory).
import { mkdir, rm, writeFile } from 'node:fs/promises'
import { join } from 'node:path'

const baseHost = process.argv[2] ?? process.env.PT_SITE_BASE_HOST ?? 'localhost:3380'
const api = `http://api.${baseHost}`
const outDir = join(import.meta.dir, '../apps/mobile/assets/sample/api')
// A guard against a server that never says 404; no campaign has run this long.
const MAX_DAYS = 2000

async function get(url: string): Promise<unknown | null> {
  const res = await fetch(url, { headers: { accept: 'application/json' } })
  if (res.status === 404) return null
  if (!res.ok) throw new Error(`${res.status} from ${url}`)
  return await res.json()
}

interface DirectoryPage { page: number, per_page: number, total: number, sites: { slug: string }[] }
interface SiteBody { slug: string, campaigns: { slug: string }[] }

const sites: DirectoryPage['sites'] = []
let first: DirectoryPage | null = null
for (let page = 1; ; page++) {
  const body = await get(`${api}/v1/directory?per_page=50&page=${page}`) as DirectoryPage
  first ??= body
  sites.push(...body.sites)
  if (sites.length >= body.total || body.sites.length === 0) break
}
if (!sites.length) throw new Error(`No sites listed in ${api}/v1/directory`)

await rm(outDir, { recursive: true, force: true })
await mkdir(join(outDir, 'sites'), { recursive: true })
const recordedAt = new Date().toISOString()
await writeFile(join(outDir, 'directory.json'), JSON.stringify({ ...first, page: 1, per_page: sites.length, sites }, null, 2) + '\n')

for (const { slug } of sites) {
  const responses: Record<string, unknown> = {}
  const sitePath = `/v1/sites/${slug}`
  const site = await get(`${api}${sitePath}`) as SiteBody
  responses[sitePath] = site
  const siteOrigin = `http://${slug}.${baseHost}`
  const counts: string[] = []
  for (const campaign of site.campaigns) {
    let days = 0
    for (let day = 1; day <= MAX_DAYS; day++) {
      const path = `${sitePath}/content/${day}?campaign=${campaign.slug}`
      const body = await get(`${api}${path}`)
      if (!body) break
      responses[path] = body
      days++
    }
    for (const page of [`/${campaign.slug}`, `/${campaign.slug}/about`]) {
      const path = `/api/view?path=${page}`
      responses[path] = await get(`${siteOrigin}${path}`)
    }
    counts.push(`${campaign.slug}: ${days} days`)
  }
  await writeFile(join(outDir, 'sites', `${slug}.json`), JSON.stringify({ recorded_at: recordedAt, base_host: baseHost, responses }, null, 2) + '\n')
  console.log(`${slug} (${counts.join(', ')})`)
}
console.log(`Recorded ${sites.length} sites into ${outDir}`)
