// MCP tools for site email: audiences, saved lists, templates, listing and
// reading emails, and saving drafts (for one site or several at once) and
// translations. Sending, scheduling and test sends stay in the admin, so a
// person reviews every email first.
// Registered by modules/marketing-mcp.ts only when the MCP layer is loaded.
//
// Email bodies use the host's `mcpContent` format when it has one, Tiptap
// JSON otherwise. Emails in the drag-and-drop builder can also hold layout
// blocks, `{ type: 'block', block, ...fields }`, described from each block's
// definition.
import { z } from 'zod'
import { sql } from 'kysely'
import { createError } from 'h3'
import { defineMcpTool, mcpError, mcpLog, type McpToolResult } from '#mcp-layer'
import { withOrgPermission } from '#tenant/server'
import { runInUserTransaction } from '#core/server/utils/personal-apps'
import { audienceCounts, savedListCounts } from '../lib/audiences'
import { blockProps, emailBlock, emailBlocks, registerEmailBlock } from '../lib/blocks'
import { builtinBlocks } from '../lib/blocks-builtin'
import { listConditions, listPurposes, LIST_KEY_PREFIX } from '../lib/lists'
import type { EmailVersions, TiptapDoc, TiptapNode } from '../lib/types'
import {
  marketingCreateDraft,
  marketingCreateParentDraft,
  marketingHost,
  marketingSendableSites,
  marketingTx,
  marketingUpdateDraft,
  marketingUpdateParentDraft
} from '../server/utils/marketing-api'

const APP = 'marketing'

for (const block of builtinBlocks) registerEmailBlock(block)

const orgInput = z.string().min(1).max(64).optional()
  .describe('Org slug from list_orgs. Defaults to the X-Active-Org header, else your only org.')

const languageCode = z.string().regex(/^[a-z]{2,3}(-[A-Za-z0-9]{2,8})?$/)

const versionInput = z.object({
  language: languageCode,
  subject: z.string().min(1).max(200),
  preheader: z.string().max(200).optional().describe('Preview text shown after the subject in inboxes.'),
  content: z.array(z.record(z.string(), z.unknown())).max(300).describe('The email body; see the tool description for the format.')
}).strict()

const listInput = z.object({
  purpose: z.string().max(80).describe('The consent purpose the list is emailed under, from email_list_lists.'),
  rules: z.record(z.string(), z.unknown()).describe('A group: {type: "group", match: "all" | "any", not?: true, rules: [conditions or groups]}; a condition is {type: "condition", key, params, not?: true}, with keys and params from email_list_lists.')
}).strict()

const draftFields = {
  source_language: languageCode.describe('The language the email is written in first; it needs a version.'),
  versions: z.array(versionInput).min(1).max(10).describe('One version per language. In the builder, a translation keeps the source version\'s blocks in the same order and changes only the words.'),
  audiences: z.array(z.string().max(80)).max(20).describe('Audience keys from email_list_audiences, and saved lists as list:<id> from email_list_lists.')
}

function result(text: string, structured: Record<string, unknown>): McpToolResult<Record<string, unknown>> {
  return { content: [{ type: 'text', text }], structuredContent: structured }
}

async function run(fn: () => Promise<McpToolResult<Record<string, unknown>>>): Promise<McpToolResult<Record<string, unknown>>> {
  try {
    return await fn()
  } catch (err) {
    return mcpError(err)
  }
}

function blockHelp(): string {
  const blocks = emailBlocks().map((def) => {
    const fields = Object.entries(def.fields).map(([key, f]) => {
      const kind = f.type === 'select' ? (f.options ?? []).map(o => o.value).join(' | ') : f.type === 'number' ? `number ${f.min ?? ''}-${f.max ?? ''}` : f.type === 'color' ? '#hex colour' : f.type === 'url' || f.type === 'image' ? 'https URL' : 'text'
      return `${key} (${kind})`
    })
    return `${def.type} (${def.label}): ${[...fields, ...(def.slot ? ['content (a list of blocks inside it)'] : [])].join(', ')}`
  })
  return `Emails in the drag-and-drop builder (email_get shows editor "builder"; new drafts follow the org) can also use layout blocks as {"type": "block", "block": <name>, ...fields}: ${blocks.join('; ')}.`
}

