// prayer.tools' implementation of the marketing layer's host contract
// (`MarketingHost` in apps/admin/apps/marketing/lib/types.ts): audiences from
// campaigns and consent options, site branding and sender, the mail kernel's
// suppressions, consent through the CRM helpers, and the marketing mail stream. The admin
// app registers it at boot; the worker passes it to `processMarketing`.
import { sql } from 'kysely'
import { platformConfig } from './config'
import { CHAMPION_TAG, customPurpose, OPT_OUT_PURPOSES, PURPOSE_CHAMPION_UPDATES, PURPOSE_GO_NEWS, PURPOSE_PLATFORM_NEWS, PURPOSE_SITE_UPDATES, PURPOSE_STAFF_UPDATES, setConsent } from './crm'
import type { PtCampaignTable, TiptapDoc } from './db/schema'
import type { Tx } from './db/scope'
import { suppressedAmong } from './email/suppression'
import { layout, loadOrgMailContext, loadSiteMailContext, type SiteMailContext } from './email/templates'
import { failure, PT_STREAMS, sendPtMail } from './email/mail'
import { emailT } from './i18n/email'
import { getLanguage, languageFlag, UI_LANGUAGES } from './languages'
import { toIsoDate } from './dates'
import { campaignStatus, pickCurrentCampaign } from './setup'
import { loadCampaigns } from './campaigns'
import { countedRequests } from './notify-requests'
import { enqueue } from './jobs'
import { siteConditions, siteContactMembers, staffConditions } from './marketing-conditions'
import { SITE_TEMPLATES, STAFF_TEMPLATES } from './marketing-templates'
import { clickUrl } from './marketing-clicks'
import { PT_LIBRARY_APP } from './site'
import { tiptapToHtml, tiptapToText } from './tiptap'
import { blocksToDoc, BLOCKS_FORMAT_HELP, docToBlocks, type ContentBlock } from './content-blocks'
import { textIn } from './translatable'
import type { Selectable } from 'kysely'

type Campaign = Selectable<PtCampaignTable>

interface Member {
  contactId: string | null
  channelId: string
  address: string
  language: string
  joinedAt: Date
  firstName: string | null
}

interface Recipient {
  firstName?: string | null
}

const REASON: Record<string, string> = {
  en: 'You are receiving this because you agreed to receive emails from {site}.',
  es: 'Recibes este correo porque aceptaste recibir correos de {site}.',
  fr: 'Vous recevez ce message parce que vous avez accepté de recevoir des e-mails de {site}.',
  pt: 'Você está recebendo isto porque aceitou receber e-mails de {site}.',
  ar: 'تصلك هذه الرسالة لأنك وافقت على تلقي رسائل من {site}.'
}

const REASON_CHAMPION: Record<string, string> = {
  en: 'You are receiving this because you created a campaign.',
  es: 'Recibes este correo porque creaste una campaña.',
  fr: 'Vous recevez ce message parce que vous avez créé une campagne.',
  pt: 'Você está recebendo isto porque criou uma campanha.',
  ar: 'تصلك هذه الرسالة لأنك أنشأت حملة.'
}

// What each list is called on the unsubscribe page, after "will no longer get".
async function listNameFor(tx: Tx, orgId: string, purpose: string): Promise<string | null> {
  if (purpose === PURPOSE_CHAMPION_UPDATES) return 'updates for campaign leaders'
  if (purpose === PURPOSE_PLATFORM_NEWS) return 'News from Prayer.Tools'
  if (purpose === PURPOSE_STAFF_UPDATES) return 'updates for staff admins'
  if (purpose === PURPOSE_GO_NEWS) return 'Gospel Ambition News'
  const org = await tx.selectFrom('orgs').select('name').where('id', '=', orgId).executeTakeFirst()
  if (!org) return null
  if (purpose === PURPOSE_SITE_UPDATES) return `news and updates from ${org.name}`
  if (purpose.startsWith('custom:')) {
    const option = await tx.selectFrom('pt_consent_option').select('label').where('org_id', '=', orgId).where('key', '=', purpose.slice('custom:'.length)).executeTakeFirst()
    const label = option ? textIn(option.label, 'en').trim() : ''
    return label ? `emails from ${org.name} you agreed to with “${label}”` : null
  }
  return null
}

