// Sends a check-in now: by email when email is on and confirmed, by push to
// the app (the worker delivers it).
import { enqueue } from '@prayertools/shared/jobs'

export default definePtHandler('pt.intercessors.write', async (event, tx, ctx) => {
  const id = getRouterParam(event, 'id')!
  const sub = await tx.selectFrom('pt_subscription').select(['id', 'status', 'verified_at', 'email', 'app_synced_at']).where('id', '=', id).executeTakeFirst()
  if (!sub) ptNotFound('Intercessor not found.')
  if (!((sub.email && sub.verified_at) || sub.app_synced_at) || sub.status === 'unsubscribed') ptBadRequest('Check-ins go to people who get emails or use the app, and haven\'t unsubscribed.')
  await enqueue(ptTx(tx), 'checkin_email', { subscriptionId: id, kind: 'manual' }, { orgId: ctx.orgId, referenceType: 'checkin', referenceId: id })
  return { ok: true }
})
