// Sends a news opt-in, a news list change or a champion to the Gospel Ambition
// CRM. Without the PT_GO_CRM_* env the job does nothing in development and
// tests, and waits in production until it is set.
// People, sites and campaigns are looked up here, each site's data inside that
// site's org, so a deleted one is skipped.
import { sql } from 'kysely'
import { withOrg } from '@prayertools/shared/db/scope'
import { normalizeEmail, PURPOSE_CHAMPION_UPDATES } from '@prayertools/shared/crm'
import { championRequest, goCrmConfig, newsRequest, ramadanOf, sendGoCrm, subscribeRequest, unsubscribeRequest, type GoCrmJob, type GoCrmRequest } from '@prayertools/shared/go-crm'
import { subdomainUrl } from '@prayertools/shared/site'
import { JobDeferred, JobError, type JobContext } from './registry'

async function campaignOf(ctx: JobContext, id: string | null, orgId: string | null) {
  if (!id || !orgId) return null
  return await withOrg(ctx.app, orgId, tx => tx.selectFrom('pt_campaign').select(['name', 'template_key', 'start_date', 'end_date']).where('id', '=', id).executeTakeFirst()) ?? null
}

// An email address in the job's org, and the name of its contact.
async function addressOf(ctx: JobContext, channelId: string, contactId: string | null) {
  const orgId = ctx.job.org_id
  if (!orgId) throw new JobError('the job has no org', false)
  return await withOrg(ctx.app, orgId, async (tx) => {
    const channel = await tx.selectFrom('crm_channels').select('value').where('id', '=', channelId).where('channel_type', '=', 'email').executeTakeFirst()
    const contact = contactId ? await tx.selectFrom('records_entries').select('name').where('id', '=', contactId).executeTakeFirst() : null
    return { email: channel?.value ?? null, contact }
  })
}

// The site's owner: its first admin with an address.
async function ownerOf(ctx: JobContext, orgId: string) {
  return await ctx.admin
    .selectFrom('memberships as m')
    .innerJoin('users as u', 'u.id', 'm.user_id')
    .select(['u.email', 'u.display_name'])
    .where('m.org_id', '=', orgId)
    .where(sql<boolean>`m.roles && ARRAY['admin', 'owner']::text[]`)
    .where('u.email', 'is not', null)
    .orderBy('m.created_at', 'asc')
    .$narrowType<{ email: string }>()
    .executeTakeFirst()
}

// A campaign's creator, when they are a member of its site; an operator who
// built it for the site isn't a champion.
async function memberOf(ctx: JobContext, orgId: string, userId: string) {
  return await ctx.admin
    .selectFrom('memberships as m')
    .innerJoin('users as u', 'u.id', 'm.user_id')
    .select(['u.email', 'u.display_name'])
    .where('m.org_id', '=', orgId)
    .where('m.user_id', '=', userId)
    .where('u.email', 'is not', null)
    .$narrowType<{ email: string }>()
    .executeTakeFirst()
}

// Addresses that opted out of updates for champions in the staff org.
async function championOptOuts(ctx: JobContext, emails: string[]): Promise<Set<string>> {
  const staff = await ctx.admin.selectFrom('orgs').select('id').where('slug', '=', 'staff').executeTakeFirst()
  if (!staff || !emails.length) return new Set()
  const rows = await withOrg(ctx.app, staff.id, tx => tx
    .selectFrom('crm_channel_consents as k')
    .innerJoin('crm_channels as ch', 'ch.id', 'k.channel_id')
    .select('ch.normalized_value')
    .where('k.purpose', '=', PURPOSE_CHAMPION_UPDATES)
    .where('k.status', '=', 'opt_out')
    .where('ch.normalized_value', 'in', emails)
    .execute())
  return new Set(rows.map(r => r.normalized_value))
}

