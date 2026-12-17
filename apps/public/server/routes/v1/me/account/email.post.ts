// The person asks to change their address: a six-digit code goes to the new
// one, and nothing changes until it is typed in (`email/confirm.post.ts`).
// 403 `operator`: an operator's address changes only in the admin app.
// 403 `reauth`: the phone signed in too long ago to move the account, so it
// first proves the current address again with a code (`/v1/devices/me/email`).
// An address another account uses gets no code; the answer is the same.
import { normalizeEmail } from '@prayertools/shared/crm'
import { accountByEmail } from '@prayertools/shared/accounts'
import { APP_EMAIL_MINUTES, issueAppEmailCode } from '@prayertools/shared/auth-codes'
import { appEmailCodeEmail } from '@prayertools/shared/email/templates'
import { useDb } from '../../../../utils/db'
import { limit, readJson, str, tooMany } from '../../../../utils/request'
import { queueAccountMail } from '../../../../utils/mail'
import { UI_LANGUAGES } from '../../../../utils/site-data'
import { requireMovableAccount, requireRecentSignIn } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-account-email', 10, 3_600_000)
  const { device, account } = await requireMovableAccount(event)
  await requireRecentSignIn(device)
  const body = await readJson(event, 1024)
  const { normalized, valid } = normalizeEmail(str(body.email, 254))
  if (!valid) throw createError({ statusCode: 400, statusMessage: 'email' })
  if (!(await accountByEmail(useDb(), normalized))) {
    const { code, retryAfter } = await issueAppEmailCode(useDb(), account.id, normalized)
    if (code === null) throw tooMany(event, retryAfter, 'too_many_codes')
    const lang = UI_LANGUAGES.includes(str(body.language, 10)) ? str(body.language, 10) : 'en'
    await queueAccountMail({ stream: 'confirmations', to: normalized, rendered: appEmailCodeEmail(lang, code, APP_EMAIL_MINUTES) })
  }
  return { ok: true }
})
