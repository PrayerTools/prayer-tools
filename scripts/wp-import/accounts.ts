// Accounts for the WordPress network's people. WordPress had their addresses,
// so the import verifies them, and makes its super admins operators.
import { sql } from 'kysely'
import type { Db, Tx } from '@prayertools/shared/db/scope'
import { accountByEmail, ensureAccount, isOperator, markAccountVerified, resetAdminAccess, type Account } from '@prayertools/shared/accounts'

export interface WpPerson {
  email: string
  // Given to an account that has no name yet.
  name: string | null
  // A WordPress super admin.
  operator: boolean
}

// An account that was there before the import and had its admin access cleared.
export interface ClearedAccount {
  email: string
  // The import made it an operator.
  operator: boolean
}

// The verified account for a person's address, an operator when they are one.
// An account already there may have been set up by someone who doesn't hold
// the address, so its admin access is cleared before it gains either.
export async function importAccount(db: Db, person: WpPerson): Promise<{ id: string, cleared: ClearedAccount | null }> {
  return await db.transaction().execute(async (tx) => {
    const existed = !!await accountByEmail(tx, person.email)
    const account = await ensureAccount(tx, person.email)
    const promote = person.operator && !await isOperator(tx, account.id)
    if (!account.verified) await markAccountVerified(tx, account.id)
    else if (promote) await resetAdminAccess(tx, account.id)
    const name = !account.display_name && person.name ? person.name : null
    if (promote || name) {
      await tx.updateTable('users').set({ ...(promote ? { is_admin: true } : {}), ...(name ? { display_name: name } : {}) }).where('id', '=', account.id).execute()
    }
    const cleared = existed && (!account.verified || promote)
    return { id: account.id, cleared: cleared ? { email: account.email ?? person.email, operator: promote } : null }
  })
}

// Verifies the account of a subscriber whose address WordPress had confirmed.
// Returns the report's entry when the account held a way into the admin app
// that verifying it cleared: a password, an admin sign-in or a Google / Apple link.
export async function verifySubscriberAccount(tx: Tx, account: Account): Promise<ClearedAccount | null> {
  if (account.verified) return null
  const held = await sql<{ yes: boolean }>`
    SELECT (u.password IS NOT NULL
      OR EXISTS (SELECT 1 FROM sessions s WHERE s.user_id = u.id)
      OR EXISTS (SELECT 1 FROM user_identities i WHERE i.user_id = u.id)) AS yes
    FROM users u WHERE u.id = ${account.id}
  `.execute(tx)
  await markAccountVerified(tx, account.id)
  return held.rows[0]?.yes && account.email ? { email: account.email, operator: false } : null
}
