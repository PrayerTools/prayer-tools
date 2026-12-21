// End-to-end smoke test against the running public dev server, Mailpit (UI on
// PT_MAILPIT_UI_PORT from the repo-root .env, default 8025)
// and the seeded dev database. The public server only queues mail, so the
// worker (or the admin app) must be running to send it. Creates its own test people
// (smoke+<run>@example.com) and removes them at the end.
// Usage (from apps/public): bun run scripts/smoke.ts
// Env: PT_SECRET and APP_DATABASE_URL (read from .env), ADMIN_DATABASE_URL (the
//      same database on the admin role), PUBLIC_URL (the running public server;
//      its host is the site base host, e.g. localhost or lvh.me).
import { sql } from 'kysely'
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { hashToken, randomToken } from '@prayertools/shared/tokens'
import { accountById, issueIdentityLink } from '@prayertools/shared/accounts'
import { leaveToken, manageToken, previewKey, unsubscribeToken } from '@prayertools/shared/links'
import { rootEnv } from '../../../scripts/root-env'

if (!process.env.PUBLIC_URL || !process.env.ADMIN_DATABASE_URL) {
  console.error('Set PUBLIC_URL (the running public server) and ADMIN_DATABASE_URL (its database, admin role).')
  process.exit(1)
}
const BASE = process.env.PUBLIC_URL
const PORT = new URL(BASE).port || '80'
const MAILPIT = `http://localhost:${rootEnv('PT_MAILPIT_UI_PORT') || '8025'}`
// The site base host: `localhost`, or a real domain (e.g. `lvh.me`) where My
// prayer and the subdomain sites share one sign-in cookie.
const ROOT = new URL(BASE).hostname
const SHARED = ROOT !== 'localhost' && ROOT.includes('.')
const admin = createDb(process.env.ADMIN_DATABASE_URL)
const app = createDb(process.env.APP_DATABASE_URL!)
const run = Date.now().toString(36)
const emails: string[] = []
const accounts: string[] = []
let failures = 0

function email(tag: string): string {
  const e = `smoke+${run}-${tag}@example.com`
  emails.push(e)
  return e
}

function check(name: string, ok: unknown, detail?: unknown): void {
  if (ok) console.log(`  ✓ ${name}`)
  else {
    failures++
    console.log(`  ✗ ${name}`, detail ?? '')
  }
}

interface Res { status: number, headers: Headers, text: string, json: () => any, cookies: string[] }

async function req(host: string, path: string, init: { method?: string, body?: unknown, raw?: string, headers?: Record<string, string>, cookie?: string } = {}): Promise<Res> {
  const headers: Record<string, string> = { host: `${host}:${PORT}`, ...(init.headers ?? {}) }
  if (init.cookie) headers.cookie = init.cookie
  let body: string | undefined
  if (init.body !== undefined) {
    headers['content-type'] = 'application/json'
    body = JSON.stringify(init.body)
  } else if (init.raw !== undefined) {
    headers['content-type'] = 'application/x-www-form-urlencoded'
    body = init.raw
  }
  const r = await fetch(`${BASE}${path}`, { method: init.method ?? (body ? 'POST' : 'GET'), headers, body, redirect: 'manual' })
  const text = await r.text()
  return { status: r.status, headers: r.headers, text, json: () => JSON.parse(text), cookies: r.headers.getSetCookie() }
}

function cookieOf(res: Res, name: string): string {
  const c = res.cookies.find(c => c.startsWith(`${name}=`))
  return c ? c.split(';')[0]! : ''
}

async function mailTo(address: string, pattern: RegExp, tries = 80): Promise<{ subject: string, match: string } | null> {
  for (let i = 0; i < tries; i++) {
    const list = await (await fetch(`${MAILPIT}/api/v1/search?query=${encodeURIComponent(`to:${address}`)}`)).json() as { messages: { ID: string, Subject: string }[] }
    for (const m of list.messages ?? []) {
      const msg = await (await fetch(`${MAILPIT}/api/v1/message/${m.ID}`)).json() as { Text: string }
      const found = msg.Text.match(pattern)
      if (found) return { subject: m.Subject, match: found[0] }
    }
    await Bun.sleep(250)
  }
  return null
}

async function orgId(slug: string): Promise<string> {
  return (await admin.selectFrom('orgs').select('id').where('slug', '=', slug).executeTakeFirstOrThrow()).id
}

const SITE = `ramadan-demo.${ROOT}`
const COVERAGE = `demo-247.${ROOT}`

console.log('Hosts')
check('unknown host → 404', (await req(`nope-nope.${ROOT}`, '/')).status === 404)
check('custom domain not in pt_site_domain → 404', (await req('example.org', '/')).status === 404)
check('draft site without preview → 404', (await req(`draft-site.${ROOT}`, '/')).status === 404)
const plat = await req(ROOT, '/')
check('platform / → landing page or marketing redirect', plat.status === 200 || (plat.status === 302 && /prayer\.tools/.test(plat.headers.get('location') ?? '')))
check('api host root → 404', (await req(`api.${ROOT}`, '/')).status === 404)
check('api host serves no site pages', (await req(`api.${ROOT}`, '/pray')).status === 404)
const go = await req(`go.${ROOT}`, '/ramadan-demo?utm_source=qr')
check('go host → site redirect keeps query', go.status === 302 && go.headers.get('location') === `http://ramadan-demo.${ROOT}:${PORT}?utm_source=qr`, go.headers.get('location'))
check('go host draft → 404', (await req(`go.${ROOT}`, '/draft-site')).status === 404)
check('site host has no /my', (await req(SITE, '/my')).status === 404)
check('site host has no /v1', (await req(SITE, '/v1/directory')).status === 404)

