// "Delete my account" from the app: the account's link to its prayers on
// every site (the prayers stay in the campaigns' history) and its contacts, then every phone of the account (each one is told,
// with `Account deleted`, the next time it asks), then the account itself unless it is still in use, as on
// the web. `kept_reason` says why it stays.
import { removeDevicesForDeletion } from '@prayertools/shared/accounts'
import { useDb } from '../../../utils/db'
import { requireDevice } from '../../../utils/app-api'
import { limit } from '../../../utils/request'
import { deleteAccountData } from '../../../utils/account-removal'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  limit(event, 'v1-delete', 3, 60_000)
  const res = await deleteAccountData(device.userId, 'app', () => removeDevicesForDeletion(useDb(), device.userId))
  return res.deleted ? { ok: true, account_deleted: true } : { ok: true, account_deleted: false, kept_reason: res.reason }
})
