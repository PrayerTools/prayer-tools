// What the website's sign-up form asks besides the prayer times, for a
// signed-in account that follows the site in the app: the champion's own
// questions, and the consents ticked. A consent left unticked changes
// nothing. 409 `not_signed_in`: an anonymous phone has no contact to keep
// these on. 400 `required_field`: a required question without an answer.
import { withOrg } from '@prayertools/shared/db/scope'
import { accountById, linkContactToAccount } from '@prayertools/shared/accounts'
import { loadCampaigns } from '@prayertools/shared/campaigns'
import { PURPOSE_SITE_UPDATES, customPurpose, setConsent, upsertContact } from '@prayertools/shared/crm'
import type { TranslatableText } from '@prayertools/shared/db/schema'
import { textIn } from '@prayertools/shared/translatable'
import { parseAnswers, type FieldDef } from '../../../../lib/input'
import { ensureSystemUserOnce, useDb } from '../../../../utils/db'
import { background, clientIp, limit, readJson, str } from '../../../../utils/request'
import { apiSite, ensureAppSubscription, requireDevice } from '../../../../utils/app-api'
import { grantPlatformNews } from '../../../../utils/staff'

export default defineEventHandler(async (event) => {
  limit(event, 'v1-details', 20, 60_000)
  const device = await requireDevice(event)
  const site = await apiSite(getRouterParam(event, 'slug'))
  const body = await readJson(event, 16_384)
  const account = await accountById(useDb(), device.userId)
  if (!account?.email || !account.verified) throw createError({ statusCode: 409, statusMessage: 'not_signed_in' })
  const email = account.email
  const consents = (body.consents ?? {}) as { site_updates?: unknown, platform_news?: unknown, custom?: unknown }
  const wantedCustom = Array.isArray(consents.custom) ? consents.custom : []
  await ensureSystemUserOnce()
  const { campaign, capture } = await withOrg(useDb(), site.orgId, async (tx) => {
    const row = await tx.selectFrom('pt_site').select(['languages', 'default_language']).executeTakeFirstOrThrow()
    const asked = str(body.language, 10)
    const language = row.languages.includes(asked) ? asked : row.default_language
    const fields = await tx.selectFrom('pt_signup_field').select(['key', 'kind', 'required', 'options']).execute()
    const { answers, missing } = parseAnswers(fields.map(f => ({ ...f, options: f.options ?? [] }) as FieldDef), body.answers)
    if (missing.length) throw createError({ statusCode: 400, statusMessage: 'required_field' })
    await ensureAppSubscription(tx, device.userId, { language })
    const contact = await upsertContact(tx, { email, name: account.display_name, data: { ...answers, pt_language: language }, source: 'app signup' })
    await linkContactToAccount(tx, contact.contactId, account)
    const capture = { surface: 'app_signup', source: 'app', language, ip: clientIp(event), userAgent: getRequestHeader(event, 'user-agent') ?? null }
    if (consents.site_updates === true) await setConsent(tx, contact.channelId, PURPOSE_SITE_UPDATES, true, { ...capture, wording: { key: 'consent.site_updates' } })
    const options = await tx.selectFrom('pt_consent_option').select(['key', 'label']).where('active', '=', true).execute()
    for (const o of options.filter(o => wantedCustom.includes(o.key))) {
      await setConsent(tx, contact.channelId, customPurpose(o.key), true, { ...capture, wording: { label: textIn(o.label as TranslatableText, language, row.default_language) } })
    }
    const wanted = str(body.campaign, 200)
    return { campaign: (await loadCampaigns(tx)).find(c => c.id === wanted || c.slug === wanted) ?? null, capture }
  })
  if (consents.platform_news === true) background(event, grantPlatformNews(email, account.display_name, capture, campaign))
  return { ok: true }
})
