// A click on a link in site email: recorded in the site's org (a HEAD request
// or a scanner's click straight after delivery isn't), then on to the link.
import type { H3Event } from 'h3'
import { recordClick, verifyClick } from '@prayertools/shared/marketing-clicks'
import { useDb } from './db'

export async function followClick(event: H3Event, token: string) {
  const click = verifyClick(decodeURIComponent(token))
  if (!click) throw createError({ statusCode: 404, statusMessage: 'Not found' })
  setResponseHeader(event, 'cache-control', 'no-store')
  if (event.method === 'GET') {
    await recordClick(useDb(), click).catch(err => console.error('[click] not recorded', err))
  }
  return sendRedirect(event, click.u, 302)
}
