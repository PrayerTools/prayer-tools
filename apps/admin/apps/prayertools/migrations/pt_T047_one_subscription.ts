// One subscription per person per site, shared by the web and the app.
// `delivery` ('email' | 'app') gives way to two independent facts:
// - `email`: whether the subscription's emails (reminders, welcome, check-ins,
//   series, thank-you) go out. Still needs `verified_at` to send.
// - `app_synced_at`: when the app first pulled the subscription. Push
//   notifications are the phone's own business (`pt_user_device.notifications`).
// An account that had both a web and an app subscription on a site keeps the
// web one (links in emails already sent name it), and the app one's prayer
// times, prayers and totals move into it. Unsubscribed on the web but active
// in the app, it stays active with email off.
import { type Kysely, sql } from 'kysely'

export async function up(db: Kysely<unknown>): Promise<void> {
  await sql`ALTER TABLE pt_subscription ADD COLUMN email boolean NOT NULL DEFAULT true, ADD COLUMN app_synced_at timestamptz`.execute(db)
  await sql`UPDATE pt_subscription SET email = false, app_synced_at = created_at WHERE delivery = 'app'`.execute(db)
  await sql`ALTER TABLE pt_user_device ADD COLUMN notifications boolean NOT NULL DEFAULT true`.execute(db)

  // Accounts with more than one subscription on a site: the web one stays
  // (the oldest when there are several), the rest join it.
  await sql`
    CREATE TEMP TABLE pt_sub_merge ON COMMIT DROP AS
    SELECT s.id AS drop_id, k.id AS keep_id
    FROM pt_subscription s
    JOIN LATERAL (
      SELECT k.id FROM pt_subscription k
      WHERE k.org_id = s.org_id AND k.user_id = s.user_id
      ORDER BY (k.delivery = 'email') DESC, k.created_at, k.id
      LIMIT 1
    ) k ON k.id <> s.id
    WHERE s.user_id IS NOT NULL
  `.execute(db)
  await sql`
    UPDATE pt_subscription k SET
      app_synced_at = least(k.app_synced_at, d.app_synced_at),
      last_activity_at = greatest(k.last_activity_at, d.last_activity_at),
      status = CASE WHEN d.status = 'active' THEN 'active' ELSE k.status END,
      -- Unsubscribed on the web but still praying in the app: active again,
      -- with email off, so no email starts again without being asked for.
      email = CASE WHEN d.status = 'active' AND k.status = 'unsubscribed' THEN false ELSE k.email END,
      unsubscribed_at = CASE WHEN d.status = 'active' THEN NULL ELSE k.unsubscribed_at END,
      unsubscribed_by = CASE WHEN d.status = 'active' THEN NULL ELSE k.unsubscribed_by END,
      inactive_at = CASE WHEN d.status = 'active' THEN NULL ELSE k.inactive_at END,
      completed_at = CASE WHEN d.status = 'active' THEN NULL ELSE k.completed_at END,
      updated_at = now()
    FROM (
      SELECT m.keep_id, min(s.app_synced_at) AS app_synced_at, max(s.last_activity_at) AS last_activity_at,
             CASE WHEN bool_or(s.status = 'active') THEN 'active' END AS status
      FROM pt_sub_merge m JOIN pt_subscription s ON s.id = m.drop_id
      GROUP BY m.keep_id
    ) d
    WHERE k.id = d.keep_id
  `.execute(db)
  await sql`UPDATE pt_commitment c SET subscription_id = m.keep_id FROM pt_sub_merge m WHERE c.subscription_id = m.drop_id`.execute(db)
  await sql`
    INSERT INTO pt_person_total (org_id, campaign_id, subscription_id, prayers, seconds, last_prayed_at)
    SELECT t.org_id, t.campaign_id, m.keep_id, sum(t.prayers), sum(t.seconds), max(t.last_prayed_at)
      FROM pt_person_total t JOIN pt_sub_merge m ON m.drop_id = t.subscription_id
     GROUP BY t.org_id, t.campaign_id, m.keep_id
    ON CONFLICT (campaign_id, subscription_id) DO UPDATE
      SET prayers = pt_person_total.prayers + EXCLUDED.prayers,
          seconds = pt_person_total.seconds + EXCLUDED.seconds,
          last_prayed_at = GREATEST(pt_person_total.last_prayed_at, EXCLUDED.last_prayed_at)
  `.execute(db)
  for (const table of ['pt_prayer_session', 'pt_checkin', 'pt_email_log', 'pt_signup_request', 'pt_legacy_key', 'pt_series_enrollment']) {
    await sql`UPDATE ${sql.table(table)} x SET subscription_id = m.keep_id FROM pt_sub_merge m WHERE x.subscription_id = m.drop_id`.execute(db)
  }
  await sql`
    UPDATE pt_subscription r SET referred_by = k.referral_code
      FROM pt_sub_merge m JOIN pt_subscription d ON d.id = m.drop_id JOIN pt_subscription k ON k.id = m.keep_id
     WHERE r.org_id = d.org_id AND r.referred_by = d.referral_code
  `.execute(db)
  // A contact on the dropped row passes to the kept one when it has none.
  await sql`
    CREATE TEMP TABLE pt_sub_contact ON COMMIT DROP AS
    SELECT DISTINCT ON (m.keep_id) m.keep_id, d.contact_id
      FROM pt_sub_merge m JOIN pt_subscription d ON d.id = m.drop_id JOIN pt_subscription k ON k.id = m.keep_id
     WHERE k.contact_id IS NULL AND d.contact_id IS NOT NULL
  `.execute(db)
  await sql`DELETE FROM pt_subscription WHERE id IN (SELECT drop_id FROM pt_sub_merge)`.execute(db)
  await sql`UPDATE pt_subscription k SET contact_id = c.contact_id FROM pt_sub_contact c WHERE k.id = c.keep_id`.execute(db)

  await sql`DROP INDEX pt_subscription_app_uniq`.execute(db)
  await sql`DROP INDEX pt_subscription_unverified_idx`.execute(db)
  await sql`DROP INDEX pt_subscription_status_activity_idx`.execute(db)
  await sql`ALTER TABLE pt_subscription DROP COLUMN delivery`.execute(db)
  await sql`CREATE UNIQUE INDEX pt_subscription_user_uniq ON pt_subscription (org_id, user_id) WHERE user_id IS NOT NULL`.execute(db)
  await sql`CREATE INDEX pt_subscription_unverified_idx ON pt_subscription (created_at) WHERE verified_at IS NULL AND email AND app_synced_at IS NULL`.execute(db)
  await sql`CREATE INDEX pt_subscription_status_activity_idx ON pt_subscription (status, last_activity_at)`.execute(db)
}

