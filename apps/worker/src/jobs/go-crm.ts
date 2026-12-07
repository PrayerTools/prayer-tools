// Sends a news opt-in or a champion to the Gospel Ambition CRM. Without the
// PT_GO_CRM_* env (development, tests) the job does nothing.
import { accountById } from '@prayertools/shared/accounts'
import { championRequest, goCrmConfig, newsRequest, sendGoCrm, type GoCrmJob, type GoCrmRequest } from '@prayertools/shared/go-crm'
import { subdomainUrl } from '@prayertools/shared/site'
import { JobError, type JobContext } from './registry'

export function goCrmJob(fetchImpl: typeof fetch = fetch) {
  return async (ctx: JobContext, payload: Record<string, unknown>) => {
    const cfg = goCrmConfig()
    if (!cfg) return { skipped: 'not_configured' }
    const job = payload as unknown as GoCrmJob
    let req: GoCrmRequest
    if (job.kind === 'news') {
      if (!job.email) throw new JobError('payload.email is required', false)
      req = newsRequest(job)
    } else if (job.kind === 'champion') {
      const account = await accountById(ctx.admin, job.userId)
      if (!account?.email) return { skipped: 'no_email' }
      const org = job.ramadan ? null : await ctx.admin.selectFrom('orgs').select('slug').where('id', '=', job.orgId).executeTakeFirst()
      req = championRequest(job, { email: account.email, name: account.display_name }, org ? subdomainUrl(org.slug) : null)
    } else {
      throw new JobError('payload.kind is unknown', false)
    }
    const res = await sendGoCrm(cfg, req, ctx.now(), fetchImpl)
    if (!res.ok) {
      const text = (await res.text().catch(() => '')).slice(0, 300)
      throw new JobError(`CRM answered ${res.status}: ${text}`, res.status >= 500 || res.status === 429)
    }
    return { status: res.status }
  }
}