// `{first_name}` when the person gave no name.
const FRIEND: Record<string, string> = { en: 'friend', es: 'amigo', fr: 'ami', pt: 'amigo', ar: 'صديقي' }

export const MARKETING_AUDIENCES = {
  consented: 'consented_updates'
} as const

// One campaign's people, by campaign id: `campaign:<uuid>`.
export const CAMPAIGN_AUDIENCE_PREFIX = 'campaign:'

// People waiting to hear that a campaign runs again: `waiting:<uuid>`.
export const WAITING_AUDIENCE_PREFIX = 'waiting:'

interface SiteInfo {
  mail: SiteMailContext
  languages: string[]
  defaultLanguage: string
  campaigns: Campaign[]
  current: Campaign | null
  lastEnded: Campaign | null
}

// Per-transaction memo: a send renders many recipients of one site in one
// transaction, and the site's context is the same for all of them.
const memo = new WeakMap<object, Map<string, Promise<unknown>>>()
function once<T>(tx: object, key: string, fn: () => Promise<T>): Promise<T> {
  let m = memo.get(tx)
  if (!m) memo.set(tx, (m = new Map()))
  if (!m.has(key)) m.set(key, fn())
  return m.get(key) as Promise<T>
}

function siteInfo(tx: Tx, orgId: string): Promise<SiteInfo> {
  return once(tx, `site:${orgId}`, async () => {
    const mail = await loadSiteMailContext(tx, orgId)
    const site = await tx.selectFrom('pt_site').select(['languages', 'default_language']).where('org_id', '=', orgId).executeTakeFirstOrThrow()
    const campaigns = await loadCampaigns(tx, { orgId })
    const now = new Date()
    const ended = campaigns.filter(c => campaignStatus(c, now) === 'ended')
    return {
      mail,
      languages: site.languages,
      defaultLanguage: site.default_language,
      campaigns,
      current: pickCurrentCampaign(campaigns, now)?.campaign ?? null,
      lastEnded: pickCurrentCampaign(ended, now)?.campaign ?? null
    }
  })
}

function firstNameOf(name: string | null | undefined, address: string): string | null {
  const n = (name ?? '').trim()
  if (!n || n === address.split('@')[0] || n === 'Anonymized') return null
  return n.split(/\s+/)[0]!.slice(0, 60)
}

function members(tx: Tx, orgId: string) {
  return tx
    .selectFrom('pt_subscription as s')
    .innerJoin('records_entries as r', 'r.id', 's.contact_id')
    .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'r.id')
    .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
    .select(['r.id as contactId', 'ch.id as channelId', 'ch.normalized_value as address', 's.language as language', 's.created_at as joinedAt', 'r.name as name'])
    .where('s.org_id', '=', orgId)
    .where('ch.channel_type', '=', 'email')
    .where('ch.verified', '=', true)
    .where('s.anonymized_at', 'is', null)
}

async function campaignMembers(tx: Tx, orgId: string, campaignId: string): Promise<Member[]> {
  const rows = await members(tx, orgId)
    .where(eb => eb.exists(eb.selectFrom('pt_commitment as c').select('c.id').whereRef('c.subscription_id', '=', 's.id').where('c.campaign_id', '=', campaignId).where('c.left_at', 'is', null)))
    .execute()
  return rows.map(r => ({ contactId: r.contactId, channelId: r.channelId, address: r.address, language: r.language, joinedAt: new Date(r.joinedAt), firstName: firstNameOf(r.name, r.address) }))
}

// "Notify me" requests made on the campaign that count and are not yet
// answered, each at the address that confirmed it.
async function waitingMembers(tx: Tx, orgId: string, campaignId: string): Promise<Member[]> {
  const rows = await countedRequests(tx)
    .innerJoin('records_entries as r', 'r.id', 'n.contact_id')
    .innerJoin('crm_channels as ch', join => join.onRef('ch.normalized_value', '=', 'n.confirmed_email').on('ch.channel_type', '=', 'email'))
    .select(['r.id as contactId', 'ch.id as channelId', 'ch.normalized_value as address', 'n.language as language', 'n.created_at as joinedAt', 'r.name as name'])
    .where('n.org_id', '=', orgId)
    .where('ch.org_id', '=', orgId)
    .where('n.campaign_id', '=', campaignId)
    .execute()
  return rows.map(r => ({ contactId: r.contactId, channelId: r.channelId, address: r.address, language: r.language, joinedAt: new Date(r.joinedAt), firstName: firstNameOf(r.name, r.address) }))
}

