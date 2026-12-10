// Google / Apple sign-in in the app. The phone sends the ID token the
// provider's own sign-in sheet gave it; the server finds the account for
// that identity, as the web's sign-in does (by the identity, else by its
// verified address, else a new account), and moves the phone's anonymous
// account into it (`joinAppAccount`). The phone's credential then acts for
// that account.
//
// The app reaches only prayer: subscriptions, prayer times and prayers. So
// an account with admin access the identity isn't linked to yet is signed
// into here without linking the identity, which would let the same Google
// or Apple login open the admin app; the web asks such an account to confirm
// by email first. Every other account gets the identity linked, as on the
// web, so the same login also works on My prayer.
import { accountForIdentity } from '@prayertools/shared/accounts'
import { joinAppAccount } from '@prayertools/shared/app-sign-in'
import { useDb } from '../../../../utils/db'
import { limit, readJson, str } from '../../../../utils/request'
import { requireDevice } from '../../../../utils/app-api'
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
  const { account } = await accountForIdentity(db, body.provider, profile, language?.language ?? null)
  await joinAppAccount(db, device.userId, account)
  await syncAccountEverywhere(account.id)
  return {
    intercessor_id: account.id,
    name: account.display_name || null,
    email: account.email
  }
})
