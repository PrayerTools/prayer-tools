import { db } from '#core/server/utils/database'
import type { Kysely } from 'kysely'
import { requireMarketingHost, renderEmail, type MarketingDatabase } from '#marketing/server'
import { requireOperatorAdmin } from '#tenant/server'
import { withOrg } from '@prayertools/shared/db/scope'

// One site email as its recipients see it, in its source language with
// sample placeholder values, rendered inside the site's org.
export default defineEventHandler(async (event) => {
  await requireOperatorAdmin(event)
  const id = getRouterParam(event, 'id')
  if (!id || !/^[0-9a-f-]{36}$/i.test(id)) throw createError({ statusCode: 404, statusMessage: 'Email not found.' })
  const found = await (ptAdminDb() as unknown as Kysely<MarketingDatabase>).selectFrom('marketing_email').select(['org_id']).where('id', '=', id).executeTakeFirst()
  if (!found) throw createError({ statusCode: 404, statusMessage: 'Email not found.' })
  return await withOrg(db as never, found.org_id, async (orgTx) => {
    const tx = orgTx as unknown as Kysely<MarketingDatabase>
    const email = await tx.selectFrom('marketing_email').select(['versions', 'source_language']).where('id', '=', id).executeTakeFirstOrThrow()
    const rendered = await renderEmail(requireMarketingHost(), tx as never, found.org_id, email as never, email.source_language, null, { unsubscribeUrl: null, test: false })
    return { subject: rendered.subject, html: rendered.html }
  })
})