async function consentMembers(tx: Tx, orgId: string, purpose: string, defaultLanguage: string): Promise<Member[]> {
  const rows = await tx
    .selectFrom('crm_channel_consents as k')
    .innerJoin('crm_channels as ch', 'ch.id', 'k.channel_id')
    .innerJoin('crm_contact_channels as cc', 'cc.channel_id', 'ch.id')
    .innerJoin('records_entries as r', 'r.id', 'cc.record_id')
    .leftJoin('pt_subscription as s', 's.contact_id', 'r.id')
    .select(['r.id as contactId', 'ch.id as channelId', 'ch.normalized_value as address', 's.language as language', 's.created_at as subCreated', 'r.created_at as contactCreated', 'r.name as name'])
    .where('k.org_id', '=', orgId)
    .where('k.purpose', '=', purpose)
    .where('k.status', '=', 'opt_in')
    .where('ch.channel_type', '=', 'email')
    .where('ch.verified', '=', true)
    .where('r.record_type', '=', 'contacts')
    .where('s.anonymized_at', 'is', null)
    .execute()
  return rows.map(r => ({
    contactId: r.contactId,
    channelId: r.channelId,
    address: r.address,
    language: r.language ?? defaultLanguage,
    joinedAt: new Date(r.subCreated ?? r.contactCreated),
    firstName: firstNameOf(r.name, r.address)
  }))
}

function marketingLanguage(code: string) {
  const l = getLanguage(code)
  return { code, label: l ? (l.native === l.name ? l.name : `${l.name} · ${l.native}`) : code, dir: l?.dir ?? 'ltr' as const, icon: languageFlag(code) }
}

function renderBody(mail: SiteMailContext, doc: TiptapDoc, opts: { lang: string, vars: Record<string, string> }) {
  return {
    html: tiptapToHtml(doc, { mode: 'email', vars: opts.vars, color: mail.color, lang: opts.lang }),
    text: tiptapToText(doc, opts.vars)
  }
}

function wrapEmail(mail: SiteMailContext, lang: string, body: { html: string, text: string }, opts: { unsubscribeUrl: string | null, test: boolean, purpose?: string | null }) {
  const reasons = opts.purpose === PURPOSE_CHAMPION_UPDATES ? REASON_CHAMPION : REASON
  const reason = (reasons[lang] ?? reasons.en!).replace('{site}', mail.siteName)
  const text = [body.text, '', '—', reason]
  if (opts.unsubscribeUrl) text.push(`${emailT(lang, 'footer.unsubscribe')}: ${opts.unsubscribeUrl}`)
  return {
    html: layout(mail, lang, body.html, { unsubscribeUrl: opts.unsubscribeUrl, reason }, { test: opts.test }),
    text: (opts.test ? `${emailT(lang, 'test.banner')}\n\n` : '') + text.join('\n')
  }
}

