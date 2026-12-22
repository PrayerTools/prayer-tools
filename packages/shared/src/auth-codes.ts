// Single-use codes for a person's account, stored hashed in `pt_auth_code`:
// emailed sign-in links, the hand-off of a sign-in to another host (the
// admin app, a site's own domain), confirmation of a new address, the
// old address's way to undo that change, confirmation of a Google /
// Apple sign-in to an account with admin access, the feedback widget's
// sign-in as the person signed in on a site, and the six-digit code that
// proves an address typed into the app.
import { randomInt } from 'node:crypto'
import { sql, type Selectable } from 'kysely'
import type { Db, Tx } from './db/scope'
import type { AuthCodePurpose, PtAuthCodeTable } from './db/schema'
import { hashToken, randomToken } from './tokens'
import { normalizeEmail } from './crm'

export const SIGN_IN_MINUTES = 30
// A sign-in link a site's team sends from the admin app.
export const TEAM_SIGN_IN_HOURS = 24
export const HANDOFF_SECONDS = 120
export const EMAIL_CHANGE_MINUTES = 60
export const EMAIL_UNDO_DAYS = 7
// The link that confirms a Google / Apple sign-in, and how many of them one
// account is sent in an hour.
export const IDENTITY_LINK_MINUTES = 30
export const IDENTITY_LINKS_PER_HOUR = 3

// A code that still works, which always has its account.
export type AuthCode = Selectable<PtAuthCodeTable> & { user_id: string }

const withAccount = (row: Selectable<PtAuthCodeTable> | undefined): AuthCode | null =>
  row?.user_id ? row as AuthCode : null

export async function issueAuthCode(db: Db | Tx, input: {
  userId: string
  purpose: AuthCodePurpose
  ttlMs: number
  host?: string | null
  email?: string | null
  provider?: string | null
  subject?: string | null
  returnTo?: string | null
  authenticatedAt?: Date | null
}): Promise<string> {
  const code = randomToken(32)
  await db.insertInto('pt_auth_code').values({
    user_id: input.userId,
    purpose: input.purpose,
    code_hash: hashToken(code),
    host: input.host ?? null,
    email: input.email ?? null,
    provider: input.provider ?? null,
    subject: input.subject ?? null,
    return_to: input.returnTo ?? null,
    authenticated_at: input.authenticatedAt ?? null,
    expires_at: new Date(Date.now() + input.ttlMs)
  }).execute()
  return code
}

// The code's row while it still works, without using it up.
export async function peekAuthCode(db: Db | Tx, code: string, purpose: AuthCodePurpose): Promise<AuthCode | null> {
  if (!code || code.length > 200) return null
  const row = await db
    .selectFrom('pt_auth_code')
    .selectAll()
    .where('code_hash', '=', hashToken(code))
    .where('purpose', '=', purpose)
    .where('used_at', 'is', null)
    .where('expires_at', '>', new Date())
    .where('user_id', 'is not', null)
    .executeTakeFirst()
  return withAccount(row)
}

// Uses up a code. A hand-off code only works on the host it was issued for.
export async function takeAuthCode(db: Db | Tx, code: string, purpose: AuthCodePurpose, host?: string): Promise<AuthCode | null> {
  if (!code || code.length > 200) return null
  const row = await db
    .updateTable('pt_auth_code')
    .set({ used_at: new Date() })
    .where('code_hash', '=', hashToken(code))
    .where('purpose', '=', purpose)
    .where('used_at', 'is', null)
    .where('expires_at', '>', new Date())
    .where('user_id', 'is not', null)
    .returningAll()
    .executeTakeFirst()
  const taken = withAccount(row)
  if (!taken) return null
  if (purpose === 'handoff' && taken.host !== (host ?? '').toLowerCase()) return null
  return taken
}

// The app's email codes: how long one works, how many wrong tries it takes,
// and how many one address is sent in an hour and a day, whichever phones
// ask. Six digits are guessable, so these together bound the guesses at an
// address's code.
export const APP_EMAIL_MINUTES = 15
export const APP_EMAIL_ATTEMPTS = 5
export const APP_EMAILS_PER_HOUR = 5
export const APP_EMAILS_PER_DAY = 10

