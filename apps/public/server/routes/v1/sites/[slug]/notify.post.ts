// "Notify me when this campaign runs again" from the app: the account hears by
// push. With `email: true`, which the app sends once it has told the person
// they also agree to the site's updates, a signed-in account's address is
// asked for too, as on the web, and hears by email as well. 409 `closed`: the
// campaign hasn't ended, or its next run is already open.
import { withOrg } from '@prayertools/shared/db/scope'
import { accountById } from '@prayertools/shared/accounts'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { NOTIFY_WORDING_KEY, requestNotifyAsAccount, requestNotifyInApp } from '@prayertools/shared/notify-requests'
import { ensureSystemUserOnce, useDb } from '../../../../utils/db'
import { clientIp, limit, readJson, str } from '../../../../utils/request'
import { apiSite, requireDevice } from '../../../../utils/app-api'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-notify', 20, 60_000)
  const device = await requireDevice(event)
  const site = await apiSite(getRouterParam(event, 'slug'))
  const body = await readJson(event, 1024)
  const wanted = str(body.campaign, 40)
  const account = body.email === true ? await accountById(useDb(), device.userId) : null
  await ensureSystemUserOnce()
  return await withOrg(useDb(), site.orgId, async (tx) => {
    const row = await tx.selectFrom('pt_site').select(['status', 'languages', 'default_language']).executeTakeFirstOrThrow()
    const campaign = (await loadCampaigns(tx)).find(c => c.id === wanted || c.slug === wanted)
    if (!campaign) throw createError({ statusCode: 404, statusMessage: 'campaign' })
    const asked = str(body.language, 10)
    const language = row.languages.includes(asked) ? asked : row.default_language
    const res = await requestNotifyInApp(tx, { site: row, campaign, userId: device.userId, language })
    if (res === 'closed') throw createError({ statusCode: 409, statusMessage: 'closed' })
    const email = !!(account?.verified && account.email)
    if (email) {
      await requestNotifyAsAccount(tx, {
        site: row,
        campaign,
        account: account!,
        language,
        consent: {
          wording: { key: NOTIFY_WORDING_KEY },
          surface: 'app_notify',
          source: 'app',
          language,
          ip: clientIp(event),
          userAgent: getRequestHeader(event, 'user-agent') ?? null
        }
      })
    }
    return { ok: true, already: res === 'already', email }
  })
})
