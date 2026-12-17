// Email sign-in in the app, step one: mails a six-digit code to the address.
// The answer is the same whether or not it has an account. 409
// `signed_in_elsewhere`: the phone is signed in with another address. 429
// `too_many_codes`: the address was sent its share of codes for now;
// `Retry-After` says for how long.
import { normalizeEmail } from '@prayertools/shared/crm'
import { emailSignInRefused } from '@prayertools/shared/app-sign-in'
import { APP_EMAIL_MINUTES, issueAppEmailCode } from '@prayertools/shared/auth-codes'
import { appEmailCodeEmail } from '@prayertools/shared/email/templates'
import { useDb } from '../../../../utils/db'
import { limit, readJson, str, tooMany } from '../../../../utils/request'
import { queueAccountMail } from '../../../../utils/mail'
import { UI_LANGUAGES } from '../../../../utils/site-data'
import { requireDevice } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-email', 5, 60_000)
  limit(event, 'v1-email-hour', 20, 3_600_000)
  const device = await requireDevice(event)
  const body = await readJson(event, 1024)
  const { normalized, valid } = normalizeEmail(str(body.email, 254))
  if (!valid) throw createError({ statusCode: 400, statusMessage: 'email' })
  const db = useDb()
  if (await emailSignInRefused(db, device.userId, normalized)) throw createError({ statusCode: 409, statusMessage: 'signed_in_elsewhere' })
  const { code, retryAfter } = await issueAppEmailCode(db, device.userId, normalized)
  if (code === null) throw tooMany(event, retryAfter, 'too_many_codes')
  const lang = UI_LANGUAGES.includes(str(body.language, 10)) ? str(body.language, 10) : 'en'
  await queueAccountMail({ stream: 'confirmations', to: normalized, rendered: appEmailCodeEmail(lang, code, APP_EMAIL_MINUTES) })
  return { ok: true }
})