// Merged subscriptions stay merged.
export async function down(db: Kysely<unknown>): Promise<void> {
  await sql`DROP INDEX IF EXISTS pt_subscription_status_activity_idx`.execute(db)
  await sql`DROP INDEX IF EXISTS pt_subscription_unverified_idx`.execute(db)
  await sql`DROP INDEX IF EXISTS pt_subscription_user_uniq`.execute(db)
  await sql`ALTER TABLE pt_subscription ADD COLUMN delivery text NOT NULL DEFAULT 'email' CHECK (delivery IN ('email', 'app'))`.execute(db)
  await sql`UPDATE pt_subscription SET delivery = 'app' WHERE app_synced_at IS NOT NULL AND (NOT email OR verified_at IS NULL)`.execute(db)
  await sql`CREATE UNIQUE INDEX pt_subscription_app_uniq ON pt_subscription (org_id, user_id) WHERE delivery = 'app'`.execute(db)
  await sql`CREATE INDEX pt_subscription_unverified_idx ON pt_subscription (created_at) WHERE verified_at IS NULL AND delivery = 'email'`.execute(db)
  await sql`CREATE INDEX pt_subscription_status_activity_idx ON pt_subscription (status, delivery, last_activity_at)`.execute(db)
  await sql`ALTER TABLE pt_user_device DROP COLUMN notifications`.execute(db)
  await sql`ALTER TABLE pt_subscription DROP COLUMN email, DROP COLUMN app_synced_at`.execute(db)
}
