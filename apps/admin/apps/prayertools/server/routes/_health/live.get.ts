// Liveness: the process is serving. No database access of its own.
export default defineEventHandler((event) => {
  setHeader(event, 'cache-control', 'no-store')
  return { status: 'ok', release: process.env.PT_RELEASE || null }
})