function formatHelp(): string {
  const host = marketingHost()
  const vars = host.variableList.map(v => `{${v.key}}`).join(', ')
  const format = host.mcpContent?.help ?? 'Content is Tiptap JSON: an array of the doc\'s top-level nodes.'
  return `${format} ${blockHelp()} Placeholders fill in per recipient: ${vars}.`
}

function hostToDoc(content: Record<string, unknown>[]): TiptapDoc {
  const host = marketingHost()
  if (!host.mcpContent) return { type: 'doc', content: content as unknown as TiptapDoc['content'] }
  try {
    return host.mcpContent.toDoc(content)
  } catch (err) {
    throw createError({ statusCode: 400, statusMessage: (err as Error).message || 'Invalid content.' })
  }
}

// The body as a document: layout blocks from their definitions, everything
// between them through the host's format.
function toDoc(content: Record<string, unknown>[], builder: boolean): TiptapDoc {
  const out: TiptapNode[] = []
  let run: Record<string, unknown>[] = []
  const flush = () => {
    if (run.length) out.push(...hostToDoc(run).content ?? [])
    run = []
  }
  for (const item of content) {
    if (item.type !== 'block') {
      run.push(item)
      continue
    }
    if (!builder) throw createError({ statusCode: 400, statusMessage: 'Layout blocks are for emails in the drag-and-drop builder; this email uses the template editor.' })
    const def = emailBlock(String(item.block ?? ''))
    if (!def) throw createError({ statusCode: 400, statusMessage: `Unknown layout block "${String(item.block)}". Blocks: ${emailBlocks().map(b => b.type).join(', ')}.` })
    flush()
    const node: TiptapNode = { type: def.type, attrs: blockProps(def, item, null) }
    if (def.slot) {
      const inner = toDoc(Array.isArray(item.content) ? item.content as Record<string, unknown>[] : [], true).content ?? []
      node.content = inner.length ? inner : [{ type: 'paragraph' }]
    }
    out.push(node)
  }
  flush()
  return { type: 'doc', content: out }
}

function hostFromDoc(doc: TiptapDoc): { content: unknown[], exact: boolean } {
  const host = marketingHost()
  if (!host.mcpContent) return { content: doc.content ?? [], exact: true }
  const { blocks, exact } = host.mcpContent.fromDoc(doc)
  return { content: blocks, exact }
}

function fromDoc(doc: TiptapDoc): { content: unknown[], exact: boolean } {
  const content: unknown[] = []
  let exact = true
  let run: TiptapNode[] = []
  const flush = () => {
    if (!run.length) return
    const r = hostFromDoc({ type: 'doc', content: run })
    content.push(...r.content)
    exact &&= r.exact
    run = []
  }
  for (const n of doc.content ?? []) {
    const def = emailBlock(n.type)
    if (!def) {
      run.push(n)
      continue
    }
    flush()
    const fields = Object.fromEntries(Object.keys(def.fields).filter(k => n.attrs?.[k] != null).map(k => [k, n.attrs![k]]))
    const inner = def.slot ? fromDoc({ type: 'doc', content: n.content ?? [] }) : null
    if (inner) exact &&= inner.exact
    content.push({ type: 'block', block: def.type, ...fields, ...(inner ? { content: inner.content } : {}) })
  }
  flush()
  return { content, exact }
}

function versionsBody(input: { source_language: string, versions: z.infer<typeof versionInput>[], audiences: string[] }, builder: boolean): Record<string, unknown> {
  const versions: EmailVersions = {}
  for (const v of input.versions) {
    versions[v.language] = { subject: v.subject, ...(v.preheader ? { preheader: v.preheader } : {}), content: toDoc(v.content, builder) }
  }
  if (!versions[input.source_language]) throw createError({ statusCode: 400, statusMessage: 'Include a version in the source language.' })
  return { source_language: input.source_language, versions, audiences: input.audiences }
}

