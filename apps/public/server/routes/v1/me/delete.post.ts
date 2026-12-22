// "Delete my account" from the app: the account's link to its prayers on
// every site (the prayers stay in the campaigns' history) and its contacts, then every phone of the account (each one's credential
// stops working), then the account itself unless it is still in use, as on
// the web. `kept_reason` says why it stays.
import { useDb } from '../../../utils/db'
import { requireDevice } from '../../../utils/app-api'
import { limit } from '../../../utils/request'
import { deleteAccountData } from '../../../utils/account-removal'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  limit(event, 'v1-delete', 3, 60_000)
  const res = await deleteAccountData(device.userId, 'app', () =>
    useDb().deleteFrom('pt_user_device').where('user_id', '=', device.userId).execute())
  return res.deleted ? { ok: true, account_deleted: true } : { ok: true, account_deleted: false, kept_reason: res.reason }
})
