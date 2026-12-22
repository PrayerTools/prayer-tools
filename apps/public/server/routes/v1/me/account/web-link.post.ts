// A link that opens My prayer in the browser signed in as the phone's
// account: a one-time hand-off code for the platform host, used up by
// `/my/claim/<code>` within two minutes. The browser's sign-in dates from
// when the phone signed in, so the admin app still asks a phone that signed
// in more than a day ago for a fresh email link. 403 `signed_out` while the
// phone is anonymous.
import { HANDOFF_SECONDS, issueAuthCode } from '@prayertools/shared/auth-codes'
import { platformConfig, platformOrigin } from '@prayertools/shared/config'
import { useDb } from '../../../../utils/db'
import { limit } from '../../../../utils/request'
import { requireSignedInAccount } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-web-link', 30, 3_600_000)
  const { device, account } = await requireSignedInAccount(event)
  const db = useDb()
  const row = await db.selectFrom('pt_user_device').select(['signed_in_at', 'created_at']).where('id', '=', device.deviceId).executeTakeFirstOrThrow()
  const code = await issueAuthCode(db, {
    userId: account.id,
    purpose: 'handoff',
    host: platformConfig().platformHost.toLowerCase(),
    ttlMs: HANDOFF_SECONDS * 1000,
    authenticatedAt: new Date(row.signed_in_at ?? row.created_at)
  })
  return { url: `${platformOrigin()}/my/claim/${code}` }
})
