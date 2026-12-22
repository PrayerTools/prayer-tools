// Removes this device's credential (sign out / uninstall clean-up). A phone
// signed in to an account leaves a line in the account's activity log, so
// it is known the person signed out of it.
import { sql } from 'kysely'
import { jsonb } from '@prayertools/shared/db/json'
import { useDb } from '../../../utils/db'
import { requireDevice } from '../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  const row = await useDb().deleteFrom('pt_user_device').where('id', '=', device.deviceId).returning(['platform', 'app_version']).executeTakeFirst()
  const account = await useDb().selectFrom('users').select('email').where('id', '=', device.userId).executeTakeFirst()
  if (row && account?.email) {
    await sql`
      INSERT INTO activity_logs (event_type, table_name, record_id, user_id, user_agent, metadata)
      VALUES ('app.signed_out', 'pt_user_device', ${device.deviceId}, ${device.userId}, ${getRequestHeader(event, 'user-agent') ?? null},
              ${jsonb({ platform: row.platform, app_version: row.app_version })})
    `.execute(useDb())
  }
  return { ok: true }
})
