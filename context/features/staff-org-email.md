# Staff org email audiences

The staff org (`staff`) sends Prayer.Tools' own email through the marketing layer's generic host, configured in `ptOrgMarketingOptions` ([marketing-host.ts](../../packages/shared/src/marketing-host.ts)). It offers three audiences.

| Audience | Who | Purpose |
|---|---|---|
| News from Prayer.Tools | Staff-org contacts opted in to `platform_news` | Opt-in |
| Champions | Staff-org contacts tagged `champion`, opted in to `champion_updates` | Opt-in |
| Staff admins | The staff org's members with the `admin` role and a verified account address | `staff_updates`, opt-out |

Every audience also drops addresses that bounced or complained anywhere (suppressions), and only verified addresses are sent to.

## Champions

- Creating a site tags the creator as a champion in the staff org's CRM and records a `champion_updates` opt-in, unless the address already holds a choice: an earlier opt-out stays ([accounts.ts](../../packages/shared/src/accounts.ts), `tagChampion`).
- Champions turn the updates off and on from My prayer, or through the unsubscribe link.
- [scripts/wp-import/champions.ts](../../scripts/wp-import/champions.ts) tags every site admin and opts in tagged champions who have no choice on file. Dry run unless `--apply`; safe to run again.

## Staff admins

- Read from `memberships` when the audience is counted or sent, so it follows role changes ([decision](../decisions/2026-12-08-staff-admins-follow-membership.md)). The generic host's role audience creates a missing CRM email channel for each admin, since consent and unsubscribes are recorded per channel ([generic-host.ts](../../apps/admin/apps/marketing/lib/generic-host.ts), `roleMembers`).
- `staff_updates` is not registered with the CRM, so it is absent from the contact consent panel; an opt-out from the unsubscribe link shows only in the panel's history, under its key.

## Consent purposes in the CRM

The contact consent panel lists prayer.tools' purposes only: Updates from this site, News from Prayer.Tools, Gospel Ambition News, Updates for champions. The CRM layer's defaults `marketing` and `transactional` are unregistered in [register-pt.ts](../../apps/admin/apps/prayertools/server/plugins/register-pt.ts), since prayer.tools never sends under them ([decision](../decisions/2026-12-09-explicit-champion-opt-in.md)).
