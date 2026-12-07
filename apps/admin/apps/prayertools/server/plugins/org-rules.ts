// prayer.tools' rules for an org's address and name, which the tenancy routes
// apply when they create an org or change either, and the public directory
// kept in step with what those routes change.
import { registerOrgNameRule, registerOrgSlugRule } from '#core/server/utils/org-rules-registry'
import { db } from '#core/server/utils/database'
import { siteNameError } from '@prayertools/shared/site-names'
import { PT_STAFF_SLUG, ptSendingAddressTaken, ptSiteNameError, ptSlugError } from '../utils/pt-sites'

export default defineNitroPlugin((nitro) => {
  registerOrgSlugRule(async (slug, { orgId }) =>
    ptSlugError(slug) ?? (await ptSendingAddressTaken(slug, orgId) ? 'That address is already taken.' : null))

  registerOrgNameRule(async (name, { orgId }) => {
    // The staff org is the platform itself, so it alone may carry the platform's name.
    if (orgId && siteNameError(name) === 'platform') {
      const org = await db.selectFrom('orgs').select('slug').where('id', '=', orgId).executeTakeFirst()
      if (org?.slug === PT_STAFF_SLUG) return null
    }
    return ptSiteNameError(name)
  })

  nitro.hooks.hook('org.updated', async ({ orgId, name, slug }) => {
    await db.updateTable('pt_directory_entry').set({ name, slug }).where('org_id', '=', orgId).execute()
  })
})
