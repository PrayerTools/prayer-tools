// A link that opens `path` on the site signed in as the team member, so the
// site's account menu offers the way back here. The site's sign-in keeps the
// time of this admin sign-in.
import { db } from '#core/server/utils/database'
import { requireAuth } from '#core/server/utils/auth'
import { HANDOFF_SECONDS, issueAuthCode, safeReturnPath } from '@prayertools/shared/auth-codes'
import { siteUrlFor } from '@prayertools/shared/site'

export default definePtHandler('pt.access', async (event, tx, ctx) => {
  const user = requireAuth(event)
  const { path } = await ptBody<{ path?: unknown }>(event)
  const origin = await siteUrlFor(ptTx(tx), ctx.orgId, ctx.orgSlug)
  const session = await db.selectFrom('sessions').select('authenticated_at').where('id', '=', user.sid).executeTakeFirst()
  if (!session) throw createError({ statusCode: 401, statusMessage: 'Authentication required' })
  const code = await issueAuthCode(ptTx(tx), {
    userId: user.userId,
    purpose: 'handoff',
    host: new URL(origin).host.toLowerCase(),
    ttlMs: HANDOFF_SECONDS * 1000,
    authenticatedAt: new Date(session.authenticated_at)
  })
  return { url: `${origin}/account/claim/${encodeURIComponent(code)}?return=${encodeURIComponent(safeReturnPath(path))}` }
})
