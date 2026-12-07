// Turns News from Prayer.Tools or Gospel Ambition News on or off for the signed-in person.
import { accountById } from '@prayertools/shared/accounts'
import { isUiLanguage } from '@prayertools/shared/languages'
import { useDb } from '../../utils/db'
import { clientIp, limit, readJson, requestHost } from '../../utils/request'
import { requireSessionUser } from '../../utils/account-session'
import { NEWS_PURPOSES, setNews, type NewsPurpose } from '../../utils/staff'

export default defineEventHandler(async (event) => {
  limit(event, 'my', 60, 60_000)
  const userId = await requireSessionUser(event)
  const account = await accountById(useDb(), userId)
  if (!account?.email) throw createError({ statusCode: 400, statusMessage: 'email' })
  const body = await readJson(event)
  const language = typeof body.language === 'string' && isUiLanguage(body.language) ? body.language : undefined
  const capture = { surface: 'my_prayer', source: requestHost(event), ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null, language }
  const purpose = (body.purpose ?? 'platform_news') as NewsPurpose
  if (!NEWS_PURPOSES.includes(purpose)) throw createError({ statusCode: 400, statusMessage: 'purpose' })
  await setNews({ ...account, email: account.email }, purpose, body.grant === true, capture)
  return { ok: true }
})
