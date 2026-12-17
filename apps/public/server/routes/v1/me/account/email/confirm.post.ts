// The code from the new address moves the account to it, on every site's
// contact too. The old address is told, with a link that puts it back, as
// when the address changes on My prayer. 403 `code`: wrong, used or expired.
import { normalizeEmail } from '@prayertools/shared/crm'
import { accountById } from '@prayertools/shared/accounts'
import { EMAIL_UNDO_DAYS, issueAuthCode, takeAppEmailCode } from '@prayertools/shared/auth-codes'
import { emailChangeNoticeEmail } from '@prayertools/shared/email/templates'
import { platformOrigin } from '@prayertools/shared/config'
import { useDb } from '../../../../../utils/db'
import { background, limit, readJson, str } from '../../../../../utils/request'
import { queueAccountMail } from '../../../../../utils/mail'
import { UI_LANGUAGES } from '../../../../../utils/site-data'
import { setAccountEmail } from '../../../../../utils/account-links'
import { appAccountJson, requireEditableAccount, requireRecentSignIn } from '../../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-email-confirm', 10, 60_000)
  const { device, account } = await requireEditableAccount(event)
  await requireRecentSignIn(device)
  const body = await readJson(event, 1024)
  const { normalized, valid } = normalizeEmail(str(body.email, 254))
  if (!valid) throw createError({ statusCode: 400, statusMessage: 'email' })
  const db = useDb()
  if (!(await takeAppEmailCode(db, account.id, normalized, str(body.code, 12)))) throw createError({ statusCode: 403, statusMessage: 'code' })
  const old = account.email!
  if (!(await setAccountEmail(account.id, normalized))) throw createError({ statusCode: 409, statusMessage: 'email_taken' })
  if (old !== normalized) {
    const lang = UI_LANGUAGES.includes(str(body.language, 10)) ? str(body.language, 10) : 'en'
    const undo = await issueAuthCode(db, { userId: account.id, purpose: 'email_undo', email: old, ttlMs: EMAIL_UNDO_DAYS * 86_400_000 })
    background(event, queueAccountMail({ stream: 'platform', to: old, rendered: emailChangeNoticeEmail(lang, `${platformOrigin()}/my/email-undo/${undo}`, normalized, EMAIL_UNDO_DAYS) }))
  }
  return await appAccountJson((await accountById(db, account.id))!)
})
