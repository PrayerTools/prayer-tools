// Before "Delete my account": whether the account would stay, and why
// (`keeps`), with the sites the person is a champion of when that is why.
import { requireDevice } from '../../../utils/app-api'
import { accountDeletionPreview } from '../../../utils/account-removal'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  const preview = await accountDeletionPreview(device.userId)
  setResponseHeader(event, 'cache-control', 'private, no-store')
  return { keeps: preview.keeps, champion_of: preview.championOf }
})
