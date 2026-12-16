// Download my data across every site.
import { requireSessionUser } from '../../utils/account-session'
import { accountExport } from '../../utils/account-removal'

export default defineEventHandler(async (event) => {
  const userId = await requireSessionUser(event)
  const body = await accountExport(userId)
  setResponseHeader(event, 'content-type', 'application/json; charset=utf-8')
  setResponseHeader(event, 'content-disposition', 'attachment; filename="my-prayer-data.json"')
  return JSON.stringify(body, null, 2)
})
