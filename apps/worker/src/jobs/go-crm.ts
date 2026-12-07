// Sends a news opt-in, a news list change or a champion to the Gospel Ambition CRM. Without the
// PT_GO_CRM_* env (development, tests) the job does nothing. People, sites and
// campaigns are looked up here, so a deleted one is skipped.
import { sql } from 'kysely'
import { championRequest, goCrmConfig, newsRequest, ramadanOf, sendGoCrm, subscribeRequest, unsubscribeRequest, type GoCrmJob, type GoCrmRequest } from '@prayertools/shared/go-crm'
import { subdomainUrl } from '@prayertools/shared/site'
import { JobError, type JobContext } from './registry'

async function campaignOf(ctx: JobContext, id: string | null) {
  if (!id) return null
  return await ctx.admin.selectFrom('pt_campaign').select(['name', 'template_key', 'start_date', 'end_date']).where('id', '=', id).executeTakeFirst() ?? null
}

// The site's champion: its first admin with an address.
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

async function buildRequest(ctx: JobContext, job: GoCrmJob): Promise<GoCrmRequest | string> {
  if (job.kind === 'news') {
    if (!job.contactId || !job.channelId) throw new JobError('payload.contactId and channelId are required', false)
    const contact = await ctx.admin.selectFrom('records_entries').select('name').where('id', '=', job.contactId).executeTakeFirst()
    if (!contact) return 'no_contact'
    const channel = await ctx.admin.selectFrom('crm_channels').select('value').where('id', '=', job.channelId).where('channel_type', '=', 'email').executeTakeFirst()
    if (!channel) return 'no_email'
    const campaign = await campaignOf(ctx, job.campaignId)
    return newsRequest({ email: channel.value, name: contact.name }, campaign ? { name: campaign.name, ramadan: ramadanOf(campaign) } : null)
  }
  if (job.kind === 'subscribe' || job.kind === 'unsubscribe') {
    if (!job.channelId || !job.lists?.length) throw new JobError('payload.channelId and lists are required', false)
    const channel = await ctx.admin.selectFrom('crm_channels').select('value').where('id', '=', job.channelId).where('channel_type', '=', 'email').executeTakeFirst()
    if (!channel) return 'no_email'
    if (job.kind === 'unsubscribe') return unsubscribeRequest(channel.value, job.lists)
    const contact = job.contactId ? await ctx.admin.selectFrom('records_entries').select('name').where('id', '=', job.contactId).executeTakeFirst() : null
    return subscribeRequest({ email: channel.value, name: contact?.name ?? null }, job.lists)
  }
  if (job.kind === 'champion') {
    if (!job.orgId) throw new JobError('payload.orgId is required', false)
    const org = await ctx.admin.selectFrom('orgs').select('slug').where('id', '=', job.orgId).executeTakeFirst()
    if (!org) return 'no_site'
    const owner = await ownerOf(ctx, job.orgId)
    if (!owner) return 'no_owner'
    const person = { email: owner.email, name: owner.display_name }
    if (!job.campaignId) return championRequest(person, subdomainUrl(org.slug), null)
    const campaign = await campaignOf(ctx, job.campaignId)
    const ramadan = campaign ? ramadanOf(campaign) : null
    if (!ramadan) return 'not_ramadan'
    return championRequest(person, null, ramadan)
  }
  throw new JobError('payload.kind is unknown', false)
}

export function goCrmJob(fetchImpl: typeof fetch = fetch) {
  return async (ctx: JobContext, payload: Record<string, unknown>) => {
    const cfg = goCrmConfig()
    if (!cfg) return { skipped: 'not_configured' }
    const req = await buildRequest(ctx, payload as unknown as GoCrmJob)
    if (typeof req === 'string') return { skipped: req }
    const res = await sendGoCrm(cfg, req, ctx.now(), fetchImpl)
    if (!res.ok) {
      const text = (await res.text().catch(() => '')).slice(0, 300)
      throw new JobError(`CRM answered ${res.status}: ${text}`, res.status >= 500 || res.status === 429)
    }
    return { status: res.status }
  }
}
