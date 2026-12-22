// Download my data: everything the device's account holds, across every
// site, as My prayer's "Download my data" gives it.
import { requireDevice } from '../../../utils/app-api'
import { limit } from '../../../utils/request'
import { accountExport } from '../../../utils/account-removal'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  limit(event, 'v1-export', 5, 60_000)
  setResponseHeader(event, 'cache-control', 'private, no-store')
  return await accountExport(device.userId)
})