function adminUrl(path: string): string {
  return `${String(useRuntimeConfig().public.siteUrl || '').replace(/\/$/, '')}${path}`
}

const listAudiencesTool = defineMcpTool({
  name: 'email_list_audiences',
  title: 'List Email Audiences',
  description: 'The audiences a site can email, each with how many people can receive it (opted in and not suppressed). Pass `selected` to also count people across several audiences once.',
  appId: APP,
  scope: 'marketing.access',
  readOnly: true,
  input: z.object({ org: orgInput, selected: z.array(z.string().max(80)).max(20).optional() }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.access', async (tx, tenant) => {
    const counts = await audienceCounts(marketingHost(), marketingTx(tx), tenant.orgId, input.selected ?? [])
    return result(`${counts.audiences.length} audience(s).`, counts)
  }))
})

const listEmailsTool = defineMcpTool({
  name: 'email_list',
  title: 'List Emails',
  description: 'A site\'s emails, newest first, with status, subject and delivery counts.',
  appId: APP,
  scope: 'marketing.access',
  readOnly: true,
  input: z.object({ org: orgInput, status: z.enum(['draft', 'scheduled', 'sending', 'paused', 'sent', 'cancelled', 'failed']).optional() }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.access', async (tx) => {
    let q = tx.selectFrom('marketing_email').select([
      'id', 'parent_id', 'status', 'audiences', 'source_language', 'scheduled_at', 'finished_at',
      'recipients', 'sent', 'skipped', 'failed', 'unsubscribes', 'created_at',
      sql<string>`versions -> source_language ->> 'subject'`.as('subject')
    ])
    if (input.status) q = q.where('status', '=', input.status)
    const emails = await q.orderBy('created_at', 'desc').limit(50).execute()
    return result(`${emails.length} email(s).`, { emails })
  }))
})

const getEmailTool = defineMcpTool({
  name: 'email_get',
  title: 'Get Email',
  description: 'One email with every language version (subject, preheader, body) and its audiences.',
  appId: APP,
  scope: 'marketing.access',
  readOnly: true,
  input: z.object({ org: orgInput, id: z.string().uuid() }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.access', async (tx, tenant) => {
    const email = await tx.selectFrom('marketing_email').selectAll().where('id', '=', input.id).executeTakeFirst()
    if (!email) throw createError({ statusCode: 404, statusMessage: 'Email not found.' })
    const versions = Object.entries(email.versions as EmailVersions).map(([language, v]) => ({ language, subject: v.subject, preheader: v.preheader ?? null, ...fromDoc(v.content) }))
    return result(`${email.status} email.`, {
      id: email.id,
      status: email.status,
      editor: email.editor === 'builder' ? 'builder' : 'template',
      sourceLanguage: email.source_language,
      audiences: email.audiences,
      lists: email.lists,
      versions,
      adminUrl: adminUrl(`/@${tenant.orgSlug}/marketing/${email.id}`)
    })
  }))
})

