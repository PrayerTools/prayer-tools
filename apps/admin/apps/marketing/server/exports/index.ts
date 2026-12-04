// `#marketing/server` — the marketing layer's server surface for hosts. Lives
// under server/exports/ so nitro's auto-import scan doesn't see it.
export { registerMarketingHost, getMarketingHost, requireMarketingHost } from '../../lib/registry'
export { processMarketing, COMPLAINT_PAUSE_RATE } from '../../lib/deliver'
export { createGenericMarketingHost } from '../../lib/generic-host'
export type { GenericAudience, GenericHostOptions } from '../../lib/generic-host'
export { routeMarketingHost } from '../../lib/route-host'
export type { RouteHostOptions } from '../../lib/route-host'
export type { ProcessOptions, ProcessResult } from '../../lib/deliver'
export type {
  MarketingHost,
  HostTx,
  MarketingAudience,
  AudienceMember,
  MarketingRecipient,
  MarketingLanguage,
  MarketingSender,
  MarketingVariable,
  MarketingCopy,
  MarketingMail,
  ConsentWithdrawal,
  EmailVersion,
  EmailVersions,
  EmailStatus,
  MarketingTables
} from '../../lib/types'
