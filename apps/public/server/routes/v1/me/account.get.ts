// The account the phone is signed in to; `email` is null while it is anonymous.
import { accountById } from '@prayertools/shared/accounts'
import { useDb } from '../../../utils/db'
import { appAccountJson, requireDevice } from '../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  return await appAccountJson((await accountById(useDb(), device.userId))!)
})
