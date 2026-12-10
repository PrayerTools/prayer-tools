// Changes a site image's description or credit, or archives (`archived: true`)
// or restores it.
import { jsonb } from '@prayertools/shared/db/json'
import { parseText } from '@prayertools/shared/translatable'

export default definePtHandler('pt.images.manage', async (event, tx) => {
  const body = await ptBody<{ alt?: unknown, credit?: unknown, archived?: unknown }>(event)
  const changes: Record<string, unknown> = {}
  if (body.alt !== undefined) {
    const alt = body.alt === null ? null : parseText(body.alt)
    changes.alt = alt && Object.values(alt.values).some(v => v.trim()) ? jsonb(alt) : null
  }
  if (body.credit !== undefined) changes.credit = typeof body.credit === 'string' ? body.credit.trim().slice(0, 200) || null : null
  if (typeof body.archived === 'boolean') changes.archived_at = body.archived ? new Date() : null
  if (!Object.keys(changes).length) ptBadRequest('Nothing to change.')
  const image = await ptTx(tx).updateTable('pt_site_image').set(changes as never)
    .where('id', '=', getRouterParam(event, 'id')!).returningAll().executeTakeFirst()
  if (!image) ptNotFound('That image is not in this site\'s library.')
  return { image }
})
