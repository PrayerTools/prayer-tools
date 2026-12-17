// A host for any org with a CRM: audiences are CRM consent purposes, CRM
// tags or member roles, the name and sender come from the org, and the placeholders are the
// person's first name and the org's name. Sending, suppressions, consent
// writes and turning the body into HTML are the install's services, passed in.
import { sql } from 'kysely'
import type { AudienceMember, HostTx, MarketingCondition, MarketingHost, MarketingLanguage, MarketingSender, MarketingVariable } from './types'
import { defaultContactMembers } from './lists'
import { escapeHtml } from './render'

export interface GenericAudience {
  key: string
  label: string
  description?: string
  // CRM consent purpose a recipient needs: opted in, or for one of the host's
  // `optOutPurposes`, not opted out.
  purpose: string
  // The audience is the contacts with this CRM tag, instead of everyone opted
  // into `purpose`.
  tag?: string
  // The audience is the org's members holding this role, instead of contacts.
  role?: string
}

type Services = Pick<MarketingHost,
  'personalAppId' | 'secret' | 'unsubscribeBaseUrl' | 'renderContent' | 'suppressedAmong'
  | 'withdrawConsent' | 'send' | 'complaintCount' | 'throttlePerMinute'
> & Partial<Pick<MarketingHost, 'consentedAmong' | 'optOutPurposes' | 'findChannel' | 'complaintPauseRate' | 'mcpContent' | 'copy' | 'listName' | 'sendingBlocked' | 'onAutoPause' | 'builtinTemplates' | 'editorFor' | 'trackLink'>>

export interface GenericHostOptions extends Services {
  audiences(tx: HostTx, orgId: string): Promise<GenericAudience[]> | GenericAudience[]
  languages?: { languages: MarketingLanguage[], defaultLanguage: string }
  // The language each user account chose, by user id. A contact linked to an
  // account gets its account's language when the org offers it.
  accountLanguages?(tx: HostTx, userIds: string[]): Promise<Map<string, string>>
  sender?(tx: HostTx, orgId: string): Promise<MarketingSender>
  wrap?: MarketingHost['wrap']
  // The org's own list conditions.
  conditions?(tx: HostTx, orgId: string): Promise<MarketingCondition[]>
}

const ENGLISH = { languages: [{ code: 'en', label: 'English', dir: 'ltr' as const }], defaultLanguage: 'en' }

type Offered = { languages: MarketingLanguage[], defaultLanguage: string }
type AccountLanguages = GenericHostOptions['accountLanguages']

const VARIABLES: MarketingVariable[] = [
  { key: 'first_name', label: 'First name' },
  { key: 'org_name', label: 'Organization name' }
]

async function orgOf(tx: HostTx, orgId: string): Promise<{ slug: string, name: string }> {
  return await tx.selectFrom('orgs').select(['slug', 'name']).where('id', '=', orgId).executeTakeFirstOrThrow()
}

function firstNameOf(name: string | null, address: string): string | null {
  const n = (name ?? '').trim()
  if (!n || n === address.split('@')[0]) return null
  return n.split(/\s+/)[0]!.slice(0, 60)
}

// Each contact's account language, by contact id, where the org offers it.
async function linkedLanguages(tx: HostTx, rows: { contactId: string, userId: string | null }[], offered: Offered, lookup: AccountLanguages): Promise<Map<string, string>> {
  const userIds = [...new Set(rows.map(r => r.userId).filter((id): id is string => !!id))]
  if (!lookup || !userIds.length) return new Map()
  const byUser = await lookup(tx, userIds)
  const codes = new Set(offered.languages.map(l => l.code))
  const out = new Map<string, string>()
  for (const r of rows) {
    const language = r.userId ? byUser.get(r.userId) : undefined
    if (language && codes.has(language)) out.set(r.contactId, language)
  }
  return out
}

