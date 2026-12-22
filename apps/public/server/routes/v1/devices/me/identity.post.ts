// Google / Apple sign-in in the app. The phone sends the ID token the
// provider's own sign-in sheet gave it; the server finds the account for
// that identity, as the web's sign-in does (by the identity, else by its
// verified address, else a new account), and moves the phone's anonymous
// account into it (`joinAppAccount`). The phone's credential then acts for
// that account, and the identity is linked to it as on the web, so the same
// login also works on My prayer.
//
// Refused, with nothing written and nothing on the phone moved (`appSignIn`):
// - 403 `confirm_on_web`: an account with admin access this login isn't
//   linked to yet. The web confirms by email before linking, so the app
//   sends the person there to sign in once.
// - 409 `signed_in_elsewhere`: the phone is already signed in, and this
//   login belongs to another account or to none yet.
import { appSignIn } from '@prayertools/shared/app-sign-in'
import { useDb } from '../../../../utils/db'
import { limit, readJson, str } from '../../../../utils/request'
import { appAccountJson, markDeviceSignedIn, requireDevice } from '../../../../utils/app-api'
import { syncAccountEverywhere } from '../../../../utils/my'
import { appIdentityProfile, isSocialProvider } from '../../../../utils/social-sign-in'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-identity', 10, 60_000)
  const device = await requireDevice(event)
  const body = await readJson(event, 8192)
  if (!isSocialProvider(body.provider)) throw createError({ statusCode: 400, statusMessage: 'provider' })
  const idToken = str(body.id_token, 6000)
  if (!idToken) throw createError({ statusCode: 400, statusMessage: 'id_token' })
  const profile = await appIdentityProfile(body.provider, idToken, body.name)
  if (!profile) throw createError({ statusCode: 401, statusMessage: 'Sign-in not accepted' })
  const db = useDb()
  const language = await db.selectFrom('pt_user_device').select('language').where('id', '=', device.deviceId).executeTakeFirst()
  const signIn = await appSignIn(db, device.userId, body.provider, profile, language?.language ?? null)
  if (signIn.refused === 'confirm_on_web') throw createError({ statusCode: 403, statusMessage: signIn.refused })
  if (signIn.refused) throw createError({ statusCode: 409, statusMessage: signIn.refused })
  const { account, combined } = signIn
  await syncAccountEverywhere(account.id)
  await markDeviceSignedIn(device.deviceId)
  return { ...await appAccountJson(account), combined_times: combined }
})
