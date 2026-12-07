// The Gospel Ambition CRM reports news list changes made there (its manage
// page, Brevo unsubscribes); see applyGoCrmReport. Signed with
// PT_GO_CRM_WEBHOOK_SECRET; without it the route doesn't exist.
import { applyGoCrmReport, parseGoCrmReport } from '@prayertools/shared/go-crm-report'
import { verifyGoCrmSignature } from '@prayertools/shared/go-crm'
import { withOrg } from '@prayertools/shared/db/scope'
import { db } from '#core/server/utils/database'
import { ptStaffOrgId } from '../../../../utils/pt-sites'

export default defineEventHandler(async (event) => {
  const secret = process.env.PT_GO_CRM_WEBHOOK_SECRET ?? ''
  if (!secret) throw createError({ statusCode: 404 })
  const raw = (await readRawBody(event, 'utf8')) ?? ''
  const timestamp = getRequestHeader(event, 'x-go-crm-timestamp')
  if (!verifyGoCrmSignature(secret, timestamp, getRequestHeader(event, 'x-go-crm-signature'), raw, new Date())) {
    throw createError({ statusCode: 401, statusMessage: 'Bad signature' })
  }
  let report
  try {
    report = parseGoCrmReport(JSON.parse(raw))
  } catch {
    report = null
  }
  if (!report) throw createError({ statusCode: 400, statusMessage: 'Bad report' })
  const changed = await withOrg(db as never, await ptStaffOrgId(), tx => applyGoCrmReport(tx, report, new Date(Number(timestamp) * 1000)))
  return { ok: true, known: changed !== null, changed: changed ?? [] }
})
