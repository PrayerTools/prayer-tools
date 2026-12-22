// Email sign-in in the app, step two: the emailed code proves the address, and
// the phone's anonymous account joins the address's account, as with Google
// or Apple (`identity.post.ts`). 403 `code`: wrong, used or expired, or too
// many wrong tries.
import { normalizeEmail } from '@prayertools/shared/crm'
import { appEmailSignIn } from '@prayertools/shared/app-sign-in'
import { takeAppEmailCode } from '@prayertools/shared/auth-codes'
import { useDb } from '../../../../../utils/db'
import { limit, readJson, str } from '../../../../../utils/request'
import { appAccountJson, markDeviceSignedIn, requireDevice } from '../../../../../utils/app-api'
import { syncAccountEverywhere } from '../../../../../utils/my'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-email-confirm', 10, 60_000)
  const device = await requireDevice(event)
  const body = await readJson(event, 1024)
  const { normalized, valid } = normalizeEmail(str(body.email, 254))
  if (!valid) throw createError({ statusCode: 400, statusMessage: 'email' })
  const db = useDb()
  if (!(await takeAppEmailCode(db, device.userId, normalized, str(body.code, 12)))) throw createError({ statusCode: 403, statusMessage: 'code' })
  const language = await db.selectFrom('pt_user_device').select('language').where('id', '=', device.deviceId).executeTakeFirst()
  const signIn = await appEmailSignIn(db, device.userId, normalized, language?.language ?? null)
  if (signIn.refused) throw createError({ statusCode: 409, statusMessage: signIn.refused })
  const { account, combined } = signIn
  // The name typed at sign-up, for an account that has none yet.
  const name = str(body.name, 200).trim()
  if (name && !account.display_name) {
    await db.updateTable('users').set({ display_name: name, updated: new Date() }).where('id', '=', account.id).execute()
    account.display_name = name
  }
  await syncAccountEverywhere(account.id)
  await markDeviceSignedIn(device.deviceId)
  return { ...await appAccountJson(account), combined_times: combined }
})
