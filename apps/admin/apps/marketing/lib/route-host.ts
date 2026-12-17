// One host made of several: `pick` names the host that serves an org (once per
// transaction), and everything about that org's emails comes from it. What
// isn't about one org (tokens, sending, consent writes, the personal app, the
// MCP body format) comes from `shared`.
import type { AudienceMember, HostTx, MarketingHost } from './types'
import { defaultFindChannel } from './audiences'
import { defaultContactMembers } from './lists'

export interface RouteHostOptions {
  shared: MarketingHost
  pick(tx: HostTx, orgId: string): Promise<MarketingHost>
}

export function routeMarketingHost({ shared, pick }: RouteHostOptions): MarketingHost {
  const memo = new WeakMap<object, Map<string, Promise<MarketingHost>>>()
  const hostFor = (tx: HostTx, orgId: string): Promise<MarketingHost> => {
    let byOrg = memo.get(tx)
    if (!byOrg) memo.set(tx, (byOrg = new Map()))
    let host = byOrg.get(orgId)
    if (!host) byOrg.set(orgId, (host = pick(tx, orgId)))
    return host
  }

  return {
    personalAppId: shared.personalAppId,
    secret: () => shared.secret(),
    unsubscribeBaseUrl: () => shared.unsubscribeBaseUrl(),
    variableList: shared.variableList,
    mcpContent: shared.mcpContent,
    complaintPauseRate: shared.complaintPauseRate,
    unsubscribePauseRate: shared.unsubscribePauseRate,
    sendingBlocked: shared.sendingBlocked ? (tx, orgId) => shared.sendingBlocked!(tx, orgId) : undefined,
    onAutoPause: shared.onAutoPause ? (tx, orgId, info) => shared.onAutoPause!(tx, orgId, info) : undefined,
    consentedAmong: shared.consentedAmong ? (tx, ids, purpose) => shared.consentedAmong!(tx, ids, purpose) : undefined,
    optOutPurposes: shared.optOutPurposes,
    withdrawConsent: (tx, channelId, purpose, capture) => shared.withdrawConsent(tx, channelId, purpose, capture),
    send: mail => shared.send(mail),
    trackLink: shared.trackLink ? link => shared.trackLink!(link) : undefined,
    throttlePerMinute: orgId => shared.throttlePerMinute(orgId),

    listAudiences: async (tx, orgId) => (await hostFor(tx, orgId)).listAudiences(tx, orgId),
    async editorFor(tx, orgId) {
      const host = await hostFor(tx, orgId)
      return host.editorFor ? await host.editorFor(tx, orgId) : 'builder'
    },
    async builtinTemplates(tx, orgId) {
      const host = await hostFor(tx, orgId)
      return host.builtinTemplates ? await host.builtinTemplates(tx, orgId) : []
    },
    async conditions(tx, orgId) {
      const host = await hostFor(tx, orgId)
      return host.conditions ? await host.conditions(tx, orgId) : []
    },
    async contactMembers(tx, orgId, contactIds) {
      const host = await hostFor(tx, orgId)
      if (host.contactMembers) return await host.contactMembers(tx, orgId, contactIds)
      const { defaultLanguage } = await host.languages(tx, orgId)
      return await defaultContactMembers(tx, contactIds, defaultLanguage)
    },
    async* resolveAudience(tx, orgId, key) {
      const members = (await hostFor(tx, orgId)).resolveAudience(tx, orgId, key)
      if (Symbol.asyncIterator in (members as object)) yield* members as AsyncIterable<AudienceMember>
      else yield* await (members as Promise<AudienceMember[]>)
    },
    languages: async (tx, orgId) => (await hostFor(tx, orgId)).languages(tx, orgId),
    async variableListFor(tx, orgId) {
      const host = await hostFor(tx, orgId)
      return host.variableListFor ? await host.variableListFor(tx, orgId) : host.variableList
    },
    variables: async (tx, orgId, lang, recipient) => (await hostFor(tx, orgId)).variables(tx, orgId, lang, recipient),
    renderContent: async (tx, orgId, doc, opts) => (await hostFor(tx, orgId)).renderContent(tx, orgId, doc, opts),
    wrap: async (tx, orgId, lang, body, opts) => (await hostFor(tx, orgId)).wrap(tx, orgId, lang, body, opts),
    sender: async (tx, orgId) => (await hostFor(tx, orgId)).sender(tx, orgId),
    async copy(tx, orgId) {
      const host = await hostFor(tx, orgId)
      return host.copy ? await host.copy(tx, orgId) : {}
    },
    async multiOrgSends(tx, orgId) {
      const host = await hostFor(tx, orgId)
      return host.multiOrgSends ? await host.multiOrgSends(tx, orgId) : true
    },
    async listName(tx, orgId, purpose) {
      const host = await hostFor(tx, orgId)
      return host.listName ? await host.listName(tx, orgId, purpose) : null
    },
    suppressedAmong: async (tx, orgId, addresses) => (await hostFor(tx, orgId)).suppressedAmong(tx, orgId, addresses),
    async findChannel(tx, orgId, address) {
      const host = await hostFor(tx, orgId)
      return host.findChannel ? await host.findChannel(tx, orgId, address) : await defaultFindChannel(tx, orgId, address)
    },
    complaintCount: async (tx, orgId, since) => (await hostFor(tx, orgId)).complaintCount(tx, orgId, since)
  }
}
