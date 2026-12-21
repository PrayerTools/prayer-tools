// The staff org: Prayer.Tools' own org, which sends the champion series and
// holds platform consent. It has no pt_site, so it never resolves as a site.
import type { Db } from './db/scope'

export const STAFF_ORG_SLUG = 'staff'

// Its id, creating it on first use.
export async function ensureStaffOrg(db: Db): Promise<string> {
  await db
    .insertInto('orgs')
    .values({ slug: STAFF_ORG_SLUG, name: 'Prayer.Tools', created_at: new Date(), updated_at: new Date() })
    .onConflict(oc => oc.column('slug').doNothing())
    .execute()
  const row = await db.selectFrom('orgs').select('id').where('slug', '=', STAFF_ORG_SLUG).executeTakeFirstOrThrow()
  return row.id
}