const saveDraftTool = defineMcpTool({
  name: 'email_save_draft',
  title: 'Save Email Draft',
  get description() {
    return `Save a site email as a draft: a new one, or (with id) replace an existing draft. Nothing is sent: the champion reviews, tests and sends it in the admin. ${formatHelp()}`
  },
  appId: APP,
  scope: 'marketing.send',
  input: z.object({
    org: orgInput,
    id: z.string().uuid().optional().describe('An existing draft to replace.'),
    ...draftFields,
    lists: z.array(listInput).max(10).optional().describe('Lists built for this email alone (see email_list_lists). Replaces the draft\'s own lists when given.')
  }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.send', async (tx, tenant) => {
    const host = marketingHost()
    const mtx = marketingTx(tx)
    const known = new Set((await host.listAudiences(mtx, tenant.orgId)).map(a => a.key))
    const saved = new Set((await tx.selectFrom('marketing_list').select('id').execute()).map(l => `${LIST_KEY_PREFIX}${l.id}`))
    const unknown = input.audiences.filter(a => !known.has(a) && !saved.has(a))
    if (unknown.length) throw createError({ statusCode: 400, statusMessage: `Unknown audiences: ${unknown.join(', ')}. Use keys from email_list_audiences and list:<id> from email_list_lists.` })
    const existing = input.id ? await tx.selectFrom('marketing_email').select('editor').where('id', '=', input.id).executeTakeFirst() : null
    if (input.id && !existing) throw createError({ statusCode: 404, statusMessage: 'Draft not found.' })
    const builder = existing ? existing.editor === 'builder' : (host.editorFor ? await host.editorFor(mtx, tenant.orgId) : 'builder') === 'builder'
    const body = { ...versionsBody(input, builder), ...(input.lists ? { lists: input.lists } : {}) }
    let id = input.id
    if (id) await marketingUpdateDraft(tx, tenant, id, body)
    else id = (await marketingCreateDraft(tx, tenant, body)).id
    await mcpLog(input.id ? 'UPDATE' : 'CREATE', 'marketing_email', id, ctx, { audiences: input.audiences }, tx)
    const url = adminUrl(`/@${tenant.orgSlug}/marketing/${id}`)
    return result(`Draft saved. Review and send it at ${url}`, { id, adminUrl: url })
  }))
})

const saveMultiDraftTool = defineMcpTool({
  name: 'email_save_multi_site_draft',
  title: 'Save Multi-Site Email Draft',
  get description() {
    return `Save one email to send from several of your sites as a draft (each person gets it once, from one site): a new one, or (with id) replace an existing draft. Nothing is sent: the champion reviews and sends it in the admin. ${formatHelp()}`
  },
  scope: 'marketing.send',
  input: z.object({
    id: z.string().uuid().optional().describe('An existing multi-site draft to replace.'),
    sites: z.array(z.string().min(1).max(64)).min(1).max(100).describe('Slugs of the sites to send from, from list_orgs.'),
    ...draftFields
  }).strict(),
  handler: (input, ctx) => run(async () => {
    const userId = ctx.auth.userId
    const sendable = await marketingSendableSites(userId)
    const missing = input.sites.filter(slug => !sendable.some(s => s.slug === slug))
    if (missing.length) throw createError({ statusCode: 403, statusMessage: `You can't send site email from: ${missing.join(', ')}.` })
    const body = { ...versionsBody(input, false), org_ids: input.sites.map(slug => sendable.find(s => s.slug === slug)!.id) }
    const host = marketingHost()
    const id = await runInUserTransaction(userId, { appId: host.personalAppId }, async (tx) => {
      const mtx = marketingTx(tx)
      if (input.id) {
        await marketingUpdateParentDraft(mtx, userId, input.id, body)
        return input.id
      }
      return (await marketingCreateParentDraft(mtx, userId, body)).id
    })
    await mcpLog(input.id ? 'UPDATE' : 'CREATE', 'marketing_parent', id, ctx, { sites: input.sites, audiences: input.audiences })
    const url = adminUrl(`/marketing/multi/${id}`)
    return result(`Draft saved. Review and send it at ${url}`, { id, adminUrl: url })
  })
})

