// Click counting for site email: each link in a sent email's body goes through
// `go.<base host>/~c/<token>`, a signed token naming the email, the delivery,
// the link's place in the body and where it goes. The public server records
// the click in the site's org and redirects. `~` can't start a site slug.
import { createHmac, timingSafeEqual } from 'node:crypto'
import { sql } from 'kysely'
import { goOrigin, platformConfig } from './config'
import { withOrg, type Db } from './db/scope'

export const CLICK_PATH = '/~c/'
export const CLICK_RETENTION_DAYS = 365
// A click this soon after the email went out is a mail scanner checking the link.
export const SCANNER_SECONDS = 10

export interface ClickPayload {
  o: string
  e: string
  d: string
  i: number
  u: string
}

function sign(payload: string): Buffer {
  return createHmac('sha256', platformConfig().secret).update(`click:${payload}`).digest()
}

export function clickUrl(p: ClickPayload): string {
  const payload = Buffer.from(JSON.stringify(p)).toString('base64url')
  return `${goOrigin()}${CLICK_PATH}${payload}.${sign(payload).toString('base64url')}`
}

export function verifyClick(token: string): ClickPayload | null {
  const dot = token.lastIndexOf('.')
  if (dot <= 0) return null
  const payload = token.slice(0, dot)
  const expected = sign(payload)
  const actual = Buffer.from(token.slice(dot + 1), 'base64url')
  if (expected.length !== actual.length || !timingSafeEqual(expected, actual)) return null
  try {
    const p = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8')) as ClickPayload
    if (typeof p.o !== 'string' || typeof p.e !== 'string' || typeof p.d !== 'string' || typeof p.i !== 'number' || !/^https?:\/\//i.test(String(p.u))) return null
    return p
  } catch {
    return null
  }
}

// Records a click unless it came within SCANNER_SECONDS of the email going
// out. Returns whether it was recorded.
export async function recordClick(db: Db, p: ClickPayload, now: Date = new Date()): Promise<boolean> {
  return await withOrg(db, p.o, async (tx) => {
    const res = await sql<{ id: string }>`
      INSERT INTO marketing_click (email_id, delivery_id, link_index, url)
      SELECT d.email_id, d.id, ${p.i}, ${p.u}
      FROM marketing_delivery d
      WHERE d.id = ${p.d} AND d.email_id = ${p.e} AND d.sent_at IS NOT NULL
        AND d.sent_at <= ${new Date(now.getTime() - SCANNER_SECONDS * 1000)}::timestamptz
      RETURNING id
    `.execute(tx)
    return res.rows.length > 0
  })
}