// Verified email channels of the org's contacts opted into `purpose`, each in
// their account's language, else the language they opted in in, when the org
// offers it, else the default.
async function consentMembers(tx: HostTx, purpose: string, offered: Offered, lookup: AccountLanguages): Promise<AudienceMember[]> {
  const codes = new Set(offered.languages.map(l => l.code))
  const rows: { contactId: string, userId: string | null, channelId: string, address: string, name: string | null, grantedAt: Date | null, contactCreated: Date, captureMeta: { language?: unknown } | null }[] = await tx
    .selectFrom('crm_channel_consents as k')
    .innerJoin('crm_channels as ch', 'ch.id', 'k.channel_id')
    .innerJoin('crm_contact_channels as cc', 'cc.channel_id', 'ch.id')
    .innerJoin('records_entries as r', 'r.id', 'cc.record_id')
    .select(['r.id as contactId', 'r.user_id as userId', 'ch.id as channelId', 'ch.normalized_value as address', 'r.name as name', 'k.granted_at as grantedAt', 'r.created_at as contactCreated', 'k.capture_meta as captureMeta'])
    .where('k.purpose', '=', purpose)
    .where('k.status', '=', 'opt_in')
    .where('ch.channel_type', '=', 'email')
    .where('ch.verified', '=', true)
    .where('r.record_type', '=', 'contacts')
    .where('r.closed_at', 'is', null)
    .execute()
  const accounts = await linkedLanguages(tx, rows, offered, lookup)
  return rows.map((r) => {
    const language = r.captureMeta?.language
    return {
      contactId: r.contactId,
      channelId: r.channelId,
      address: r.address,
      language: accounts.get(r.contactId) ?? (typeof language === 'string' && codes.has(language) ? language : offered.defaultLanguage),
      joinedAt: new Date(r.grantedAt ?? r.contactCreated),
      firstName: firstNameOf(r.name, r.address)
    }
  })
}

// Verified email channels of the org's open contacts with `tag`, in their
// account's language when the org offers it, else the default. Consent to the
// audience's purpose is checked by the layer.
async function taggedMembers(tx: HostTx, tag: string, offered: Offered, lookup: AccountLanguages): Promise<AudienceMember[]> {
  const rows: { contactId: string, userId: string | null, channelId: string, address: string, name: string | null, contactCreated: Date }[] = await tx
    .selectFrom('records_field_entries as t')
    .innerJoin('records_entries as r', 'r.id', 't.record_id')
    .innerJoin('crm_contact_channels as cc', 'cc.record_id', 'r.id')
    .innerJoin('crm_channels as ch', 'ch.id', 'cc.channel_id')
    .select(['r.id as contactId', 'r.user_id as userId', 'ch.id as channelId', 'ch.normalized_value as address', 'r.name as name', 'r.created_at as contactCreated'])
    .where('t.field_key', '=', 'tags')
    .where('t.normalized_value', '=', tag.trim().toLowerCase())
    .where('ch.channel_type', '=', 'email')
    .where('ch.verified', '=', true)
    .where('r.record_type', '=', 'contacts')
    .where('r.closed_at', 'is', null)
    .execute()
  const accounts = await linkedLanguages(tx, rows, offered, lookup)
  return rows.map(r => ({
    contactId: r.contactId,
    channelId: r.channelId,
    address: r.address,
    language: accounts.get(r.contactId) ?? offered.defaultLanguage,
    joinedAt: new Date(r.contactCreated),
    firstName: firstNameOf(r.name, r.address)
  }))
}

// The org's members with `role` and a verified account address, in their
// account's language when the org offers it. Each address gets an email
// channel in the org's CRM, which consent and unsubscribes are recorded on.
async function roleMembers(tx: HostTx, orgId: string, role: string, offered: Offered, lookup: AccountLanguages): Promise<AudienceMember[]> {
  const rows: { userId: string, email: string, name: string, joined: Date }[] = await tx
    .selectFrom('memberships as m')
    .innerJoin('users as u', 'u.id', 'm.user_id')
    .select(['u.id as userId', 'u.email as email', 'u.display_name as name', 'm.created_at as joined'])
    .where('m.org_id', '=', orgId)
    .where(sql<boolean>`${role} = any(m.roles)`)
    .where('u.verified', '=', true)
    .where('u.email', 'is not', null)
    .where('u.email', '<>', '')
    .execute()
  const byUser = lookup && rows.length ? await lookup(tx, rows.map(r => r.userId)) : new Map<string, string>()
  const codes = new Set(offered.languages.map(l => l.code))
  const out: AudienceMember[] = []
  for (const r of rows) {
    const address = r.email.trim().toLowerCase()
    await tx.insertInto('crm_channels').values({ channel_type: 'email', value: address, normalized_value: address }).onConflict(oc => oc.doNothing()).execute()
    const channel = await tx.selectFrom('crm_channels').select('id').where('channel_type', '=', 'email').where('normalized_value', '=', address).executeTakeFirstOrThrow()
    const contact = await tx.selectFrom('records_entries').select('id').where('user_id', '=', r.userId).where('record_type', '=', 'contacts').where('closed_at', 'is', null).executeTakeFirst()
    const language = byUser.get(r.userId)
    out.push({
      contactId: contact?.id ?? null,
      channelId: channel.id,
      address,
      language: language && codes.has(language) ? language : offered.defaultLanguage,
      joinedAt: new Date(r.joined),
      firstName: firstNameOf(r.name, address)
    })
  }
  return out
}

