// The feedback widget on a prayer.tools site trades the one-time code the
// public server gave its page for a widget token on the platform's feedback
// board, signed in as the person signed in on that site. Called cross-origin
// without cookies: the code is the only credential.
import { db } from '#core/server/utils/database'
import { platformConfig } from '@prayertools/shared/config'
import { takeAuthCode } from '@prayertools/shared/auth-codes'

export default defineEventHandler(async (event) => {
  if (handleCors(event, { origin: '*', methods: ['POST', 'OPTIONS'], allowHeaders: ['Content-Type'], maxAge: '600' })) return
  if (event.method !== 'POST') throw createError({ statusCode: 405, statusMessage: 'Method not allowed' })
  const projectId = platformConfig().feedback.projectId
  if (!projectId) throw createError({ statusCode: 404, statusMessage: 'No feedback board' })
  const body = await readBody(event).catch(() => null)
  const row = await takeAuthCode(ptAppDb(db), typeof body?.code === 'string' ? body.code : '', 'feedback')
  if (!row) throw createError({ statusCode: 400, statusMessage: 'Invalid or expired code' })
  const user = await db.selectFrom('users').select(['id', 'email', 'display_name']).where('id', '=', row.user_id).executeTakeFirst()
  if (!user) throw createError({ statusCode: 400, statusMessage: 'Invalid or expired code' })
  return { token: signWidgetToken({ userId: user.id, email: user.email, display_name: user.display_name }, projectId) }
})
