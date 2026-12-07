// The Gospel Ambition CRM reports news list changes made there (its manage
// page, Brevo unsubscribes). Each one sets the matching consent on the staff
// org's channel for the address; addresses prayer.tools doesn't hold are ignored.
// Signed with PT_GO_CRM_WEBHOOK_SECRET; without it the route doesn't exist.
import { normalizeEmail, setConsent } from '@prayertools/shared/crm'
import { GO_CRM_PURPOSE_LISTS, GO_CRM_SOURCE, verifyGoCrmSignature } from '@prayertools/shared/go-crm'
import { withOrg } from '@prayertools/shared/db/scope'
import { db } from '#core/server/utils/database'
import { ptStaffOrgId } from '../../../../utils/pt-sites'

const lists = (v: unknown) => new Set(Array.isArray(v) ? v.filter((l): l is string => typeof l === 'string') : [])

export default defineEventHandler(async (event) => {
  const secret = process.env.PT_GO_CRM_WEBHOOK_SECRET ?? ''
  if (!secret) throw createError({ statusCode: 404 })
  const raw = (await readRawBody(event, 'utf8')) ?? ''
  const ok = verifyGoCrmSignature(secret, getRequestHeader(event, 'x-go-crm-timestamp'), getRequestHeader(event, 'x-go-crm-signature'), raw, new Date())
  if (!ok) throw createError({ statusCode: 401, statusMessage: 'Bad signature' })
  let body: Record<string, unknown>
  try {
    body = JSON.parse(raw)
  } catch {
    throw createError({ statusCode: 400, statusMessage: 'Bad JSON' })
  }
  const { normalized, valid } = normalizeEmail(String(body.email ?? ''))
  if (!valid) throw createError({ statusCode: 400, statusMessage: 'email' })
  const removed = lists(body.removed)
  const added = lists(body.added)
  if (body.unsubscribed_from_all === true) for (const l of Object.values(GO_CRM_PURPOSE_LISTS)) removed.add(l)

  const changed = await withOrg(db as never, await ptStaffOrgId(), async (tx) => {
    const channel = await tx.selectFrom('crm_channels').select('id').where('channel_type', '=', 'email').where('normalized_value', '=', normalized).executeTakeFirst()
    if (!channel) return null
    const capture = { wording: { label: GO_CRM_SOURCE }, surface: 'go_crm', source: GO_CRM_SOURCE }
    const done: string[] = []
    for (const [purpose, list] of Object.entries(GO_CRM_PURPOSE_LISTS)) {
      const grant = removed.has(list) ? false : added.has(list) ? true : null
      if (grant !== null && await setConsent(tx, channel.id, purpose, grant, capture)) done.push(`${purpose}:${grant ? 'grant' : 'revoke'}`)
    }
    return done
  })
  return { ok: true, known: changed !== null, changed: changed ?? [] }
})