console.log('Landing, languages, caching')
for (const [path, lang, dir] of [['/', 'en', 'ltr'], ['/fr', 'fr', 'ltr'], ['/ar', 'ar', 'rtl']] as const) {
  const r = await req(SITE, path)
  check(`${path} renders lang=${lang} dir=${dir}`, r.status === 200 && r.text.includes(`lang="${lang}"`) && r.text.includes(`dir="${dir}"`))
  check(`${path} shared cache`, r.headers.get('cache-control') === 'public, max-age=0, s-maxage=600, stale-while-revalidate=86400', r.headers.get('cache-control'))
  check(`${path} not framable`, r.headers.get('x-frame-options') === 'SAMEORIGIN')
}
check('Arabic UI strings', (await req(SITE, '/ar')).text.includes('صلاتي'))
const pray6 = await req(SITE, '/pray/6')
check('/pray/6 content with placeholders filled', pray6.status === 200 && pray6.text.includes('Day 6: pray for Damascus') && !pray6.text.includes('{place}'))
check('/fr/pray/6 French content', (await req(SITE, '/fr/pray/6')).text.includes('Jour 6'))
check('/2026/pray/6 (campaign segment) works', (await req(SITE, '/2026/pray/6')).status === 200)
const p404 = await req(SITE, '/pray/999')
check('/pray/999 → 404 with short cache', p404.status === 404 && p404.headers.get('cache-control') === 'public, max-age=0, s-maxage=60')
check('/stats renders', (await req(SITE, '/stats')).text.includes('Prayer so far'))
check('/manage is private', (await req(SITE, '/manage')).headers.get('cache-control') === 'private, no-store')
const embed = await req(SITE, '/embed')
check('/embed is framable by any site', embed.status === 200 && !embed.headers.get('x-frame-options') && embed.headers.get('content-security-policy') === 'frame-ancestors *', embed.headers.get('content-security-policy'))
check('/embed holds the signup form', embed.text.includes('inputmode="email"'))
check('/fr/embed in French', (await req(SITE, '/fr/embed')).text.includes('lang="fr"'))
for (const path of ['/stats/embed', '/signup/embed', '/embed/x']) {
  const r = await req(SITE, path)
  check(`${path} not framable`, r.headers.get('x-frame-options') === 'SAMEORIGIN' && r.headers.get('content-security-policy') === "frame-ancestors 'self'")
}
const coverageEmbed = await req(COVERAGE, '/embed')
check('24/7 embed links to the site\'s signup page', coverageEmbed.status === 200 && coverageEmbed.text.includes('/signup"') && !coverageEmbed.text.includes('inputmode="email"'))
check('/embed.js served', (await req(SITE, '/embed.js')).text.includes('pt-embed-height'))
check('coverage page on 24/7 site', (await req(COVERAGE, '/coverage')).status === 200)
const cov = await req(COVERAGE, '/api/coverage.json')
check('coverage.json has 7 days and brief cache', cov.status === 200 && cov.json().days.length === 7 && /s-maxage=60/.test(cov.headers.get('cache-control') ?? ''))
check('legacy fuel URL → prayer content', (await req(SITE, '/prayer/fuel/6')).headers.get('location') === '/pray/6')

console.log('Web signup → verify → manage')
const e1 = email('web')
const signup = await req(SITE, '/api/signup', { body: {
  email: e1, name: 'Smoke', language: 'fr', timezone: 'Europe/Paris',
  commitments: [{ kind: 'recurring', frequency: 'weekly', days_of_week: [1, 3], time: '21:00' }],
  consents: { site_updates: true, platform_news: true, custom: [] }, answers: {}
} })
if (signup.status === 429) {
  console.log('  Rate limited (signups are limited per IP per minute): wait a minute and run again.')
  process.exit(2)
}
check('signup accepted, needs verification', signup.status === 200 && signup.json().verify === true, signup.text)
const ramadan = await orgId('ramadan-demo')
const sub1 = await withOrg(admin, ramadan, tx => tx.selectFrom('pt_subscription as s')
  .innerJoin('crm_contact_channels as cc', 'cc.record_id', 's.contact_id')
  .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
  .select(['s.id', 's.verified_at', 's.language', 's.timezone'])
  .where('ch.normalized_value', '=', e1).executeTakeFirst())
check('subscription row created (fr, Europe/Paris, unverified)', sub1 && !sub1.verified_at && sub1.language === 'fr' && sub1.timezone === 'Europe/Paris', sub1)
const cm1 = await admin.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', sub1!.id).execute()
check('commitment stored without reminder until verified', cm1.length === 1 && cm1[0]!.next_reminder_utc === null)
const verifyMail = await mailTo(e1, /\/verify\/[A-Za-z0-9_-]+/)
check('verification email arrives in French', !!verifyMail && /Confirmez/.test(verifyMail.subject), verifyMail)
const verify = await req(SITE, verifyMail!.match)
const manageCookie = cookieOf(verify, 'pt_m')
check('verify → manage page with confirmed note + manage cookie + account session', verify.status === 302 && verify.headers.get('location') === '/fr/manage?confirmed=1' && !!manageCookie && !!cookieOf(verify, 'pt_session'), verify.headers.get('location'))
const cm1b = await admin.selectFrom('pt_commitment').select('next_reminder_utc').where('subscription_id', '=', sub1!.id).executeTakeFirstOrThrow()
check('reminder scheduled after verification', cm1b.next_reminder_utc !== null)
let staffNews = 0
for (let i = 0; i < 20 && !staffNews; i++) {
  staffNews = (await sql<{ n: number }>`select count(*)::int n from crm_channel_consents c join orgs o on o.id = c.org_id join crm_channels ch on ch.id = c.channel_id where o.slug = 'staff' and c.purpose = 'platform_news' and ch.normalized_value = ${e1}`.execute(admin)).rows[0]!.n
  if (!staffNews) await Bun.sleep(250)
}
check('platform news consent in staff org once verified', staffNews === 1)
check('verify link is single-use', (await req(SITE, verifyMail!.match)).status === 200)
const again = await req(SITE, '/api/signup', { body: { email: e1, language: 'en', timezone: 'UTC', commitments: [{ frequency: 'daily', time: '05:00' }], consents: {} } })
check('re-signup of a verified address adds nothing (manage link sent instead)', again.json().verify === true && (await admin.selectFrom('pt_commitment').select('id').where('subscription_id', '=', sub1!.id).execute()).length === 1)

