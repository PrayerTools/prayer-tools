// The person changes their name, which every site's contact then shows, or
// the language Prayer.Tools writes to them in.
import { isLanguage } from '@prayertools/shared/languages'
import { useDb } from '../../utils/db'
import { readJson, str } from '../../utils/request'
import { syncAccountEverywhere } from '../../utils/my'
import { requireSessionUser } from '../../utils/account-session'

export default defineEventHandler(async (event) => {
  const userId = await requireSessionUser(event)
  const body = await readJson(event)
  if (body.language !== undefined) {
    if (!isLanguage(body.language)) throw createError({ statusCode: 400, statusMessage: 'language' })
    await useDb().updateTable('users').set({ language: body.language, updated: new Date() }).where('id', '=', userId).execute()
    return { ok: true }
  }
  const name = str(body.name, 200).trim()
  if (!name) throw createError({ statusCode: 400, statusMessage: 'name' })
  await useDb().updateTable('users').set({ display_name: name, updated: new Date() }).where('id', '=', userId).execute()
  await syncAccountEverywhere(userId)
  return { ok: true }
})