export const ptMarketingHost = {
  personalAppId: PT_LIBRARY_APP,
  optOutPurposes: OPT_OUT_PURPOSES,

  secret(): string {
    return platformConfig().secret
  },

  unsubscribeBaseUrl(): string {
    return platformConfig().adminUrl
  },

  async listAudiences(tx: Tx, orgId: string) {
    const info = await siteInfo(tx, orgId)
    const audiences: { key: string, label: string, description: string, purpose: string }[] = []
    // Newest first: upcoming and running campaigns lead.
    const named = [...info.campaigns].sort((a, b) => (toIsoDate(b.start_date) ?? '').localeCompare(toIsoDate(a.start_date) ?? '') || +new Date(b.created_at) - +new Date(a.created_at))
    for (const c of named) {
      const status = campaignStatus({ ...c, start_date: toIsoDate(c.start_date), end_date: toIsoDate(c.end_date) })
      audiences.push({
        key: `${CAMPAIGN_AUDIENCE_PREFIX}${c.id}`,
        label: `People in ${c.name}`,
        description: `Everyone with prayer times in ${c.name} (${c.kind === 'side' ? 'side campaign, ' : ''}${status === 'ended' ? 'ended' : status === 'upcoming' ? 'upcoming' : 'running'}).`,
        purpose: PURPOSE_SITE_UPDATES
      })
    }
    audiences.push({
      key: MARKETING_AUDIENCES.consented,
      label: 'Everyone who opted in to updates',
      description: 'Everyone who agreed to updates from this site, in any campaign.',
      purpose: PURPOSE_SITE_UPDATES
    })
    const waiting = new Set((await countedRequests(tx)
      .select('n.campaign_id')
      .distinct()
      .where('n.org_id', '=', orgId)
      .execute()).map(r => r.campaign_id))
    for (const c of named.filter(c => waiting.has(c.id))) {
      audiences.push({
        key: `${WAITING_AUDIENCE_PREFIX}${c.id}`,
        label: `Waiting for ${c.name} to run again`,
        description: `Everyone who asked to hear when ${c.name} runs again and has not been told yet.`,
        purpose: PURPOSE_SITE_UPDATES
      })
    }
    const options = await tx.selectFrom('pt_consent_option').select(['key', 'label']).where('org_id', '=', orgId).where('active', '=', true).orderBy('position').execute()
    for (const o of options) {
      audiences.push({
        key: `custom:${o.key}`,
        label: textIn(o.label, info.defaultLanguage) || o.key,
        description: 'Everyone who ticked this consent option.',
        purpose: customPurpose(o.key)
      })
    }
    return audiences
  },

  async resolveAudience(tx: Tx, orgId: string, key: string): Promise<Member[]> {
    const info = await siteInfo(tx, orgId)
    if (key === MARKETING_AUDIENCES.consented) return await consentMembers(tx, orgId, PURPOSE_SITE_UPDATES, info.defaultLanguage)
    if (key.startsWith('custom:')) return await consentMembers(tx, orgId, key, info.defaultLanguage)
    if (key.startsWith(WAITING_AUDIENCE_PREFIX)) {
      const id = key.slice(WAITING_AUDIENCE_PREFIX.length)
      return info.campaigns.some(c => c.id === id) ? await waitingMembers(tx, orgId, id) : []
    }
    if (key.startsWith(CAMPAIGN_AUDIENCE_PREFIX)) {
      const id = key.slice(CAMPAIGN_AUDIENCE_PREFIX.length)
      return info.campaigns.some(c => c.id === id) ? await campaignMembers(tx, orgId, id) : []
    }
    return []
  },

  async languages(tx: Tx, orgId: string) {
    const info = await siteInfo(tx, orgId)
    return {
      languages: info.languages.map(marketingLanguage),
      defaultLanguage: info.defaultLanguage
    }
  },

  conditions: siteConditions,

  async builtinTemplates() {
    return SITE_TEMPLATES
  },

  async contactMembers(tx: Tx, orgId: string, contactIds: string[]) {
    return await siteContactMembers(tx, contactIds, (await siteInfo(tx, orgId)).defaultLanguage)
  },

  mcpContent: {
    help: BLOCKS_FORMAT_HELP,
    toDoc: (blocks: unknown[]) => blocksToDoc(blocks as ContentBlock[]),
    fromDoc: (doc: TiptapDoc) => docToBlocks(doc)
  },

  variableList: [
    { key: 'first_name', label: 'First name' },
    { key: 'site_name', label: 'Site name' },
    { key: 'campaign_name', label: 'Campaign name' },
    { key: 'past_campaign', label: 'Past campaign' },
    { key: 'site_link', label: 'Site link' }
  ],

  async variables(tx: Tx, orgId: string, lang: string, recipient: Recipient | null): Promise<Record<string, string>> {
    const info = await siteInfo(tx, orgId)
    return {
      site_name: info.mail.siteName,
      campaign_name: info.current?.name ?? '',
      past_campaign: info.lastEnded?.name ?? '',
      site_link: info.mail.siteUrl,
      first_name: recipient?.firstName || FRIEND[lang] || FRIEND.en!
    }
  },

  async renderContent(tx: Tx, orgId: string, doc: TiptapDoc, opts: { lang: string, vars: Record<string, string> }) {
    return renderBody((await siteInfo(tx, orgId)).mail, doc, opts)
  },

  async wrap(tx: Tx, orgId: string, lang: string, body: { html: string, text: string }, opts: { unsubscribeUrl: string | null, test: boolean, purpose?: string | null }) {
    return wrapEmail((await siteInfo(tx, orgId)).mail, lang, body, opts)
  },

  async sender(tx: Tx, orgId: string) {
    const { mail } = await siteInfo(tx, orgId)
    return { fromName: mail.fromName, fromLocal: mail.fromLocal, replyTo: mail.replyTo }
  },

  async copy(tx: Tx, orgId: string) {
    const { mail } = await siteInfo(tx, orgId)
    return {
      title: 'Site email',
      intro: `Emails to people who opted in to hear from ${mail.siteName}. Prayer reminders are separate and never affected.`,
      audienceNote: 'Only people who opted in on this site are counted and emailed. Addresses that bounced or complained anywhere are left out.'
    }
  },

  async suppressedAmong(tx: Tx, orgId: string, addresses: string[]): Promise<Set<string>> {
    return await suppressedAmong(tx, addresses, orgId)
  },

  async withdrawConsent(tx: Tx, channelId: string, purpose: string, capture: { source: string, surface: string, ip?: string | null, userAgent?: string | null }): Promise<boolean> {
    return await setConsent(tx, channelId, purpose, false, {
      wording: { key: 'marketing.unsubscribe' },
      surface: capture.surface,
      source: capture.source,
      ip: capture.ip ?? null,
      userAgent: capture.userAgent ?? null
    })
  },

  async listName(tx: Tx, orgId: string, purpose: string): Promise<string | null> {
    return await listNameFor(tx, orgId, purpose)
  },

  async send(mail: { to: string, fromName: string, fromLocal: string, replyTo: string | null, subject: string, html: string, text: string, unsubscribeUrl: string | null, orgId: string, ref?: string }) {
    const res = await sendPtMail({
      stream: PT_STREAMS.marketing.id,
      orgId: mail.orgId,
      to: mail.to,
      fromName: mail.fromName,
      fromLocal: mail.fromLocal,
      replyTo: mail.replyTo ?? undefined,
      subject: mail.subject,
      html: mail.html,
      text: mail.text,
      unsubscribeUrl: mail.unsubscribeUrl ?? undefined,
      ref: mail.ref
    })
    if (res.status === 'suppressed') return { status: 'suppressed' as const }
    const err = failure(res)
    if (err) throw err
    return { status: 'sent' as const, id: res.status === 'sent' ? res.providerMessageId : null }
  },

  async complaintCount(tx: Tx, orgId: string, since: Date): Promise<number> {
    const row = await tx
      .selectFrom('pt_event')
      .select(eb => eb.fn.countAll<string>().as('n'))
      .where('org_id', '=', orgId)
      .where('type', '=', 'email_complaint')
      .where('created_at', '>=', since)
      .where(sql<boolean>`meta->>'stream' = 'marketing'`)
      .executeTakeFirstOrThrow()
    return Number(row.n)
  },

  throttlePerMinute(_orgId: string): number {
    return Number(process.env.MARKETING_THROTTLE_PER_MINUTE) || 300
  },

  trackLink(link: { orgId: string, emailId: string, deliveryId: string, index: number, url: string }): string {
    return clickUrl({ o: link.orgId, e: link.emailId, d: link.deliveryId, i: link.index, u: link.url })
  },

  // A site an operator paused can't send; the staff org has no site row.
  async sendingBlocked(tx: Tx, orgId: string): Promise<string | null> {
    const site = await tx.selectFrom('pt_site').select('email_paused_at').where('org_id', '=', orgId).executeTakeFirst()
    return site?.email_paused_at ? 'Prayer.Tools has paused email from this site while it takes a look, and will be in touch.' : null
  },

  // Campaign sites write in the template editor unless an operator gave them the builder.
  async editorFor(tx: Tx, orgId: string): Promise<'template' | 'builder'> {
    const site = await tx.selectFrom('pt_site').select('email_builder_at').where('org_id', '=', orgId).executeTakeFirst()
    return site?.email_builder_at ? 'builder' : 'template'
  },

  async onAutoPause(tx: Tx, orgId: string, info: { reason: string, rate: number, emails: number }): Promise<void> {
    await enqueue(tx, 'marketing_pause_alert', { reason: info.reason, rate: info.rate, emails: info.emails }, { orgId })
  }
}