const manage = (await req(SITE, '/api/view?path=/manage', { cookie: manageCookie })).json()
check('manage view shows the subscription', manage.page.manage?.email === e1)
check('add prayer time', (await req(SITE, '/api/manage/commitments', { cookie: manageCookie, body: { frequency: 'daily', time: '06:15' } })).status === 200)
check('change profile + timezone', (await req(SITE, '/api/manage/profile', { cookie: manageCookie, body: { name: 'Marie', timezone: 'America/Chicago' } })).status === 200)
const cms = await admin.selectFrom('pt_commitment').selectAll().where('subscription_id', '=', sub1!.id).execute()
check('timezone change moves commitments', cms.length === 2 && cms.every(c => c.timezone === 'America/Chicago'))
check('pause a prayer time', (await req(SITE, `/api/manage/commitments/${cms[0]!.id}`, { method: 'PATCH', cookie: manageCookie, body: { paused: true } })).status === 200)
check('consent toggle', (await req(SITE, '/api/manage/consent', { cookie: manageCookie, body: { purpose: 'site_updates', grant: false } })).status === 200)
const exp = await req(SITE, '/api/manage/export', { cookie: manageCookie })
check('download my data', exp.status === 200 && JSON.parse(exp.text).profile.email === e1)
const oneIcs = await req(SITE, `/api/manage/commitments/${cms[1]!.id}.ics`, { cookie: manageCookie })
check('one-off .ics', oneIcs.status === 200 && oneIcs.text.includes('BEGIN:VEVENT'))
const icsUrl = new URL(manage.page.manage.icsUrl)
const feed = await req(SITE, icsUrl.pathname)
check('calendar file lists occurrences in UTC', feed.status === 200 && /DTSTART:\d{8}T\d{6}Z/.test(feed.text))
check('manage without cookie is refused', (await req(SITE, '/api/manage/profile', { body: { name: 'x' } })).status === 401)
const me = (await req(SITE, '/api/me', { cookie: manageCookie })).json()
check('/api/me gives referral code for sharing', typeof me.referral_code === 'string')

