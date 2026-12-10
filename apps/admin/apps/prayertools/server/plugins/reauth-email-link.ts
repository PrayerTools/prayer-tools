// "Confirm it's you" for people without a password, who sign in on My prayer:
// an emailed sign-in link that comes back here through the admin hand-off,
// whose session then counts as a fresh sign-in.
import { db } from '#core/server/utils/database'
import { sendMail } from '#core/server/utils/mail'
import { consumeRateLimit } from '#core/server/utils/rate-limit'
import { registerReauthMethod } from '#core/server/utils/reauth-method-registry'
import { accountById } from '@prayertools/shared/accounts'
import { issueAuthCode, SIGN_IN_MINUTES } from '@prayertools/shared/auth-codes'
import { platformOrigin } from '@prayertools/shared/config'
import { PT_STREAMS } from '@prayertools/shared/email/mail'
import { myPrayerEmail } from '@prayertools/shared/email/templates'
import { ptAppDb } from '../utils/pt-context'

export default defineNitroPlugin(() => {
  registerReauthMethod({
    id: 'pt-email-link',
    label: 'Email me a sign-in link',
    icon: 'i-lucide-mail',
    available: async (userId) => {
      const row = await db.selectFrom('users').select(['email', 'password', 'is_admin']).where('id', '=', userId).executeTakeFirst()
      return !!row?.email && row.password === null && !row.is_admin
    },
    start: async (_event, { userId, redirect }) => {
      const account = await accountById(ptAppDb(db), userId)
      if (!account?.email) throw createError({ statusCode: 404, statusMessage: 'This account has no email address' })
      const rate = await consumeRateLimit('PT_REAUTH_EMAIL_LINK', 'user_id', userId, 15 * 60_000, 3)
      if (!rate.allowed) throw createError({ statusCode: 429, statusMessage: 'Too many links asked for. Try again in a few minutes.' })
      const code = await issueAuthCode(ptAppDb(db), {
        userId,
        purpose: 'sign_in',
        ttlMs: SIGN_IN_MINUTES * 60_000,
        returnTo: `/my/admin?to=${encodeURIComponent(redirect)}`
      })
      const mail = myPrayerEmail(account.language ?? 'en', `${platformOrigin()}/my/login/${code}`, 0, SIGN_IN_MINUTES)
      await sendMail({ stream: PT_STREAMS.confirmations.id, to: account.email, fromName: 'Prayer.Tools', fromLocal: 'my', subject: mail.subject, html: mail.html, text: mail.text })
      return { message: `We sent a link to ${account.email}. Open it to continue.` }
    }
  })
})
