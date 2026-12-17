// The person changes their name, which every site's contact then shows. 403
// `provider`: an account that signs in with Google or Apple, or an
// operator's, isn't changed in the app.
import { accountById } from '@prayertools/shared/accounts'
import { useDb } from '../../../utils/db'
import { limit, readJson, str } from '../../../utils/request'
import { appAccountJson, requireEditableAccount } from '../../../utils/app-api'
import { syncAccountEverywhere } from '../../../utils/my'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-account', 20, 60_000)
  const { account } = await requireEditableAccount(event)
  const name = str((await readJson(event, 1024)).name, 200).trim()
  if (!name) throw createError({ statusCode: 400, statusMessage: 'name' })
  await useDb().updateTable('users').set({ display_name: name, updated: new Date() }).where('id', '=', account.id).execute()
  await syncAccountEverywhere(account.id)
  return await appAccountJson((await accountById(useDb(), account.id))!)
})