function plainWrap(orgName: string, body: { html: string, text: string }, opts: { unsubscribeUrl: string | null, test: boolean }) {
  const reason = `You are receiving this because you agreed to receive emails from ${orgName}.`
  const unsubscribe = opts.unsubscribeUrl ? ` <a href="${escapeHtml(opts.unsubscribeUrl)}">Unsubscribe</a>` : ''
  const banner = opts.test ? '<p style="background:#fef3c7;padding:8px;">Test email</p>' : ''
  const text = [opts.test ? 'Test email\n' : '', body.text, '', '—', reason]
  if (opts.unsubscribeUrl) text.push(`Unsubscribe: ${opts.unsubscribeUrl}`)
  return {
    html: `<!doctype html><html><body>${banner}${body.html}<hr><p style="font-size:12px;color:#52525b;">${escapeHtml(reason)}${unsubscribe}</p></body></html>`,
    text: text.join('\n').trimStart()
  }
}

export function createGenericMarketingHost(opts: GenericHostOptions): MarketingHost {
  const { audiences, languages = ENGLISH, accountLanguages, sender, wrap, conditions, ...services } = opts
  return {
    ...services,

    async listAudiences(tx, orgId) {
      return (await audiences(tx, orgId)).map(a => ({ key: a.key, label: a.label, description: a.description, purpose: a.purpose }))
    },

    async resolveAudience(tx, orgId, key) {
      const audience = (await audiences(tx, orgId)).find(a => a.key === key)
      if (!audience) return []
      if (audience.role) return await roleMembers(tx, orgId, audience.role, languages, accountLanguages)
      return audience.tag ? await taggedMembers(tx, audience.tag, languages, accountLanguages) : await consentMembers(tx, audience.purpose, languages, accountLanguages)
    },

    async languages() {
      return languages
    },

    async conditions(tx, orgId) {
      return conditions ? await conditions(tx, orgId) : []
    },

    // Each contact in their account's language when the org offers it.
    async contactMembers(tx, _orgId, contactIds) {
      const members = await defaultContactMembers(tx, contactIds, languages.defaultLanguage)
      const linked: { contactId: string, userId: string | null }[] = contactIds.length
        ? await tx.selectFrom('records_entries').select(['id as contactId', 'user_id as userId']).where('id', 'in', contactIds).execute()
        : []
      const byContact = await linkedLanguages(tx, linked, languages, accountLanguages)
      return members.map(m => ({ ...m, language: (m.contactId && byContact.get(m.contactId)) || m.language }))
    },

    variableList: VARIABLES,

    async variableListFor() {
      return VARIABLES
    },

    async variables(tx, orgId, _lang, recipient) {
      return { first_name: recipient?.firstName || 'friend', org_name: (await orgOf(tx, orgId)).name }
    },

    async wrap(tx, orgId, lang, body, o) {
      return wrap ? await wrap(tx, orgId, lang, body, o) : plainWrap((await orgOf(tx, orgId)).name, body, o)
    },

    async sender(tx, orgId) {
      if (sender) return await sender(tx, orgId)
      const org = await orgOf(tx, orgId)
      return { fromName: org.name, fromLocal: org.slug, replyTo: null }
    },

    async multiOrgSends() {
      return false
    }
  }
}
