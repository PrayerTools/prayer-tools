import { isValidTimezone } from '@prayertools/shared/dates'
import { moveAppSubscriptionsToZone } from '@prayertools/shared/app-timezone'
import { useDb } from '../../../utils/db'
import { readJson, str } from '../../../utils/request'
import { requireDevice } from '../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  const body = await readJson(event, 4096)
  const patch: Record<string, string | boolean | Date | null> = { last_seen_at: new Date() }
  if ('timezone' in body) {
    const tz = str(body.timezone, 64)
    if (tz && !isValidTimezone(tz)) throw createError({ statusCode: 400, statusMessage: 'timezone' })
    patch.timezone = tz || null
  }
  if ('language' in body) patch.language = str(body.language, 10) || null
  if ('push_id' in body) patch.push_id = str(body.push_id, 400) || null
  if ('app_version' in body) patch.app_version = str(body.app_version, 40) || null
  if ('platform' in body) patch.platform = str(body.platform, 20) || null
  // The app's notifications switch: off, the server's pushes skip this phone.
  if ('notifications' in body) {
    if (typeof body.notifications !== 'boolean') throw createError({ statusCode: 400, statusMessage: 'notifications' })
    patch.notifications = body.notifications
  }
  await useDb().updateTable('pt_user_device').set(patch).where('id', '=', device.deviceId).execute()
  // The account's app subscriptions follow the phone to its new zone.
  if (typeof patch.timezone === 'string') await moveAppSubscriptionsToZone(useDb(), device.userId, patch.timezone)
  return { ok: true }
})
