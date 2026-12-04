// k6 load test for the public server: people praying (prayer page, a ping
// every 30 s, amen) and web signups, spread over the seeded load-test sites.
// Each virtual user in the prayer scenario is one person praying.
//
// k6 run -e PROFILE=steady -e TARGETS=targets.json [-e ORIGIN=10.136.0.4] [-e SCHEME=https] scripts/load/load.js
//
// PROFILE   smoke | steady | step | spike | soak
// PEOPLE    people praying at once (steady and soak; default 3000)
// STEPS     people praying at once at each step of the step test (default 1000,2000,3000,4000)
// PEAK      people praying at once at the top of the spike (default 10000)
// HOURS     soak length (default 8)
// SIGNUPS   signups per minute (default depends on the profile)
// PAGE_RATE share of prayer sessions that load the page from the origin; the
//           rest are served from Cloudflare's cache in production (default 0.1)
// ORIGIN    sends every site host to this address instead of DNS, for
//           reaching Caddy directly
import http from 'k6/http'
import { check, sleep } from 'k6'
import { SharedArray } from 'k6/data'

const targets = new SharedArray('targets', () => JSON.parse(open(__ENV.TARGETS || 'targets.json')))
const scheme = __ENV.SCHEME || 'https'
const pageRate = Number(__ENV.PAGE_RATE || 0.1)
const profile = __ENV.PROFILE || 'smoke'
const people = Number(__ENV.PEOPLE || 3000)
const peak = Number(__ENV.PEAK || 10000)
const hours = Number(__ENV.HOURS || 8)
const steps = (__ENV.STEPS || '1000,2000,3000,4000').split(',').map(Number)
// Pings follow the prayer page: on opening, at 30 s and 60 s, then every
// minute. PING_EVERY=<seconds> pings at that fixed interval instead.
const pingEvery = Number(__ENV.PING_EVERY || 0)

const PROFILES = {
  smoke: { pray: [{ duration: '30s', target: 20 }, { duration: '2m', target: 20 }], signups: 6, length: '150s' },
  steady: { pray: [{ duration: '4m', target: people }, { duration: '4m', target: people }], signups: 30, length: '8m' },
  // Each step ramps for a minute and holds for a minute: pings come every 30 s, so a level needs about a minute to settle.
  step: { pray: steps.flatMap(n => [{ duration: '1m', target: n }, { duration: '1m', target: n }]), signups: 30, length: `${steps.length * 2}m` },
  spike: { pray: [{ duration: '2m', target: people }, { duration: '3m', target: peak }, { duration: '5m', target: peak }, { duration: '2m', target: people }], signups: 180, length: '12m' },
  soak: { pray: [{ duration: '5m', target: people }, { duration: `${hours * 60}m`, target: people }], signups: 20, length: `${hours * 60 + 5}m` }
}
const p = PROFILES[profile]
if (!p) throw new Error(`unknown PROFILE ${profile}`)

export const options = {
  insecureSkipTLSVerify: true,
  hosts: __ENV.ORIGIN ? Object.fromEntries(targets.map(t => [t.host.split(':')[0], __ENV.ORIGIN])) : undefined,
  scenarios: {
    pray: { executor: 'ramping-vus', exec: 'pray', startVUs: 0, stages: p.pray, gracefulRampDown: '30s', gracefulStop: '30s' },
    signup: {
      executor: 'constant-arrival-rate', exec: 'signup', rate: Number(__ENV.SIGNUPS || p.signups), timeUnit: '1m',
      duration: p.length, preAllocatedVUs: 20, maxVUs: 200
    }
  },
  thresholds: {
    'http_req_failed': ['rate<0.01'],
    'http_req_duration{name:ping}': ['p(95)<500'],
    'http_req_duration{name:signup}': ['p(95)<2000'],
    'http_req_duration{name:page}': ['p(95)<1500']
  }
}

function uuid() {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = Math.random() * 16 | 0
    return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16)
  })
}

const COUNTRIES = ['US', 'FR', 'GB', 'DE', 'NG', 'KE', 'BR', 'ID', 'PH', 'IN']

// The app rate-limits per visitor address, which Cloudflare passes in CF-Connecting-IP.
function headers(ip) {
  return { 'content-type': 'application/json', 'cf-connecting-ip': ip, 'cf-ipcountry': COUNTRIES[Math.floor(Math.random() * COUNTRIES.length)] }
}

function randomIp() {
  return `10.${Math.floor(Math.random() * 250)}.${Math.floor(Math.random() * 250)}.${1 + Math.floor(Math.random() * 250)}`
}

function pick() {
  return targets[Math.floor(Math.random() * targets.length)]
}

export function pray() {
  const t = pick()
  const base = `${scheme}://${t.host}`
  const h = headers(randomIp())
  if (Math.random() < pageRate) {
    const res = http.get(`${base}/pray/${t.day}`, { headers: h, tags: { name: 'page' } })
    check(res, { 'page 200': r => r.status === 200 })
  }
  const session = { id: uuid(), visitor: uuid(), campaign: t.campaignId, day: t.day, language: 'en', source: 'porch', p: null }
  const seconds = (5 + Math.floor(Math.random() * 15)) * 60
  // Visitors arrive spread out, not all on the same beat.
  sleep(Math.random() * 30)
  for (let i = 0, elapsed = 0; elapsed < seconds; i++) {
    const res = http.post(`${base}/api/pray/ping`, JSON.stringify({ ...session, minutes: i === 0 }), { headers: h, tags: { name: 'ping' } })
    check(res, { 'ping 200': r => r.status === 200 })
    const gap = pingEvery || (i < 2 ? 30 : 60)
    sleep(gap)
    elapsed += gap
  }
  if (Math.random() < 0.7) {
    const res = http.post(`${base}/api/pray/amen`, JSON.stringify({ id: session.id }), { headers: h, tags: { name: 'amen' } })
    check(res, { 'amen 200': r => r.status === 200 })
  }
}

const TIMEZONES = ['Asia/Riyadh', 'Africa/Cairo', 'Europe/Paris', 'America/New_York', 'Asia/Jakarta']

export function signup() {
  const t = pick()
  const body = {
    campaign: 'ramadan',
    email: `k6-${uuid()}@loadtest.example.com`,
    name: 'Load signup',
    language: 'en',
    timezone: TIMEZONES[Math.floor(Math.random() * TIMEZONES.length)],
    commitments: [{ kind: 'recurring', frequency: 'daily', days_of_week: [], day_of_month: null, time: '05:00', duration_min: 15 }],
    consents: { site_updates: false, platform_news: false, custom: [] },
    answers: {},
    referral: null,
    from: null,
    turnstile: null
  }
  const res = http.post(`${scheme}://${t.host}/api/signup`, JSON.stringify(body), { headers: headers(randomIp()), tags: { name: 'signup' } })
  check(res, { 'signup 200': r => r.status === 200 })
}
