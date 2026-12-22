// Take me off my prayers on every site (the prayers stay in the campaigns'
// history) and delete my details, then every phone of the account, as
// deleting in the app does (each phone clears itself the next time it asks),
// then the account itself with its Google / Apple links and sign-ins, unless
// it is still in use (see deleteAccountOnRequest); the reply then says why
// it stays.
import { limit } from '../../utils/request'
import { endAccountSession, requireSessionUser } from '../../utils/account-session'
import { deleteAccountData } from '../../utils/account-removal'
import { removeDevicesForDeletion } from '@prayertools/shared/accounts'
import { useDb } from '../../utils/db'

export default defineEventHandler(async (event) => {
  limit(event, 'my-delete', 3, 60_000)
  const userId = await requireSessionUser(event)
  // The session goes before the account, which the session row refers to.
  const res = await deleteAccountData(userId, 'my_prayer', async () => {
    await removeDevicesForDeletion(useDb(), userId)
    await endAccountSession(event)
  })
  return res.deleted ? { ok: true, account_deleted: true } : { ok: true, account_deleted: false, kept_reason: res.reason }
})
