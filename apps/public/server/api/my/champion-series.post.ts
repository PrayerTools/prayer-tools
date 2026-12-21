// Turns the champion email series on or off for the signed-in champion.
import { accountById } from '@prayertools/shared/accounts'
import { isUiLanguage } from '@prayertools/shared/languages'
import { useDb } from '../../utils/db'
import { clientIp, limit, readJson, requestHost } from '../../utils/request'
import { requireSessionUser } from '../../utils/account-session'
import { setChampionSeriesFor } from '../../utils/staff'

export default defineEventHandler(async (event) => {
  limit(event, 'my', 60, 60_000)
  const userId = await requireSessionUser(event)
  const account = await accountById(useDb(), userId)
  if (!account) throw createError({ statusCode: 404, statusMessage: 'account' })
  const body = await readJson(event)
  const language = typeof body.language === 'string' && isUiLanguage(body.language) ? body.language : undefined
  const capture = { surface: 'my_prayer', source: requestHost(event), ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null, language }
  if (!await setChampionSeriesFor(userId, account.email, body.grant === true, capture)) throw createError({ statusCode: 404, statusMessage: 'not a champion' })
  return { ok: true }
})
