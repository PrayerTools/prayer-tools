import { requireOperatorAdmin } from '#tenant/server'
import { directoryReview } from '@prayertools/shared/directory'

export default defineEventHandler(async (event) => {
  await requireOperatorAdmin(event)
  return { entries: await directoryReview(ptAdminDb()) }
})
