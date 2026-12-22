// Operators approve a directory listing or unlist a site. The site stays
// reachable by its link either way.
import { db } from '#core/server/utils/database'
import { requireOperatorAdmin } from '#tenant/server'
import { withOrg } from '@prayertools/shared/db/scope'
import { refreshDirectoryEntry } from '@prayertools/shared/directory'

export default defineEventHandler(async (event) => {
  const { userId } = await requireOperatorAdmin(event)
  const { status } = await ptBody<{ status?: string }>(event)
  if (status !== 'listed' && status !== 'unlisted') ptBadRequest('Status must be listed or unlisted.')
  const orgId = getRouterParam(event, 'orgId')!
  await withOrg(db as never, orgId, async (tx) => {
    await tx.updateTable('pt_directory_entry').set({ status, reviewed_by: userId, reviewed_at: new Date(), updated_at: new Date() })
      .where('org_id', '=', orgId).execute()
    // An approved site shows on the Ramadan page at once, without waiting for the nightly refresh.
    if (status === 'listed') await refreshDirectoryEntry(tx, orgId)
  })
  return { ok: true }
})