const stale = manageToken(ramadan, sub1!.id, 999)
const stalePage = await req(SITE, `/m/${stale}`)
check('outdated manage link shows the fresh-link page', stalePage.status === 200 && stalePage.text.includes('This link has expired'))
check('fresh link request answers the same way', (await req(SITE, '/api/manage/fresh-link', { body: { token: stale } })).json().ok === true)
const fresh = await mailTo(e1, /\/m\/[A-Za-z0-9_.-]+/)
const freshRes = fresh ? await req(SITE, new URL(fresh.match, 'http://x').pathname.replace(/^.*\/m\//, '/m/')) : null
check('fresh manage link → cookie + clean /manage', freshRes?.status === 302 && freshRes.headers.get('location') === '/manage' && !!cookieOf(freshRes, 'pt_m'))

console.log('Referral signup + isolation')
const e2 = email('ref')
await req(SITE, '/api/signup', { body: { email: e2, language: 'en', timezone: 'UTC', referral: me.referral_code, commitments: [{ frequency: 'daily', time: '08:00' }], consents: {} } })
const refSub = await withOrg(admin, ramadan, tx => tx.selectFrom('pt_subscription').select('referred_by').where('referred_by', '=', me.referral_code).executeTakeFirst())
check('signup through ?r= recorded as share signup', !!refSub)
const beirut = await orgId('demo-247')
const seenFromB = await withOrg(app, beirut, tx => tx.selectFrom('pt_subscription').select('id').where('id', '=', sub1!.id).executeTakeFirst())
const seenFromA = await withOrg(app, ramadan, tx => tx.selectFrom('pt_subscription').select('id').where('id', '=', sub1!.id).executeTakeFirst())
const noScope = await app.selectFrom('pt_subscription').select('id').execute()
check('app role: site A signup visible in A, invisible from site B scope and without scope', !!seenFromA && !seenFromB && noScope.length === 0)

console.log('Prayer sessions')
const view = (await req(SITE, '/api/view?path=/pray')).json()
const campaignId = view.site.campaign.id
const pTok = manage.page.manage.prayUrl.split('#p=')[1]
const sid = crypto.randomUUID()
const ping1 = await req(SITE, '/api/pray/ping', { body: { id: sid, campaign: campaignId, day: 6, language: 'fr', source: 'manage', p: pTok } })
check('first ping', ping1.status === 200 && ping1.json().praying_now >= 1)
await Bun.sleep(1100)
await req(SITE, '/api/pray/ping', { body: { id: sid, campaign: campaignId, day: 6, language: 'fr', source: 'manage', p: pTok } })
await req(SITE, '/api/pray/amen', { body: { id: sid } })
await req(SITE, '/api/pray/amen', { body: { id: sid } })
const session = await sql<{ seconds: number, completed: boolean, subscription_id: string }>`select seconds, completed, subscription_id from pt_prayer_session where id = ${sid}`.execute(admin)
check('session upserted, identified by the personal token, amen completes it', session.rows.length === 1 && session.rows[0]!.completed && session.rows[0]!.subscription_id === sub1!.id && session.rows[0]!.seconds >= 1)
const total = await admin.selectFrom('pt_person_total').selectAll().where('subscription_id', '=', sub1!.id).executeTakeFirst()
check('person totals updated', total?.prayers === 1 && Number(total.seconds) >= 1)
check('group prayer count', (await req(SITE, '/api/pray/group', { body: { id: sid, campaign: campaignId, day: 6, count: 4 } })).status === 200)
const vid = `smoke-${run}`
const day1 = await req(SITE, '/api/pray/ping', { body: { id: crypto.randomUUID(), visitor: vid, campaign: campaignId, day: 1 } })
const day2 = await req(SITE, '/api/pray/ping', { body: { id: crypto.randomUUID(), visitor: vid, campaign: campaignId, day: 2 } })
check('one visitor on two day pages counts as one person praying', day2.json().praying_now === day1.json().praying_now)

console.log('Analytics relay')
const origin = `http://${SITE}:${PORT}`
check('collect rejects cross-origin', (await req(SITE, '/api/collect', { body: { event_type: 'pageview' }, headers: { origin: 'https://evil.test' } })).status === 403)
check('collect rejects unknown event types', (await req(SITE, '/api/collect', { body: { event_type: 'purchase' }, headers: { origin } })).status === 400)
const pv = await req(SITE, '/api/collect', { body: { event_type: 'pageview', url: `${origin}/pray/6`, anonymous_hash: `v-${run}`, metadata: { utm_source: 'smoke' } }, headers: { origin, 'cf-ipcountry': 'FR' } })
check('pageview returns an id field', pv.status === 200 && 'id' in pv.json())
check('shares are relayed with 202', (await req(SITE, '/api/collect', { body: { event_type: 'campaign_shared', metadata: { channel: 'copy' } }, headers: { origin } })).status === 202)
check('heartbeat 202', (await req(SITE, '/api/collect/heartbeat', { body: { event_id: 'x', value: 30 }, headers: { origin } })).status === 202)

console.log('Contact and stories')
check('contact form', (await req(SITE, '/api/contact', { body: { email: email('contact'), name: 'Ann', message: 'Hello team\nTypo on day 3' } })).status === 200)
const storyEmail = email('story')
check('story form', (await req(SITE, '/api/story', { body: { email: storyEmail, name: 'Ann', story: 'God answered.', may_publish: true, use_name: true } })).status === 200)
const threads = await withOrg(admin, ramadan, tx => tx.selectFrom('inbox_conversations').select('source').where('counterparty_name', '=', 'Ann').execute())
check('inbox threads opened (contact_form + story)', threads.some(t => t.source === 'contact_form') && threads.some(t => t.source === 'story'))
check('story acknowledgement email', !!(await mailTo(storyEmail, /story|God/i)))

console.log('Unsubscribe and check-ins')
const uTok = unsubscribeToken(ramadan, sub1!.id)
const lTok = leaveToken(ramadan, sub1!.id, campaignId)
const lPage = await req(SITE, `/l/${lTok}`)
check('/l opens the stop page', lPage.status === 302 && lPage.headers.get('location') === `/u/${uTok}`, lPage.headers.get('location'))
check('/u page asks for confirmation', (await req(SITE, `/u/${uTok}`)).text.includes('Stop prayer reminders'))
const onTime = (scope: string, time: string) => req(SITE, `/u/${uTok}`, { method: 'POST', raw: new URLSearchParams({ scope, time }).toString() })
const timeRow = (id: string) => admin.selectFrom('pt_commitment').select(['paused', 'left_at', 'next_reminder_utc']).where('id', '=', id).executeTakeFirstOrThrow()
const [timeA, timeB] = [cms[0]!.id, cms[1]!.id]
const resumed = await onTime('resume', timeA)
const afterResume = await timeRow(timeA)
check('stop page resumes a prayer time', resumed.status === 303 && resumed.headers.get('location') === `/u/${uTok}?done=resume` && !afterResume.paused && !!afterResume.next_reminder_utc, afterResume)
const paused = await onTime('pause', timeA)
const afterPause = await timeRow(timeA)
check('stop page pauses a prayer time', paused.status === 303 && paused.headers.get('location') === `/u/${uTok}?done=pause` && afterPause.paused && !afterPause.next_reminder_utc, afterPause)
const meHere = (await req(SITE, '/api/me', { cookie: manageCookie })).json()
check('/api/me lists the campaigns with prayer times', Array.isArray(meHere.campaigns) && meHere.campaigns.includes(campaignId), meHere)
const statsTimes = async () => (await req(SITE, '/api/view?path=/stats')).json().page.stats.commitments as number
const timesBefore = await statsTimes()
const stopped = await onTime('stop', timeB)
const afterStop = await timeRow(timeB)
check('stop page stops only the chosen prayer time', stopped.status === 303 && stopped.headers.get('location') === `/u/${uTok}?done=stop` && !!afterStop.left_at && !afterStop.next_reminder_utc && !(await timeRow(timeA)).left_at, afterStop)
check('stop page says it is stopped', (await req(SITE, `/u/${uTok}?done=stop`)).text.includes('Prayer time stopped'))
check('a stopped prayer time leaves the stats count', await statsTimes() === timesBefore - 1)
check('a stopped prayer time can\'t be resumed', (await onTime('resume', timeB)).headers.get('location') === '/notice/link_invalid')
const theirs = await admin.selectFrom('pt_commitment').select('id').where('org_id', '=', ramadan).where('subscription_id', '<>', sub1!.id).where('left_at', 'is', null).executeTakeFirstOrThrow()
check('stop page refuses another person\'s prayer time', (await onTime('stop', theirs.id)).headers.get('location') === '/notice/link_invalid' && !(await timeRow(theirs.id)).left_at)
check('stop page refuses a bad link', (await req(SITE, `/u/${uTok}x`, { method: 'POST', raw: `scope=stop&time=${timeA}` })).headers.get('location') === '/notice/link_invalid' && !(await timeRow(timeA)).left_at)
const leaveClick = await req(SITE, `/l/${lTok}`, { method: 'POST', raw: 'List-Unsubscribe=One-Click' })
const leftRows = await admin.selectFrom('pt_commitment').select(['left_at', 'next_reminder_utc']).where('subscription_id', '=', sub1!.id).where('campaign_id', '=', campaignId).execute()
const statusL = await admin.selectFrom('pt_subscription').select('status').where('id', '=', sub1!.id).executeTakeFirstOrThrow()
check('one-click on a reminder leaves only its campaign', leaveClick.status === 200 && leftRows.length > 0 && leftRows.every(r => r.left_at && !r.next_reminder_utc) && statusL.status !== 'unsubscribed')
check('/api/me lists no campaign once its prayer times are stopped', !(await req(SITE, '/api/me', { cookie: manageCookie })).json().campaigns.includes(campaignId))
const oneClick = await req(SITE, `/u/${uTok}`, { method: 'POST', raw: 'List-Unsubscribe=One-Click' })
const status1 = await admin.selectFrom('pt_subscription').select('status').where('id', '=', sub1!.id).executeTakeFirstOrThrow()
check('one-click unsubscribe', oneClick.status === 200 && status1.status === 'unsubscribed')
const ckToken = randomToken(24)
await withOrg(admin, ramadan, tx => tx.insertInto('pt_checkin').values({ subscription_id: sub1!.id, kind: 'checkin', token_hash: hashToken(ckToken) }).execute())
await admin.updateTable('pt_subscription').set({ status: 'inactive' }).where('id', '=', sub1!.id).execute()
const ck = await req(SITE, `/checkin/${ckToken}/yes`)
const afterCk = await admin.selectFrom('pt_subscription').select(['status', 'checkin_cycle_started_at']).where('id', '=', sub1!.id).executeTakeFirstOrThrow()
check('check-in "yes" reactivates and completes the cycle', ck.headers.get('location') === '/notice/checkin_yes' && afterCk.status === 'active')

console.log('Draft preview and legacy links')
const draft = await orgId('draft-site')
const prev = await withOrg(admin, draft, tx => tx.selectFrom('pt_site').select('preview_token_hash').executeTakeFirstOrThrow())
const nonce = randomToken(24)
await withOrg(admin, draft, tx => tx.updateTable('pt_site').set({ preview_token_hash: nonce }).execute())
try {
  const opened = await req(`draft-site.${ROOT}`, `/?preview=${encodeURIComponent(previewKey(draft, nonce))}`)
  const pc = cookieOf(opened, 'pt_preview')
  const page = await req(`draft-site.${ROOT}`, '/', { cookie: pc })
  check('preview key opens the draft and its cookie keeps it open, never cached', opened.status === 200 && page.status === 200 && page.headers.get('cache-control') === 'private, no-store')
  check('wrong preview key → 404', (await req(`draft-site.${ROOT}`, '/?preview=nope')).status === 404)
} finally {
  await withOrg(admin, draft, tx => tx.updateTable('pt_site').set({ preview_token_hash: prev.preview_token_hash }).execute())
}
const legacyKey = randomToken(12)
await admin.insertInto('pt_legacy_key').values({ org_id: ramadan, kind: 'manage', key_hash: hashToken(legacyKey), subscription_id: sub1!.id }).execute()
const legacy = await req(SITE, `/subscriptions_app/manage/${legacyKey}`)
check('legacy manage link → cookie + /manage', legacy.status === 302 && legacy.headers.get('location') === '/manage' && !!cookieOf(legacy, 'pt_m'))
check('unknown legacy key → polite 404', (await req(SITE, '/subscriptions_app/manage/unknown')).status === 404)
await admin.deleteFrom('pt_legacy_key').where('key_hash', '=', hashToken(legacyKey)).execute()

console.log('My prayer')
check('link request always answers the same', (await req(ROOT, '/api/my/link', { body: { email: 'nobody@example.com' } })).json().ok === true)
await req(ROOT, '/api/my/link', { body: { email: e1.toUpperCase(), language: 'en' } })
const myMail = await mailTo(e1, /\/my\/login\/[A-Za-z0-9_-]+/)
check('My prayer link emailed', !!myMail)
const login = await req(ROOT, new URL(myMail!.match, 'http://x').pathname.replace(/^.*\/my\//, '/my/'))
const myCookie = cookieOf(login, 'pt_session')
check('login exchanges the token for a session cookie', login.status === 302 && login.headers.get('location') === '/my' && !!myCookie)
check('login token is single-use', (await req(ROOT, new URL(myMail!.match, 'http://x').pathname.replace(/^.*\/my\//, '/my/'))).headers.get('location') === '/my?notice=link_invalid')
const my = (await req(ROOT, '/api/view?path=/my', { cookie: myCookie })).json()
const mySite = my.page.my.sites.find((s: { orgId: string }) => s.orgId === ramadan)
check('My prayer lists the verified site', my.page.my.signedIn && !!mySite)
check('My prayer change applied in the site org', (await req(ROOT, `/api/my/${ramadan}/${mySite.subscriptionId}/profile`, { cookie: myCookie, body: { language: 'ar' } })).status === 200
  && (await admin.selectFrom('pt_subscription').select('language').where('id', '=', sub1!.id).executeTakeFirstOrThrow()).language === 'ar')
check('My prayer export', (await req(ROOT, '/api/my/export', { cookie: myCookie })).status === 200)
await req(ROOT, '/api/my/logout', { method: 'POST', cookie: myCookie })
check('sign out revokes the session', (await req(ROOT, '/api/my/export', { cookie: myCookie })).status === 401)

console.log('Accounts and sign-in')
const mailSeen = new Set<string>()
let mailSince = Date.now()
// A link of this kind sent to the address since the last request this
// section made, and not used yet.
async function freshLink(address: string, pattern: RegExp): Promise<string | null> {
  for (let i = 0; i < 80; i++) {
    const list = await (await fetch(`${MAILPIT}/api/v1/search?query=${encodeURIComponent(`to:${address}`)}`)).json() as { messages: { ID: string, Created: string }[] }
    for (const m of list.messages ?? []) {
      if (new Date(m.Created).getTime() < mailSince) continue
      const found = ((await (await fetch(`${MAILPIT}/api/v1/message/${m.ID}`)).json()) as { Text: string }).Text.match(pattern)
      if (found && !mailSeen.has(found[0])) {
        mailSeen.add(found[0])
        return new URL(found[0]).pathname
      }
    }
    await Bun.sleep(250)
  }
  return null
}
async function signIn(address: string): Promise<{ cookie: string, raw: string }> {
  mailSince = Date.now()
  await req(ROOT, '/api/my/link', { body: { email: address } })
  const link = await freshLink(address, /https?:\/\/\S+?\/my\/login\/[A-Za-z0-9_-]+/)
  const res = await req(ROOT, link!)
  return { cookie: cookieOf(res, 'pt_session'), raw: res.cookies.find(c => c.startsWith('pt_session=')) ?? '' }
}
const sessionId = (cookie: string) => cookie.split('=')[1]!.split('.')[0]!
const account = await admin.selectFrom('users').select(['id']).where('email', '=', e1).executeTakeFirstOrThrow()
const s1 = await signIn(e1)
check(SHARED ? 'sign-in cookie set for the shared domain' : 'sign-in cookie set for the platform host only', !!s1.cookie && (SHARED ? new RegExp(`Domain=\\.?${ROOT}`, 'i').test(s1.raw) : !/Domain=/i.test(s1.raw)), s1.raw)

check('cross-site write refused (Sec-Fetch-Site)', (await req(ROOT, '/api/my/account', { cookie: s1.cookie, body: { name: 'Smoke' }, headers: { 'sec-fetch-site': 'same-site' } })).status === 403)
check('cross-site write refused (Origin)', (await req(ROOT, '/api/my/account', { cookie: s1.cookie, body: { name: 'Smoke' }, headers: { origin: `http://${SITE}:${PORT}` } })).status === 403)
check('same-origin write accepted', (await req(ROOT, '/api/my/account', { cookie: s1.cookie, body: { name: 'Smoke' }, headers: { 'sec-fetch-site': 'same-origin' } })).status === 200)

const siteHost = `${SITE}:${PORT}`
const pathOf = (loc: string | null) => loc ? new URL(loc).pathname + new URL(loc).search : ''
const toSite = await req(ROOT, `/my/continue?host=${encodeURIComponent(siteHost)}&return=/signup`, { cookie: s1.cookie })
if (SHARED) {
  check('subdomain site sees the shared sign-in', (await req(SITE, '/api/me', { cookie: s1.cookie })).json().account?.email === e1)
  check('subdomain sign-in returns without a code', toSite.status === 302 && toSite.headers.get('location') === `http://${siteHost}/signup`, toSite.headers.get('location'))
} else {
  check('platform sign-in not accepted on a site host', (await req(SITE, '/api/me', { cookie: s1.cookie })).json().account === null)
  check('own site gets a hand-off code at once', toSite.status === 302 && /\/account\/claim\//.test(toSite.headers.get('location') ?? ''), toSite.headers.get('location'))
  const wrongHost = await req(COVERAGE, pathOf(toSite.headers.get('location')))
  check('hand-off code refused on another host', !cookieOf(wrongHost, 'pt_session'))
  const again = await req(ROOT, `/my/continue?host=${encodeURIComponent(siteHost)}&return=/signup`, { cookie: s1.cookie })
  const claimed = await req(SITE, pathOf(again.headers.get('location')))
  const siteCookie = cookieOf(claimed, 'pt_session')
  check('hand-off code signs in on its host', claimed.status === 302 && claimed.headers.get('location') === '/signup' && (await req(SITE, '/api/me', { cookie: siteCookie })).json().account?.email === e1)
  check('site sign-in not accepted on the platform host', (await req(ROOT, '/api/view?path=/my', { cookie: siteCookie })).json().page.my.signedIn === false)
}

const customHost = `smoke-${run}.example.test`
await admin.insertInto('pt_site_domain').values({ org_id: beirut, hostname: customHost, status: 'failing', created_at: new Date() }).execute()
try {
  const toCustom = await req(ROOT, `/my/continue?host=${encodeURIComponent(`${customHost}:${PORT}`)}&return=/`, { cookie: s1.cookie })
  check('unfamiliar custom domain waits for confirmation', toCustom.status === 302 && (toCustom.headers.get('location') ?? '').startsWith('/my?confirm='), toCustom.headers.get('location'))
  const confirmed = await req(ROOT, '/api/my/continue', { cookie: s1.cookie, body: { host: `${customHost}:${PORT}`, return: '/' }, headers: { 'sec-fetch-site': 'same-origin' } })
  const claimedCustom = await req(customHost, pathOf(confirmed.json().url))
  const customCookie = cookieOf(claimedCustom, 'pt_session')
  check('confirmed hand-off signs in on the custom domain', !!customCookie && (await req(customHost, '/api/me', { cookie: customCookie })).json().account?.email === e1)
  check('custom-domain sign-in not accepted on the platform host', (await req(ROOT, '/api/view?path=/my', { cookie: customCookie })).json().page.my.signedIn === false)
} finally {
  await admin.deleteFrom('pt_site_domain').where('hostname', '=', customHost).execute()
}

const toAdmin = await req(ROOT, '/my/admin?to=/', { cookie: s1.cookie })
check('recent sign-in opens the admin hand-off', toAdmin.status === 302 && /\/api\/pt\/handoff\?code=/.test(toAdmin.headers.get('location') ?? ''), toAdmin.headers.get('location'))
const handoffCode = await admin.selectFrom('pt_auth_code').select('authenticated_at').where('user_id', '=', account.id).where('purpose', '=', 'handoff').orderBy('created_at', 'desc').executeTakeFirst()
check('admin hand-off carries the sign-in time', !!handoffCode?.authenticated_at)

const moved = email('moved')
mailSince = Date.now()
const changed = await req(ROOT, '/api/my/email', { cookie: s1.cookie, body: { email: moved, language: 'en' } })
check('fresh sign-in may change the email', changed.status === 200, changed.text)
const confirmPath = await freshLink(moved, /https?:\/\/\S+?\/my\/email\/[A-Za-z0-9_-]+/)
const undoPath = await freshLink(e1, /https?:\/\/\S+?\/my\/email-undo\/[A-Za-z0-9_-]+/)
check('old address told, with an undo link', !!undoPath)
const confirmRes = await req(ROOT, confirmPath!)
check('confirming the new address signs nobody in', confirmRes.headers.get('location') === '/my?notice=email_changed' && !cookieOf(confirmRes, 'pt_session'), confirmRes.headers.get('location'))
check('address changed', (await admin.selectFrom('users').select('email').where('id', '=', account.id).executeTakeFirstOrThrow()).email === moved)
await admin.updateTable('users').set({ password: 'set-by-someone-else' }).where('id', '=', account.id).execute()
const undone = await req(ROOT, undoPath!)
const afterUndo = await admin.selectFrom('users').select(['email', 'password']).where('id', '=', account.id).executeTakeFirstOrThrow()
check('undo restores the old address and removes the password', undone.headers.get('location') === '/my?notice=email_kept' && afterUndo.email === e1 && afterUndo.password === null, afterUndo)
check('undo ends earlier sign-ins', (await req(ROOT, '/api/my/export', { cookie: s1.cookie })).status === 401)

const s2 = await signIn(e1)
await admin.updateTable('pt_account_session').set({ created_at: new Date(Date.now() - 2 * 86_400_000) }).where('id', '=', sessionId(s2.cookie)).execute()
const staleAdmin = await req(ROOT, '/my/admin?to=/', { cookie: s2.cookie })
check('old sign-in asks for a fresh link before the admin app', (staleAdmin.headers.get('location') ?? '').startsWith('/my?notice=reauth'), staleAdmin.headers.get('location'))
const staleEmail = await req(ROOT, '/api/my/email', { cookie: s2.cookie, body: { email: email('late') } })
check('old sign-in may not change the email', staleEmail.status === 403 && staleEmail.json().data?.reauth === true, staleEmail.text)
await req(ROOT, '/api/my/logout', { method: 'POST', cookie: s2.cookie })

// An operator's sign-in here opens no hand-off and changes no address.
await admin.updateTable('users').set({ is_admin: true }).where('id', '=', account.id).execute()
const s3 = await signIn(e1)
const operatorAdmin = await req(ROOT, '/my/admin?to=/orgs', { cookie: s3.cookie })
check('operator gets no admin hand-off', operatorAdmin.status === 302 && /\/orgs$/.test(operatorAdmin.headers.get('location') ?? '') && !/handoff/.test(operatorAdmin.headers.get('location') ?? ''), operatorAdmin.headers.get('location'))
const operatorEmail = await req(ROOT, '/api/my/email', { cookie: s3.cookie, body: { email: email('operator'), language: 'en' } })
check('operator may not change the email here', operatorEmail.status === 403 && !operatorEmail.json().data?.reauth, operatorEmail.text)
check('operator is shown no email change', (await req(ROOT, '/api/view?path=/my', { cookie: s3.cookie })).json().page.my.account.canChangeEmail === false)
await admin.updateTable('users').set({ is_admin: false }).where('id', '=', account.id).execute()
await req(ROOT, '/api/my/logout', { method: 'POST', cookie: s3.cookie })

// The link mailed for a Google / Apple sign-in to an account with admin access.
const identitySubject = `smoke-${run}`
const identityCode = await issueIdentityLink(app, (await accountById(app, account.id))!, 'google', identitySubject, '/my?lang=fr')
const linked = await req(ROOT, `/my/confirm/${identityCode}`)
const identity = await admin.selectFrom('user_identities').select('id').where('user_id', '=', account.id).where('provider', '=', 'google').where('subject', '=', identitySubject).executeTakeFirst()
check('confirmation link signs in and links the identity', linked.status === 302 && linked.headers.get('location') === '/my?lang=fr' && !!cookieOf(linked, 'pt_session') && !!identity, linked.headers.get('location'))
const linkedAgain = await req(ROOT, `/my/confirm/${identityCode}`)
check('confirmation link works once', linkedAgain.headers.get('location') === '/my?notice=link_invalid' && !cookieOf(linkedAgain, 'pt_session'), linkedAgain.headers.get('location'))
await admin.deleteFrom('user_identities').where('user_id', '=', account.id).execute()
await req(ROOT, '/api/my/logout', { method: 'POST', cookie: cookieOf(linked, 'pt_session') })

console.log('App API')
const reg = await req(`api.${ROOT}`, '/v1/devices', { body: { platform: 'ios', app_version: '1.0.0', timezone: 'Asia/Beirut', language: 'en' } })
const device = reg.json()
accounts.push(device.intercessor_id)
const auth = { authorization: `Bearer ${device.credential}` }
check('device registration', reg.status === 201 && !!device.credential)
check('site info', (await req(`api.${ROOT}`, '/v1/sites/demo-247')).json().current_campaign?.goal === 'coverage')
check('content JSON', (await req(`api.${ROOT}`, '/v1/sites/ramadan-demo/content/6?language=fr')).json().blocks.length > 0)
check('subscribe', (await req(`api.${ROOT}`, '/v1/sites/demo-247/subscription', { method: 'PUT', headers: auth, body: { language: 'en', timezone: 'Asia/Beirut' } })).status === 200)
const appCm = await req(`api.${ROOT}`, '/v1/sites/demo-247/commitments', { headers: auth, body: { kind: 'recurring', frequency: 'daily', time: '03:00', timezone: 'Asia/Beirut', duration_min: 30 } })
check('commitment created without email reminder', appCm.status === 201 && (await admin.selectFrom('pt_commitment').select('next_reminder_utc').where('id', '=', appCm.json().id).executeTakeFirstOrThrow()).next_reminder_utc === null)
const appCampaign = appCm.json().campaign_id
check('ping', (await req(`api.${ROOT}`, '/v1/sites/demo-247/pings', { headers: auth, body: { id: crypto.randomUUID(), campaign: appCampaign, day: 1 } })).status === 200)
const amenId = crypto.randomUUID()
const a1 = await req(`api.${ROOT}`, '/v1/sites/demo-247/amen', { headers: auth, body: { id: amenId, campaign: appCampaign, day: 1, seconds: 300 } })
const a2 = await req(`api.${ROOT}`, '/v1/sites/demo-247/amen', { headers: auth, body: { id: amenId, campaign: appCampaign, day: 1, seconds: 300 } })
check('amen recorded once, repeat ignored', a1.json().recorded === true && a2.json().recorded === false)
const subs = (await req(`api.${ROOT}`, '/v1/me/subscriptions', { headers: auth })).json()
check('subscription status list', subs.subscriptions.length === 1 && subs.subscriptions[0].campaigns[0].commitments.length === 1)
check('directory', (await req(`api.${ROOT}`, '/v1/directory')).status === 200)
check('collect app_open', (await req(`api.${ROOT}`, '/v1/collect', { headers: auth, body: { event_type: 'app_open' } })).status === 202)
check('unsubscribe', (await req(`api.${ROOT}`, '/v1/sites/demo-247/subscription', { method: 'DELETE', headers: auth })).json().status === 'unsubscribed')
check('unauthenticated calls refused', (await req(`api.${ROOT}`, '/v1/me/subscriptions')).status === 401)
check('OpenAPI served', (await req(`api.${ROOT}`, '/v1/openapi.json')).json().openapi?.startsWith('3.'))
check('health routes answer on a host that is no site', (await req('nobody-here.example', '/_health/live')).json().status === 'ok' && (await req('nobody-here.example', '/_health/ready')).json().status === 'ok')

console.log('Clean-up')
for (const org of [ramadan, beirut, await orgId('staff')]) {
  await withOrg(admin, org, async (tx) => {
    const channels = await tx.selectFrom('crm_channels').select('id').where('normalized_value', 'in', emails).execute()
    const ids = channels.map(c => c.id)
    if (!ids.length) return
    const contacts = await tx.selectFrom('crm_contact_channels').select('record_id').where('channel_id', 'in', ids).execute()
    const conv = await tx.selectFrom('inbox_conversations').select('id').where('channel_id', 'in', ids).execute()
    if (conv.length) await tx.deleteFrom('pt_story').where('conversation_id', 'in', conv.map(c => c.id)).execute()
    await tx.deleteFrom('inbox_conversations').where('channel_id', 'in', ids).execute()
    if (contacts.length) {
      await tx.deleteFrom('pt_subscription').where('contact_id', 'in', contacts.map(c => c.record_id)).execute()
      await tx.deleteFrom('records_entries').where('id', 'in', contacts.map(c => c.record_id)).execute()
    }
    await tx.deleteFrom('crm_channels').where('id', 'in', ids).execute()
  })
}
await admin.deleteFrom('pt_subscription').where('user_id', 'in', accounts).execute()
await admin.deleteFrom('users').where(eb => eb.or([eb('email', 'in', emails), eb('id', 'in', accounts)])).execute()
await admin.destroy()
await app.destroy()

console.log(failures ? `\n${failures} check(s) failed` : '\nAll checks passed')
process.exit(failures ? 1 : 0)
