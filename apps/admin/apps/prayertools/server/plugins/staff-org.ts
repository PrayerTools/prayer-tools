import { db } from '#core/server/utils/database'
import { migrationsReady } from '#core/server/utils/migration-status'
import { setStaffOrgApps } from '@prayertools/shared/site'
import { ptStaffOrgId } from '../utils/pt-sites'

// Creates the staff org if missing and applies its app set from code on every boot.
export default defineNitroPlugin(() => {
  migrationsReady()
    .then(async ({ database }) => {
      if (database) await setStaffOrgApps(db as never, await ptStaffOrgId())
    })
    .catch(err => console.warn('[pt] staff org apps', err))
})
