import { registerCrossSiteDb } from '@prayertools/shared/db/cross-site'

// The staff org's list conditions read across sites on the operator connection.
export default defineNitroPlugin(() => {
  registerCrossSiteDb(ptAdminDb() as never)
})
