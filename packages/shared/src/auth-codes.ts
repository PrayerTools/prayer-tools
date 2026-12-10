// Single-use codes for a person's account, stored hashed in `pt_auth_code`:
// emailed sign-in links, the hand-off of a sign-in to another host (the
// admin app, a site's own domain), confirmation of a new address, the
// old address's way to undo that change, confirmation of a Google /
// Apple sign-in to an account with admin access, and the feedback widget's
// sign-in as the person signed in on a site.
import type { Selectable } from 'kysely'
import type { Db, Tx } from './db/scope'
import type { AuthCodePurpose, PtAuthCodeTable } from './db/schema'
import { hashToken, randomToken } from './tokens'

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

export type AuthCode = Selectable<PtAuthCodeTable>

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
    .executeTakeFirst()
  return row ?? null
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
    .returningAll()
    .executeTakeFirst()
  if (!row) return null
  if (purpose === 'handoff' && row.host !== (host ?? '').toLowerCase()) return null
  return row
}

// A same-site path to return to after signing in: `/…`, never `//…`.
export function safeReturnPath(value: unknown, fallback = '/'): string {
  return typeof value === 'string' && /^\/(?![/\\])[^\s]*$/.test(value) && value.length <= 500 ? value : fallback
}
