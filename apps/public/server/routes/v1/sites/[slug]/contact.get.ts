// The questions the champion added to the site's contact form.
import { withOrg } from '@prayertools/shared/db/scope'
import { useDb } from '../../../../utils/db'
import { SHORT_CACHE, setCache, str } from '../../../../utils/request'
import { apiSite } from '../../../../utils/app-api'
import { fieldViews } from '../../../../utils/views'

export default defineEventHandler(async (event) => {
  const site = await apiSite(getRouterParam(event, 'slug'))
  const asked = str(getQuery(event).language, 10)
  const fields = await withOrg(useDb(), site.orgId, async (tx) => {
    const row = await tx.selectFrom('pt_site').select(['languages', 'default_language', 'contact_form']).executeTakeFirstOrThrow()
    return fieldViews(row.contact_form.fields ?? [], row.languages.includes(asked) ? asked : row.default_language, row.default_language)
  })
  setCache(event, SHORT_CACHE)
  return { fields }
})
