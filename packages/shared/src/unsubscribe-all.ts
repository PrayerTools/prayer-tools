// Stops every prayer reminder and email for an account across Prayer.Tools,
// for My prayer and the unsubscribe page. Nothing is deleted.
import { withOrg, withPerson, type Db, type Tx } from './db/scope'
import { sql } from 'kysely'
import { CHAMPION_TAG, PURPOSE_CHAMPION_UPDATES, setConsent, type ConsentCapture } from './crm'
import { pgArray } from './db/json'
import { setSubscriptionStatus } from './subscriptions'
import { setChampionSeries } from './email/series-enroll'

// Visits each site the account subscribes on, plus `newsOrgId` (the org that
// holds News from Prayer.Tools), one org per transaction. `remindersOnly`
// stops the subscriptions and leaves email consents as they are.
export async function unsubscribeEverywhere(db: Db, userId: string, opts: { newsOrgId?: string | null, capture: ConsentCapture, remindersOnly?: boolean }): Promise<void> {
  const subs = await withPerson(db, userId, tx => tx
    .selectFrom('pt_subscription')
    .select('org_id')
    .where('user_id', '=', userId)
    .where('anonymized_at', 'is', null)
    .execute())
  const orgIds = new Set(subs.map(s => s.org_id))
  if (opts.newsOrgId && !opts.remindersOnly) orgIds.add(opts.newsOrgId)
  for (const orgId of orgIds) await withOrg(db, orgId, tx => unsubscribeInSite(tx, userId, opts.capture, opts.remindersOnly))
}

// In the current org: the account's subscriptions become unsubscribed, every
// purpose granted on its contacts' addresses is withdrawn, and champion
// contacts are opted out of updates for champions.
export async function unsubscribeInSite(tx: Tx, userId: string, capture: ConsentCapture, remindersOnly = false): Promise<void> {
  const subs = await tx
    .selectFrom('pt_subscription')
    .select(['id', 'status', 'contact_id', 'platform_news_requested_at'])
    .where('user_id', '=', userId)
    .where('anonymized_at', 'is', null)
    .execute()
  for (const sub of subs) {
    if (sub.status !== 'unsubscribed') await setSubscriptionStatus(tx, sub.id, 'unsubscribed')
    if (sub.platform_news_requested_at && !remindersOnly) await tx.updateTable('pt_subscription').set({ platform_news_requested_at: null }).where('id', '=', sub.id).execute()
  }
  if (remindersOnly) return
  const contacts = await tx.selectFrom('records_entries').select('id').where('user_id', '=', userId).where('record_type', '=', 'contacts').execute()
  const contactIds = [...new Set([...contacts.map(c => c.id), ...subs.flatMap(s => s.contact_id ? [s.contact_id] : [])])]
  if (!contactIds.length) return
  const granted = await tx
    .selectFrom('crm_contact_channels as cc')
    .innerJoin('crm_channel_consents as c', 'c.channel_id', 'cc.channel_id')
    .select(['c.channel_id', 'c.purpose'])
    .distinct()
    .where('cc.record_id', 'in', contactIds)
    .where('c.status', '=', 'opt_in')
    .execute()
  for (const g of granted) await setConsent(tx, g.channel_id, g.purpose, false, capture)
  const champion = await sql<{ channel_id: string }>`
    SELECT DISTINCT cc.channel_id FROM records_field_entries t
    JOIN crm_contact_channels cc ON cc.record_id = t.record_id
    JOIN crm_channels ch ON ch.id = cc.channel_id
    WHERE t.record_id = ANY(${pgArray(contactIds, 'uuid')}) AND t.field_key = 'tags'
      AND t.normalized_value = ${CHAMPION_TAG} AND ch.channel_type = 'email'
  `.execute(tx)
  for (const c of champion.rows) await setConsent(tx, c.channel_id, PURPOSE_CHAMPION_UPDATES, false, capture)
  // A champion's email series, held in the staff org, stops too.
  if (champion.rows.length || await tx.selectFrom('pt_series_enrollment').select('id').where('user_id', '=', userId).where('contact_id', 'is not', null).executeTakeFirst()) {
    await setChampionSeries(tx, userId, null, false, capture)
  }
}