// Campaign sites use ptMarketingHost; any other org (the staff org) uses the
// marketing layer's generic host with ptOrgMarketingOptions.
export async function isCampaignSite(tx: Tx, orgId: string): Promise<boolean> {
  return !!await tx.selectFrom('pt_site').select('org_id').where('org_id', '=', orgId).executeTakeFirst()
}

// prayer.tools' services for the generic host, News from Prayer.Tools,
// champions and the org's admins as the audiences, and the Prayer.Tools look.
export const ptOrgMarketingOptions = {
  personalAppId: ptMarketingHost.personalAppId,
  secret: ptMarketingHost.secret,
  unsubscribeBaseUrl: ptMarketingHost.unsubscribeBaseUrl,
  suppressedAmong: ptMarketingHost.suppressedAmong,
  withdrawConsent: ptMarketingHost.withdrawConsent,
  listName: ptMarketingHost.listName,
  send: ptMarketingHost.send,
  complaintCount: ptMarketingHost.complaintCount,
  throttlePerMinute: ptMarketingHost.throttlePerMinute,
  sendingBlocked: ptMarketingHost.sendingBlocked,
  onAutoPause: ptMarketingHost.onAutoPause,
  trackLink: ptMarketingHost.trackLink,
  conditions: staffConditions,
  async editorFor() {
    return 'builder' as const
  },
  async builtinTemplates() {
    return STAFF_TEMPLATES
  },
  mcpContent: ptMarketingHost.mcpContent,
  optOutPurposes: ptMarketingHost.optOutPurposes,

  // The public site's languages: subscribers get the version in their
  // account's language, else the language they opted in in.
  languages: { languages: UI_LANGUAGES.map(marketingLanguage), defaultLanguage: 'en' },

  async accountLanguages(tx: Tx, userIds: string[]) {
    const rows = await tx.selectFrom('users').select(['id', 'language']).where('id', 'in', userIds).where('language', 'is not', null).execute()
    return new Map(rows.map(r => [r.id, r.language!]))
  },

  audiences() {
    return [
      { key: PURPOSE_PLATFORM_NEWS, label: 'News from Prayer.Tools', description: 'Everyone who opted in to News from Prayer.Tools.', purpose: PURPOSE_PLATFORM_NEWS },
      { key: 'champions', label: 'Champions', description: 'Everyone who has created a site, unless they unsubscribed from updates for champions.', purpose: PURPOSE_CHAMPION_UPDATES, tag: CHAMPION_TAG },
      { key: 'staff_admins', label: 'Staff admins', description: 'The admins of this org, unless they unsubscribed from staff updates.', purpose: PURPOSE_STAFF_UPDATES, role: 'admin' }
    ]
  },

  async renderContent(tx: Tx, orgId: string, doc: TiptapDoc, opts: { lang: string, vars: Record<string, string> }) {
    return renderBody(await loadOrgMailContext(tx, orgId), doc, opts)
  },

  async wrap(tx: Tx, orgId: string, lang: string, body: { html: string, text: string }, opts: { unsubscribeUrl: string | null, test: boolean, purpose?: string | null }) {
    return wrapEmail(await loadOrgMailContext(tx, orgId), lang, body, opts)
  },

  async sender(tx: Tx, orgId: string) {
    const mail = await loadOrgMailContext(tx, orgId)
    return { fromName: mail.fromName, fromLocal: mail.fromLocal, replyTo: mail.replyTo }
  }
}