async function buildRequests(ctx: JobContext, job: GoCrmJob): Promise<GoCrmRequest[] | string> {
  if (job.kind === 'news') {
    if (!job.contactId || !job.channelId) throw new JobError('payload.contactId and channelId are required', false)
    const { email, contact } = await addressOf(ctx, job.channelId, job.contactId)
    if (!contact) return 'no_contact'
    if (!email) return 'no_email'
    const campaign = await campaignOf(ctx, job.campaignId, job.campaignOrgId)
    return [newsRequest({ email, name: contact.name }, campaign ? { name: campaign.name, ramadan: ramadanOf(campaign) } : null)]
  }
  if (job.kind === 'subscribe' || job.kind === 'unsubscribe') {
    if (!job.channelId || !job.lists?.length) throw new JobError('payload.channelId and lists are required', false)
    if (job.kind === 'unsubscribe' && job.email) return [unsubscribeRequest(job.email, job.lists)]
    const { email, contact } = await addressOf(ctx, job.channelId, job.contactId)
    if (!email) return 'no_email'
    if (job.kind === 'unsubscribe') return [unsubscribeRequest(email, job.lists)]
    return [subscribeRequest({ email, name: contact?.name ?? null }, job.lists)]
  }
  if (job.kind === 'champion') {
    if (!job.orgId) throw new JobError('payload.orgId is required', false)
    const org = await ctx.admin.selectFrom('orgs').select('slug').where('id', '=', job.orgId).executeTakeFirst()
    if (!org) return 'no_site'
    const owner = await ownerOf(ctx, job.orgId)
    const campaign = job.campaignId ? await campaignOf(ctx, job.campaignId, job.orgId) : null
    const ramadan = campaign ? ramadanOf(campaign) : null
    if (job.campaignId && !ramadan) return 'not_ramadan'
    const creator = job.campaignId && job.creatorId ? await memberOf(ctx, job.orgId, job.creatorId) : null
    const people = new Map([owner, creator].flatMap(p => p ? [[normalizeEmail(p.email).normalized, p] as const] : []))
    if (!people.size) return 'no_owner'
    // A champion who turned off updates for champions isn't sent.
    const optedOut = await championOptOuts(ctx, [...people.keys()])
    const sent = [...people].filter(([email]) => !optedOut.has(email)).map(([, p]) => p)
    if (!sent.length) return 'opted_out'
    return sent.map(p => championRequest({ email: p.email, name: p.display_name }, job.campaignId ? null : subdomainUrl(org.slug), ramadan))
  }
  throw new JobError('payload.kind is unknown', false)
}

async function send(ctx: JobContext, job: GoCrmJob, fetchImpl: typeof fetch) {
  const cfg = goCrmConfig()
  if (!cfg) {
    if (process.env.NODE_ENV === 'production') throw new JobDeferred(3_600_000)
    return { skipped: 'not_configured' }
  }
  const reqs = await buildRequests(ctx, job)
  if (typeof reqs === 'string') return { skipped: reqs }
  let status = 0
  for (const req of reqs) {
    const res = await sendGoCrm(cfg, req, ctx.now(), fetchImpl)
    if (!res.ok) {
      const text = (await res.text().catch(() => '')).slice(0, 300)
      throw new JobError(`CRM answered ${res.status}: ${text}`, res.status >= 500 || res.status === 429)
    }
    status = res.status
  }
  return { status, sent: reqs.length }
}

export function goCrmJob(fetchImpl: typeof fetch = fetch) {
  return async (ctx: JobContext, payload: Record<string, unknown>) => {
    const job = payload as unknown as GoCrmJob
    // An unsubscribe's address stays only while the job may still run again.
    const forget = async () => {
      if ('email' in job && job.email) await ctx.admin.updateTable('pt_job').set({ payload: sql`payload - 'email'` }).where('id', '=', ctx.job.id).execute()
    }
    try {
      const result = await send(ctx, job, fetchImpl)
      await forget()
      return result
    } catch (err) {
      if (err instanceof JobDeferred) throw err
      const retryable = !(err instanceof JobError) || err.retryable
      if (!retryable || ctx.job.attempts >= ctx.job.max_attempts) await forget()
      throw err
    }
  }
}
