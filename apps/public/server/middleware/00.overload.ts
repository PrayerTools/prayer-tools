// Past PT_MAX_IN_FLIGHT requests in progress, this process answers new ones
// with an immediate 503 rather than queueing them: a queue without a limit
// holds every waiting request in memory until the process runs out. Page
// requests get a small page in the visitor's language that reloads itself;
// API requests get plain text. Health checks and build assets always pass.
import { isHealthPath } from '../lib/health'
import { busyLanguage, busyPage, BUSY_RETRY_SECONDS, createInFlight, DEFAULT_MAX_IN_FLIGHT } from '../lib/overload'

const inFlight = createInFlight(Number(process.env.PT_MAX_IN_FLIGHT) || DEFAULT_MAX_IN_FLIGHT)
const API_PREFIXES = ['/api/', '/v1/', '/ics/']

export default defineEventHandler((event) => {
  const path = event.path.split('?')[0]!
  if (isHealthPath(path) || path.startsWith('/_nuxt/')) return
  const release = inFlight.acquire()
  if (!release) {
    setResponseStatus(event, 503, 'Busy')
    setResponseHeader(event, 'retry-after', BUSY_RETRY_SECONDS)
    setResponseHeader(event, 'cache-control', 'no-store')
    if (event.method === 'GET' && !API_PREFIXES.some(p => path.startsWith(p))) {
      setResponseHeader(event, 'content-type', 'text/html; charset=utf-8')
      return busyPage(busyLanguage(getRequestHeader(event, 'accept-language')))
    }
    setResponseHeader(event, 'content-type', 'text/plain; charset=utf-8')
    return 'Busy. Please try again in a moment.'
  }
  event.node.res.once('close', release)
})
