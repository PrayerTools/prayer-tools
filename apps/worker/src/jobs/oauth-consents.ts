// Revokes an account's connected-app consents on every site once its admin
// access was reset. The request that reset it could reach only its own site's.
import { revokeOAuthConsents } from '@prayertools/shared/accounts'
import { JobError, requireString, type JobContext } from './registry'

export async function revokeOAuthConsentsJob(ctx: JobContext, payload: Record<string, unknown>) {
  const userId = requireString(payload, 'userId')
  const before = new Date(requireString(payload, 'before'))
  if (Number.isNaN(before.getTime())) throw new JobError('payload.before is not a date', false)
  return { revoked: await revokeOAuthConsents(ctx.admin, ctx.app, userId, before) }
}
