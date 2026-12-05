// End-to-end checks of the admin API against a running dev server: site
// creation, campaigns, content copy-on-edit, roles, invitations and
// cross-site isolation.
// Usage: ADMIN_URL=http://localhost:<port> DATABASE_URL=<admin role URL of its database> node apps/admin/scripts/smoke.ts
import { createHash, randomBytes } from 'node:crypto'
import postgres from 'postgres'

if (!process.env.ADMIN_URL || !process.env.DATABASE_URL) {
  console.error('Set ADMIN_URL (the running admin app) and DATABASE_URL (its database, admin role).')
  process.exit(1)
}
const base = process.env.ADMIN_URL
const sql = postgres(process.env.DATABASE_URL, { onnotice: () => {} })
const run = Date.now().toString(36)
let failures = 0

function check(name: string, ok: boolean, detail?: unknown) {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${name}${ok || detail === undefined ? '' : ` — ${JSON.stringify(detail).slice(0, 300)}`}`)
  if (!ok) failures++
}

async function user(email: string, name: string): Promise<string> {
  await fetch(`${base}/api/auth/register`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ email, password: 'password123', display_name: name }) })
  await sql`update users set verified = true where email = ${email}`
  const res = await fetch(`${base}/api/auth/login`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ email, password: 'password123' }) })
  // The session is a short-lived access token plus a refresh token.
  const cookies = res.headers.getSetCookie().filter(c => /^auth-(token|refresh)=/.test(c)).map(c => c.split(';')[0]!)
  if (!cookies.some(c => c.startsWith('auth-token='))) throw new Error(`login failed for ${email}`)
  return cookies.join('; ')
}

async function api(cookie: string, method: string, path: string, body?: unknown, org?: string) {
  const res = await fetch(`${base}${path}`, {
    method,
    headers: { cookie, 'content-type': 'application/json', ...(org ? { 'x-active-org': org } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body)
  })
  const text = await res.text()
  let json: any = null
  try { json = JSON.parse(text) } catch { json = text }
  return { status: res.status, json }
}

const owner = await user(`owner-${run}@example.com`, 'Owner Smoke')
const other = await user(`other-${run}@example.com`, 'Other Smoke')

const slugA = `smoke-a-${run}`
const slugB = `smoke-b-${run}`
const a = await api(owner, 'POST', '/api/pt/sites', { name: 'Smoke A', slug: slugA, languages: ['en', 'fr'], default_language: 'en', timezone: 'Europe/Paris' })
check('owner creates site A', a.status === 200, a.json)
const appsA = await api(owner, 'GET', `/api/o/${slugA}/_apps`, undefined, slugA)
const appIds = (appsA.json?.apps ?? []).map((x: { id: string }) => x.id)
check('a new site has every site app on', ['site', 'crm', 'inbox', 'marketing'].every(id => appIds.includes(id)), appsA.json)
const b = await api(other, 'POST', '/api/pt/sites', { name: 'Smoke B', slug: slugB, timezone: 'UTC' })
check('other user creates site B', b.status === 200, b.json)
check('reserved slug refused', (await api(owner, 'POST', '/api/pt/sites', { name: 'Api', slug: 'api' })).status === 400)
check('duplicate slug refused', (await api(owner, 'POST', '/api/pt/sites', { name: 'Dup', slug: slugA })).status === 409)

const camp = await api(owner, 'POST', '/api/pt/campaigns', { name: 'Ramadan 2027', template_key: 'ramadan', start_date: '2027-02-08' }, slugA)
check('Ramadan template fills a 30-day end date', camp.json?.campaign?.end_date === '2027-03-09', camp.json)
const overlap = await api(owner, 'POST', '/api/pt/campaigns', { name: 'Overlap', start_date: '2027-02-20', end_date: '2027-03-01' }, slugA)
check('overlapping campaign refused', overlap.status === 400, overlap.json)

check('site B is invisible to the owner of A', (await api(owner, 'GET', '/api/pt/site', undefined, slugB)).status === 404)
check('site B campaigns invisible to A', (await api(owner, 'GET', '/api/pt/campaigns', undefined, slugB)).status === 404)

const libs = await api(owner, 'GET', '/api/pt/libraries?template=ramadan')
const libId = libs.json?.libraries?.[0]?.id
check('catalog lists a library', !!libId, libs.json)
const campaignId = camp.json?.campaign?.id
const added = await api(owner, 'POST', '/api/pt/content/libraries', { campaignId, libraryId: libId }, slugA)
check('library added to campaign', !!added.json?.siteLibraryId, added.json)
const sl = added.json?.siteLibraryId
const before = await api(owner, 'GET', `/api/pt/content?campaign=${campaignId}`, undefined, slugA)
check('library followed before any edit', before.json?.libraries?.[0]?.follows === true, before.json)
const edit = await api(owner, 'PUT', '/api/pt/content/entry', { siteLibraryId: sl, day: 1, lang: 'en', doc: { type: 'doc', content: [{ type: 'paragraph', content: [{ type: 'text', text: 'Edited' }] }] } }, slugA)
check('entry edit saved', edit.status === 200, edit.json)
const after = await api(owner, 'GET', `/api/pt/content?campaign=${campaignId}`, undefined, slugA)
check('first edit freezes a site copy', after.json?.libraries?.[0]?.follows === false && after.json?.libraries?.[0]?.frozenVersion === 1, after.json)
const fr = await api(owner, 'GET', `/api/pt/content/entry?siteLibrary=${sl}&day=1&lang=fr`, undefined, slugA)
check('other languages marked out of date', fr.json?.stale === true, fr.json)

// Roles: invite the other user to site A as a viewer. They have an account,
// and still join only by accepting.
const inv = await api(owner, 'POST', `/api/o/${slugA}/invite`, { email: `other-${run}@example.com`, roles: ['pt-viewer'] }, slugA)
check('inviting an existing account leaves an invitation pending', inv.status === 200 && inv.json?.status === 'pending' && !inv.json?.user, inv.json)
check('the invited account is not on the team yet', (await api(other, 'GET', '/api/pt/stats', undefined, slugA)).status !== 200)
const otherInvite = (await api(other, 'GET', '/api/pt/sites')).json?.invites?.find((i: { sites: { slug: string }[] }) => i.sites.some(x => x.slug === slugA))
check('viewer added to site A on accepting', (await api(other, 'POST', `/api/pt/invites/${otherInvite?.id}/accept`)).status === 200, otherInvite)
check('viewer can read stats', (await api(other, 'GET', '/api/pt/stats', undefined, slugA)).status === 200)
check('viewer cannot read an intercessor', (await api(other, 'GET', '/api/pt/contacts/00000000-0000-4000-8000-000000000000/subscription', undefined, slugA)).status === 403)
check('viewer cannot edit the site', (await api(other, 'PATCH', '/api/pt/site', { name: 'Hacked' }, slugA)).status === 403)
const promote = await api(owner, 'PATCH', `/api/o/${slugA}/members/${(await sql`select id from users where email = ${`other-${run}@example.com`}`)[0]!.id}/roles`, { roles: ['pt-translator'] }, slugA)
check('owner changes viewer to translator', promote.status === 200, promote.json)
check('translator cannot edit the default language', (await api(other, 'PUT', '/api/pt/content/entry', { siteLibraryId: sl, day: 2, lang: 'en', doc: { type: 'doc', content: [] } }, slugA)).status === 403)
check('translator can edit French', (await api(other, 'PUT', '/api/pt/content/entry', { siteLibraryId: sl, day: 2, lang: 'fr', doc: { type: 'doc', content: [{ type: 'paragraph', content: [{ type: 'text', text: 'Bonjour' }] }] } }, slugA)).status === 200)
const thirdEmail = `third-${run}@example.com`
const pending = await api(owner, 'POST', `/api/o/${slugA}/invite`, { email: thirdEmail, display_name: 'Third Smoke', roles: ['pt-viewer'] }, slugA)
check('inviting a new address leaves an invitation pending', pending.status === 200 && pending.json?.status === 'pending', pending.json)
const third = await user(thirdEmail, 'Third Smoke')
const mine = await api(third, 'GET', '/api/pt/sites')
const invite = mine.json?.invites?.find((i: { sites: { slug: string }[] }) => i.sites.some(x => x.slug === slugA))
check('Your sites lists the pending invitation', !!invite && !mine.json.sites.some((x: { slug: string }) => x.slug === slugA), mine.json)
check('another user cannot accept it', (await api(other, 'POST', `/api/pt/invites/${invite?.id}/accept`)).status === 404)
const accepted = await api(third, 'POST', `/api/pt/invites/${invite?.id}/accept`)
check('accepting the invitation joins the site', accepted.status === 200 && accepted.json?.slug === slugA, accepted.json)
const fourthEmail = `fourth-${run}@example.com`
await api(owner, 'POST', `/api/o/${slugA}/invite`, { email: fourthEmail, display_name: 'Fourth Smoke', roles: ['pt-viewer'] }, slugA)
const fourth = await user(fourthEmail, 'Fourth Smoke')
const toDecline = (await api(fourth, 'GET', '/api/pt/sites')).json?.invites?.[0]
check('another user cannot decline it', (await api(third, 'POST', `/api/pt/invites/${toDecline?.id}/decline`)).status === 404)
check('declining removes the invitation', (await api(fourth, 'POST', `/api/pt/invites/${toDecline?.id}/decline`)).status === 200
  && !(await api(fourth, 'GET', '/api/pt/sites')).json?.invites?.length
  && (await sql`select 1 from invites where id = ${toDecline?.id}`).length === 0)
check('the new member can read site A stats', (await api(third, 'GET', '/api/pt/stats', undefined, slugA)).status === 200)
check('the personal library opens for every user', (await api(third, 'GET', '/api/pt/assets')).status === 200 && (await api(third, 'GET', '/api/marketing/templates')).status === 200)

// Hand-off from My prayer: a code opens the admin app for an account, never for an operator.
async function handoff(userId: string) {
  const code = randomBytes(24).toString('base64url')
  await sql`insert into pt_auth_code (user_id, purpose, code_hash, host, expires_at) values (${userId}, 'handoff', ${createHash('sha256').update(code).digest('hex')}, ${new URL(base).host}, now() + interval '2 minutes')`
  const res = await fetch(`${base}/api/pt/handoff?code=${code}&to=/orgs`, { redirect: 'manual' })
  return { location: res.headers.get('location'), signedIn: res.headers.getSetCookie().some(c => /auth-token=/.test(c)) }
}
const thirdId = (await sql`select id from users where email = ${thirdEmail}`)[0]!.id
const handed = await handoff(thirdId)
check('a hand-off code signs the account in', handed.location === '/orgs' && handed.signedIn, handed)
await sql`update users set is_admin = true where id = ${thirdId}`
const refused = await handoff(thirdId)
check('a hand-off code never signs an operator in', refused.location === '/login' && !refused.signedIn, refused)
await sql`update users set is_admin = false where id = ${thirdId}`

const ownerId = (await sql`select id from users where email = ${`owner-${run}@example.com`}`)[0]!.id
check('last owner cannot leave', (await api(owner, 'DELETE', `/api/o/${slugA}/members/${ownerId}`, undefined, slugA)).status === 409)

const field = await api(owner, 'POST', '/api/pt/signup-fields', { kind: 'text', label: { source: 'en', values: { en: 'Your church' } } }, slugA)
check('signup question created with CRM field', field.status === 200 && (await sql`select 1 from records_fields where field_key = 'pt_your_church' and org_id = ${a.json.id}`).length === 1, field.json)

const exported = await fetch(`${base}/api/pt/export.csv`, { headers: { cookie: owner, 'x-active-org': slugA } })
check('export CSV downloads and is logged', exported.ok && (await sql`select 1 from pt_export_log where org_id = ${a.json.id}`).length === 1)

// What a site may call itself: no reserved or platform names, and no address
// another site already has or sends its email from.
check('the platform\'s name is refused for a new site', (await api(owner, 'POST', '/api/pt/sites', { name: 'Prayer Tools', slug: `smoke-n-${run}` })).status === 400)
check('an administrative slug is reserved', (await api(owner, 'POST', '/api/pt/sites', { name: 'Billing', slug: 'billing' })).status === 400)
check('the platform\'s name is refused as a site name', (await api(owner, 'PATCH', '/api/pt/site', { name: 'prayer.tools' }, slugA)).status === 400)
check('a reserved sending address is refused', (await api(owner, 'PATCH', '/api/pt/site', { email_identity: { from_local: 'noreply' } }, slugA)).status === 400)
check('another site\'s address is refused as the sending address', (await api(owner, 'PATCH', '/api/pt/site', { email_identity: { from_local: slugB } }, slugA)).status === 400)
check('the platform\'s name is refused as the sender name', (await api(owner, 'PATCH', '/api/pt/site', { email_identity: { from_name: 'PrayerTools' } }, slugA)).status === 400)
const sender = `smoke-s-${run}`
const identity = await api(owner, 'PATCH', '/api/pt/site', { email_identity: { from_local: sender, from_name: 'Smoke "A"\r\n<x>' } }, slugA)
const stored = (await sql`select email_identity from pt_site where org_id = ${a.json.id}`)[0]?.email_identity
check('the sender name is stored without quotes, line breaks and angle brackets', identity.status === 200 && stored?.from_local === sender && stored?.from_name === 'Smoke Ax', stored)
check('a site\'s sending address is refused as another site\'s slug', (await api(other, 'PUT', '/api/pt/site/slug', { slug: sender }, slugB)).status === 409)
check('a site\'s sending address is refused as a new site\'s slug', (await api(other, 'POST', '/api/pt/sites', { name: 'Taken', slug: sender })).status === 409)

// A slug the tenancy route must refuse; an accepted one is put back so the later checks still find the site.
async function slugRefused(cookie: string, current: string, slug: string): Promise<boolean> {
  const res = await api(cookie, 'PATCH', `/api/o/${current}`, { slug }, current)
  if (res.status === 200) await api(cookie, 'PATCH', `/api/o/${slug}`, { slug: current }, slug)
  return res.status === 400
}
// The tenancy routes apply the same rules, and the directory follows a rename made there.
check('the tenancy route refuses a reserved slug', await slugRefused(owner, slugA, 'billing'))
check('the tenancy route refuses a slug another site sends from', await slugRefused(other, slugB, sender))
check('the tenancy route refuses the platform\'s name', (await api(owner, 'PATCH', `/api/o/${slugA}`, { name: 'Prayer Tools' }, slugA)).status === 400)
await sql`insert into pt_directory_entry (org_id, slug, name, status) values (${a.json.id}, ${slugA}, 'Smoke A', 'requested')`
const slugA2 = `smoke-a2-${run}`
const moved = await api(owner, 'PATCH', `/api/o/${slugA}`, { name: 'Smoke A renamed', slug: slugA2 }, slugA)
const entry = (await sql`select slug, name from pt_directory_entry where org_id = ${a.json.id}`)[0]
check('the directory follows a rename through the tenancy route', moved.status === 200 && entry?.slug === slugA2 && entry?.name === 'Smoke A renamed', { moved: moved.json, entry })
await api(owner, 'PATCH', `/api/o/${slugA2}`, { slug: slugA }, slugA2)

// Mailbox providers post one-click unsubscribes from their own origin.
const oneClick = await fetch(`${base}/api/marketing/unsubscribe?token=invalid`, { method: 'POST', headers: { 'origin': 'https://mail.example', 'sec-fetch-site': 'cross-site', 'content-type': 'application/x-www-form-urlencoded' }, body: 'List-Unsubscribe=One-Click' })
check('a one-click unsubscribe from another origin is accepted', oneClick.status === 200, oneClick.status)
const crossOrigin = await fetch(`${base}/api/pt/site`, { method: 'PATCH', headers: { 'cookie': owner, 'x-active-org': slugA, 'origin': 'https://evil.example', 'sec-fetch-site': 'cross-site', 'content-type': 'application/json' }, body: JSON.stringify({ name: 'Renamed from elsewhere' }) })
check('a site edit from another origin is refused', crossOrigin.status === 403, crossOrigin.status)

const del = await api(owner, 'DELETE', '/api/pt/site', { confirm: slugA }, slugA)
check('owner deletes site A', del.status === 200, del.json)
await api(other, 'DELETE', '/api/pt/site', { confirm: slugB }, slugB)
await sql`delete from users where email in (${`owner-${run}@example.com`}, ${`other-${run}@example.com`}, ${thirdEmail}, ${fourthEmail})`
await sql.end()
console.log(failures ? `${failures} failure(s)` : 'all passed')
process.exit(failures ? 1 : 0)
