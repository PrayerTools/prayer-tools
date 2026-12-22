// Joins the site in the app (or updates language / timezone / email). The
// subscription is the account's one on the site, shared with the web.
// `email: true` turns its emails on, for an account with a confirmed address:
// that address confirms the subscription, and the first time it does the
// welcome email goes out. `email: false` turns them off; the phone keeps
// reminding.
import { withOrg } from '@prayertools/shared/db/scope'
import { isValidTimezone } from '@prayertools/shared/dates'
import { accountById } from '@prayertools/shared/accounts'
import { recordActivity, refreshReminders } from '@prayertools/shared/subscriptions'
import { useDb } from '../../../../utils/db'
import { deliver, type PendingMail } from '../../../../utils/mail'
import { prepareWelcomeMail } from '../../../../utils/welcome'
import { readJson, str } from '../../../../utils/request'
import { apiSite, ensureAppSubscription, requireDevice, subscriptionJson } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  const device = await requireDevice(event)
  const site = await apiSite(getRouterParam(event, 'slug'))
  const body = await readJson(event, 4096)
  const tz = str(body.timezone, 64)
  if (tz && !isValidTimezone(tz)) throw createError({ statusCode: 400, statusMessage: 'timezone' })
  if ('email' in body && typeof body.email !== 'boolean') throw createError({ statusCode: 400, statusMessage: 'email' })
  if (body.email === true) {
    const account = await accountById(useDb(), device.userId)
    if (!account?.email || !account.verified) throw createError({ statusCode: 409, statusMessage: 'no_email' })
  }
  let welcome: PendingMail | null = null
  const out = await withOrg(useDb(), site.orgId, async (tx) => {
    const languages = (await tx.selectFrom('pt_site').select('languages').executeTakeFirstOrThrow()).languages
    const lang = str(body.language, 10)
    let sub = await ensureAppSubscription(tx, device.userId, { language: lang, timezone: tz || null, referral: str(body.referral, 20) || null })
    const patch: { language?: string, timezone?: string, email?: boolean, verified_at?: Date, updated_at: Date } = { updated_at: new Date() }
    if (lang && languages.includes(lang)) patch.language = lang
    if (tz) patch.timezone = tz
    const confirming = body.email === true && !sub.verified_at
    if (typeof body.email === 'boolean') patch.email = body.email
    if (confirming) {
      // The account's address names the person on the site (its contact).
      if (!sub.contact_id) throw createError({ statusCode: 409, statusMessage: 'no_email' })
      patch.verified_at = new Date()
    }
    sub = await tx.updateTable('pt_subscription').set(patch).where('id', '=', sub.id).returningAll().executeTakeFirstOrThrow()
    if (sub.status === 'unsubscribed' && body.resubscribe === true) {
      await tx.updateTable('pt_subscription').set({ status: 'active', unsubscribed_at: null, updated_at: new Date() }).where('id', '=', sub.id).execute()
    } else {
      await recordActivity(tx, sub.id)
    }
    await refreshReminders(tx, sub.id)
    const fresh = await tx.selectFrom('pt_subscription').selectAll().where('id', '=', sub.id).executeTakeFirstOrThrow()
    if (confirming) welcome = await prepareWelcomeMail(tx, site.orgId, fresh)
    return subscriptionJson(fresh)
  })
  await deliver(welcome)
  return out
})
