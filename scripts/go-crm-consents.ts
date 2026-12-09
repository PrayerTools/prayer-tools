// Sets News from Prayer.Tools and Gospel Ambition News in the staff org from
// the Gospel Ambition CRM, for every address prayer.tools holds: the staff
// org's contacts and account addresses. The CRM's state wins; addresses it
// doesn't know keep theirs. Opt-ins are recorded as WordPress campaign
// sign-ups and unsubscribes with the CRM as their source; neither is sent back
// to it. Dry run unless --apply.
//
//   DATABASE_URL=… APP_DATABASE_URL=… PT_GO_CRM_URL=… PT_GO_CRM_TOKEN=… PT_GO_CRM_SITE=… bun run scripts/go-crm-consents.ts [--apply]
import { createDb } from '@prayertools/shared/db/connect'
import { withOrg } from '@prayertools/shared/db/scope'
import { ensureSystemUser, normalizeEmail, setConsent, upsertContact } from '@prayertools/shared/crm'
import { accountByEmail, linkContactToAccount } from '@prayertools/shared/accounts'
import { GO_CRM_PURPOSE_LISTS, GO_CRM_SOURCE, goCrmConfig, sendGoCrm, statusRequest, type GoCrmStatus } from '@prayertools/shared/go-crm'
import { IMPORT_SOURCE } from './wp-import/subscribers'

const apply = process.argv.includes('--apply')
const cfg = goCrmConfig()
if (!process.env.DATABASE_URL || !process.env.APP_DATABASE_URL || !cfg) throw new Error('DATABASE_URL, APP_DATABASE_URL and PT_GO_CRM_URL, PT_GO_CRM_TOKEN, PT_GO_CRM_SITE are required')
const db = createDb(process.env.DATABASE_URL, { max: 2 })
// Contacts and consents are read and written as the app role, whose row-level
// security keeps every lookup inside the staff org; the shared CRM helpers
// find contacts by address alone.
const app = createDb(process.env.APP_DATABASE_URL, { max: 2 })
const BATCH = 500

const staff = await db.selectFrom('orgs').select('id').where('slug', '=', 'staff').executeTakeFirstOrThrow()
const staffChannels = await withOrg(app, staff.id, tx => tx.selectFrom('crm_channels').select('normalized_value').where('org_id', '=', staff.id).where('channel_type', '=', 'email').execute())
const accounts = await db.selectFrom('users').select('email').where('email', 'is not', null).where('verified', '=', true).execute()
const addresses = [...new Set([...staffChannels.map(c => c.normalized_value), ...accounts.map(a => normalizeEmail(a.email!).normalized)])].sort()
console.log(`${addresses.length} addresses`)

const statuses: GoCrmStatus[] = []
for (let i = 0; i < addresses.length; i += BATCH) {
  const res = await sendGoCrm(cfg, statusRequest(addresses.slice(i, i + BATCH)), new Date())
  if (!res.ok) throw new Error(`CRM answered ${res.status}: ${(await res.text()).slice(0, 300)}`)
  statuses.push(...((await res.json()) as { results: GoCrmStatus[] }).results)
}
console.log(`${statuses.length} known to the CRM`)

// Everyone on the CRM's news lists signed up through a WordPress prayer campaign's
// news box, so an opt-in is recorded as that; an unsubscribe happened in the CRM.
const grantCapture = { wording: { key: 'consent.platform_news' }, surface: 'go_crm_import', source: IMPORT_SOURCE }
const withdrawCapture = { wording: { label: GO_CRM_SOURCE }, surface: 'go_crm_import', source: GO_CRM_SOURCE }
const counts: Record<string, number> = {}
const count = (k: string) => { counts[k] = (counts[k] ?? 0) + 1 }
if (apply) await ensureSystemUser(db)

for (const status of statuses) {
  const { normalized, valid } = normalizeEmail(status.email)
  if (!valid) continue
  const wanted = Object.entries(GO_CRM_PURPOSE_LISTS).flatMap(([purpose, list]) => {
    const state = status.unsubscribed_from_all ? 'unsubscribed' : status.lists[list] ?? null
    return state ? [{ purpose, grant: state === 'subscribed' }] : []
  })
  if (!wanted.length) continue
  const account = wanted.some(w => w.grant) ? await accountByEmail(db, normalized) : null
  await withOrg(app, staff.id, async (tx) => {
    const found = await tx.selectFrom('crm_channels').select('id').where('org_id', '=', staff.id).where('channel_type', '=', 'email').where('normalized_value', '=', normalized).executeTakeFirst()
    // An address the staff org holds without a contact gets one before its consent.
    const linked = found ? await tx.selectFrom('crm_contact_channels').select('id').where('channel_id', '=', found.id).executeTakeFirst() : null
    let channel = linked ? found : undefined
    for (const w of wanted) {
      if (!channel && w.grant && apply) {
        const contact = await upsertContact(tx, { email: normalized, name: account?.display_name ?? null, source: IMPORT_SOURCE })
        if (account?.verified) await linkContactToAccount(tx, contact.contactId, account)
        channel = { id: contact.channelId }
      }
      if (!channel) {
        if (w.grant) count(`${w.purpose}: grant (new contact)`)
        continue
      }
      const current = await tx.selectFrom('crm_channel_consents').select('status').where('channel_id', '=', channel.id).where('purpose', '=', w.purpose).executeTakeFirst()
      if ((current?.status === 'opt_in') === w.grant) continue
      if (!w.grant && !current) continue
      if (apply) await setConsent(tx, channel.id, w.purpose, w.grant, w.grant ? grantCapture : withdrawCapture)
      count(`${w.purpose}: ${w.grant ? 'grant' : 'withdraw'}`)
    }
  })
}

console.log(apply ? 'Applied:' : 'Dry run, would apply:', counts)
await db.destroy()
await app.destroy()
