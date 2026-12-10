// A one-time code the page's feedback widget exchanges with the admin app for
// a token, so feedback is sent as the person signed in here.
import { HANDOFF_SECONDS, issueAuthCode } from '@prayertools/shared/auth-codes'
import { useDb } from '../utils/db'
import { requireSessionUser } from '../utils/account-session'
import { limit } from '../utils/request'

export default defineEventHandler(async (event) => {
  limit(event, 'feedback', 30, 60_000)
  const userId = await requireSessionUser(event)
  return { code: await issueAuthCode(useDb(), { userId, purpose: 'feedback', ttlMs: HANDOFF_SECONDS * 1000 }) }
})
