// Operators approve a directory listing, unlist a site, or hide it until its
// team updates it. The site stays reachable by its link either way.
import { db } from '#core/server/utils/database'
import { requireOperatorAdmin } from '#tenant/server'
import { withOrg } from '@prayertools/shared/db/scope'
import { hideDirectoryEntry, refreshDirectoryEntry } from '@prayertools/shared/directory'

export default defineEventHandler(async (event) => {
  const { userId } = await requireOperatorAdmin(event)
  const { status } = await ptBody<{ status?: string }>(event)
  if (status !== 'listed' && status !== 'unlisted' && status !== 'hidden') ptBadRequest('Status must be listed, unlisted or hidden.')
  const orgId = getRouterParam(event, 'orgId')!
  await withOrg(db as never, orgId, async (tx) => {
    if (status === 'hidden') return await hideDirectoryEntry(tx, orgId, userId)
    await tx.updateTable('pt_directory_entry').set({ status, reviewed_by: userId, reviewed_at: new Date(), updated_at: new Date() })
      .where('org_id', '=', orgId).execute()
    // An approved site shows on the Ramadan page at once, without waiting for the nightly refresh.
    if (status === 'listed') await refreshDirectoryEntry(tx, orgId)
  })
  return { ok: true }
})