const listTemplatesTool = defineMcpTool({
  name: 'email_list_templates',
  title: 'List Email Templates',
  get description() {
    return `Templates to start a site email from: the built-in ones and the team's, each with its versions in the email body format. Copy one into email_save_draft and change it. ${formatHelp()}`
  },
  appId: APP,
  scope: 'marketing.access',
  readOnly: true,
  input: z.object({ org: orgInput }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.access', async (tx, tenant) => {
    const host = marketingHost()
    const shape = (t: { name: string, versions: EmailVersions, source_language: string }) => ({
      name: t.name,
      sourceLanguage: t.source_language,
      versions: Object.entries(t.versions).map(([language, v]) => ({ language, subject: v.subject, preheader: v.preheader ?? null, ...fromDoc(v.content) }))
    })
    const builtin = host.builtinTemplates ? await host.builtinTemplates(marketingTx(tx), tenant.orgId) : []
    const team = await tx.selectFrom('marketing_template').select(['id', 'name', 'versions', 'source_language', 'editor']).orderBy('name').execute()
    return result(`${builtin.length} built-in and ${team.length} team template(s).`, {
      builtin: builtin.map(t => ({ key: t.key, description: t.description ?? null, ...shape(t) })),
      team: team.map(t => ({ id: t.id, editor: t.editor === 'builder' ? 'builder' : 'template', ...shape(t as never) }))
    })
  }))
})

const listListsTool = defineMcpTool({
  name: 'email_list_lists',
  title: 'List Email Lists',
  description: 'A site\'s saved lists (use them in a draft\'s audiences as list:<id>) with how many people each reaches now, and what lists can be built from: the conditions (key, wording, params) and the consent purposes. A list built for one email goes in email_save_draft\'s lists.',
  appId: APP,
  scope: 'marketing.access',
  readOnly: true,
  input: z.object({ org: orgInput }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.access', async (tx, tenant) => {
    const host = marketingHost()
    const mtx = marketingTx(tx)
    const lists = await savedListCounts(host, mtx, tenant.orgId)
    const conditions = (await listConditions(host, mtx, tenant.orgId)).map(({ key, label, params }) => ({ key, label, params }))
    return result(`${lists.length} saved list(s).`, { lists, conditions, purposes: await listPurposes(host, mtx, tenant.orgId) })
  }))
})

const saveTranslationTool = defineMcpTool({
  name: 'email_save_translation',
  title: 'Save Email Translation',
  get description() {
    return `Add or replace one language version of a draft. Read the source version with email_get and translate its words. For an email in the builder, keep exactly the same blocks in the same order (layout blocks with all their fields): only the words change. ${formatHelp()}`
  },
  appId: APP,
  scope: 'marketing.send',
  input: z.object({ org: orgInput, id: z.string().uuid(), ...versionInput.shape }).strict(),
  handler: (input, ctx) => run(() => withOrgPermission(ctx.event, { appId: APP, org: input.org }, 'marketing.send', async (tx, tenant) => {
    const email = await tx.selectFrom('marketing_email').select(['status', 'editor', 'versions', 'source_language', 'audiences']).where('id', '=', input.id).executeTakeFirst()
    if (!email) throw createError({ statusCode: 404, statusMessage: 'Draft not found.' })
    if (email.status !== 'draft') throw createError({ statusCode: 409, statusMessage: 'Only drafts can be changed.' })
    if (input.language === email.source_language) throw createError({ statusCode: 400, statusMessage: 'That is the source language; use email_save_draft to change it.' })
    const versions: EmailVersions = { ...email.versions as EmailVersions }
    versions[input.language] = { subject: input.subject, ...(input.preheader ? { preheader: input.preheader } : {}), content: toDoc(input.content, email.editor === 'builder') }
    await marketingUpdateDraft(tx, tenant, input.id, { versions, source_language: email.source_language, audiences: email.audiences })
    await mcpLog('UPDATE', 'marketing_email', input.id, ctx, { language: input.language }, tx)
    const url = adminUrl(`/@${tenant.orgSlug}/marketing/${input.id}`)
    return result(`The ${input.language} version is saved. Review it at ${url}`, { id: input.id, adminUrl: url })
  }))
})

export const marketingMcpTools = [
  listTemplatesTool,
  listListsTool,
  saveTranslationTool,
  listAudiencesTool,
  listEmailsTool,
  getEmailTool,
  saveDraftTool,
  saveMultiDraftTool
]