// A code only works on the phone's account that asked for it, for the
// address it was mailed to, so both are in its hash.
const appEmailHash = (userId: string, email: string, code: string) => hashToken(`app_email:${userId}:${email}:${code}`)

// A fresh six-digit code for `email`, asked for by the phone acting for
// `userId`, replacing the phone's earlier ones. The count per address takes
// in codes whose account has since been deleted (pt_T050). Once the address was sent its
// share there is no code, and `retryAfter` says in how many seconds there can be.
export async function issueAppEmailCode(db: Db, userId: string, address: string): Promise<{ code: string, retryAfter: null } | { code: null, retryAfter: number }> {
  const email = normalizeEmail(address).normalized
  return await db.transaction().execute(async (tx) => {
    // Requests for one address take turns, so they count each other's codes.
    await sql`SELECT pg_advisory_xact_lock(hashtextextended(${`app_email:${email}`}, 0))`.execute(tx)
    const sent = await tx
      .selectFrom('pt_auth_code')
      .select('created_at')
      .where('purpose', '=', 'app_email')
      .where('email', '=', email)
      .where('created_at', '>', new Date(Date.now() - 86_400_000))
      .orderBy('created_at', 'desc')
      .execute()
    // Each limit frees up when the code that filled it is as old as its window.
    const freeAt = (max: number, windowMs: number) => {
      const filled = sent[max - 1]
      return filled ? new Date(filled.created_at).getTime() + windowMs : 0
    }
    const wait = Math.max(freeAt(APP_EMAILS_PER_HOUR, 3_600_000), freeAt(APP_EMAILS_PER_DAY, 86_400_000)) - Date.now()
    if (wait > 0) return { code: null, retryAfter: Math.ceil(wait / 1000) }
    await tx.updateTable('pt_auth_code').set({ used_at: new Date() })
      .where('user_id', '=', userId).where('purpose', '=', 'app_email').where('used_at', 'is', null).execute()
    const code = String(randomInt(1_000_000)).padStart(6, '0')
    await tx.insertInto('pt_auth_code').values({
      user_id: userId,
      purpose: 'app_email',
      // A used code's row stays a day, so the same digits may come up again.
      code_hash: `${appEmailHash(userId, email, code)}:${randomToken(8)}`,
      email,
      expires_at: new Date(Date.now() + APP_EMAIL_MINUTES * 60_000)
    }).execute()
    return { code, retryAfter: null }
  })
}

// Uses up the phone's code for `email`. A wrong one counts against it, and
// after APP_EMAIL_ATTEMPTS the right one no longer works either.
export async function takeAppEmailCode(db: Db, userId: string, address: string, code: string): Promise<boolean> {
  const email = normalizeEmail(address).normalized
  if (!/^\d{6}$/.test(code)) return false
  return await db.transaction().execute(async (tx) => {
    const row = await tx
      .selectFrom('pt_auth_code')
      .select(['id', 'code_hash', 'attempts'])
      .where('user_id', '=', userId)
      .where('purpose', '=', 'app_email')
      .where('email', '=', email)
      .where('used_at', 'is', null)
      .where('expires_at', '>', new Date())
      .forUpdate()
      .executeTakeFirst()
    if (!row || row.attempts >= APP_EMAIL_ATTEMPTS) return false
    const right = row.code_hash.split(':')[0] === appEmailHash(userId, email, code)
    await tx.updateTable('pt_auth_code')
      .set(right ? { used_at: new Date() } : { attempts: row.attempts + 1 })
      .where('id', '=', row.id)
      .execute()
    return right
  })
}

// A same-site path to return to after signing in: `/…`, never `//…`.
export function safeReturnPath(value: unknown, fallback = '/'): string {
  return typeof value === 'string' && /^\/(?![/\\])[^\s]*$/.test(value) && value.length <= 500 ? value : fallback
}
