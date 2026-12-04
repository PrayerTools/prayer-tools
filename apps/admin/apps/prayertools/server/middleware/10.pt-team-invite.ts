// Emailed team invitations (`POST /api/o/<slug>/invite` with an address).
// Every address gets an invitation its owner accepts, whether or not it has an
// account, so a site can't add someone without their say or learn who has an
// account. The tenancy route would add an existing account at once.
import { sql } from 'kysely'
import { withOrgPermission } from '#tenant/server'
import { getRolePermissions, validateRoleNames } from '#core/server/utils/rbac'
import { createInvite, findPendingInvite } from '#core/server/utils/invites'
import { assertMailable } from '#core/server/utils/mail'
import { logEvent } from '#core/server/utils/activity-logger'
import { sendTemplateEmail } from '#email'
import { rateLimit } from '@prayertools/shared/rate-limit'

const INVITE_PATH = /^\/api\/o\/[^/]+\/invite\/?$/
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
const INVITES_PER_HOUR = 20

// The invitation email places these values in its HTML and its plain text, so
// they carry no markup.
const plain = (value: string) => value.replace(/[<>]/g, '')

export default defineEventHandler(async (event) => {
  if (event.method !== 'POST' || !INVITE_PATH.test(event.path.split('?')[0]!)) return
  const body = await readBody(event).catch(() => null) as { email?: unknown, display_name?: unknown, roles?: unknown, link?: unknown } | null
  // An invite link has no address; the tenancy route makes it.
  if (body?.link === true) return

  return await withOrgPermission(event, 'org.members.invite', async (tx, ctx) => {
    if (!rateLimit(`team-invite:${ctx.userId}`, INVITES_PER_HOUR, 3_600_000).ok) {
      throw createError({ statusCode: 429, statusMessage: 'Too many invitations. Try again later.' })
    }
    const email = typeof body?.email === 'string' ? body.email.trim().toLowerCase() : ''
    if (!EMAIL_RE.test(email) || email.length > 254) throw createError({ statusCode: 400, statusMessage: 'A valid email is required' })
    const displayName = typeof body?.display_name === 'string' ? plain(body.display_name).trim().slice(0, 80) : ''
    if (!Array.isArray(body?.roles) || body.roles.some(r => typeof r !== 'string')) {
      throw createError({ statusCode: 400, statusMessage: 'roles must be an array of strings' })
    }
    const roles = [...new Set(body.roles as string[])]
    const { valid, unknown } = await validateRoleNames(tx, roles)
    if (!valid) throw createError({ statusCode: 400, statusMessage: `Unknown role(s): ${unknown.join(', ')}` })
    const missing = [...await getRolePermissions(tx, roles, ctx.orgId)].filter(p => !ctx.perms.has(p))
    if (missing.length) {
      throw createError({ statusCode: 403, statusMessage: `Cannot assign roles granting permissions you don't hold: ${missing.join(', ')}` })
    }

    const member = await tx
      .selectFrom('memberships')
      .innerJoin('users', 'users.id', 'memberships.user_id')
      .select('memberships.id')
      .where('memberships.org_id', '=', ctx.orgId)
      .where(sql`lower(users.email)`, '=', email)
      .executeTakeFirst()
    if (member) throw createError({ statusCode: 409, statusMessage: 'User is already a member of this org' })
    if (await findPendingInvite(tx, email, ctx.orgId)) {
      throw createError({ statusCode: 409, statusMessage: 'An invitation is already pending for this email. Resend it from the pending invites list.' })
    }
    await assertMailable(email, 'invite')

    const invite = await createInvite(tx, { email, display_name: displayName || null, invitedBy: ctx.userId, orgs: [{ orgId: ctx.orgId, roles }] })
    const inviter = await tx.selectFrom('users').select(['display_name', 'email']).where('id', '=', ctx.userId).executeTakeFirst()
    try {
      await sendTemplateEmail({
        to: email,
        template: 'invite',
        data: {
          userName: displayName || undefined,
          inviterName: plain(inviter?.display_name || inviter?.email || 'Someone'),
          orgName: plain(ctx.orgName),
          inviteUrl: invite.url
        }
      })
    } catch (err) {
      console.error('Error sending invite email:', err)
    }
    logEvent({
      eventType: 'org_invite_sent',
      tableName: 'invites',
      recordId: invite.id,
      userId: ctx.userId,
      userAgent: getHeader(event, 'user-agent') || undefined,
      metadata: { orgId: ctx.orgId, email, roles }
    }, tx).catch(() => {})

    return { invite: { id: invite.id, kind: 'email', email, expires_at: invite.expiresAt }, status: 'pending' }
  })
})
