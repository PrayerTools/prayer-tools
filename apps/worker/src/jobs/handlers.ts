// Built-in job types. More are added with `registerJobHandler`.
import { registerJobHandler } from './registry'
import { thankYouHandlers } from './thank-you'
import { checkinEmailJob } from './checkin'
import { domainAlertJob } from './domain-alert'
import { pushAnnouncementJob } from './push-announcement'
import { helpRequestAlertJob } from './help-request-alert'
import { marketingPauseAlertJob } from './marketing-pause-alert'
import { goCrmJob } from './go-crm'
import { revokeOAuthConsentsJob } from './oauth-consents'

registerJobHandler('thank_you', thankYouHandlers.thank_you)
registerJobHandler('thank_you_person', thankYouHandlers.thank_you_person)
registerJobHandler('checkin_email', checkinEmailJob)
registerJobHandler('domain_alert', domainAlertJob)
registerJobHandler('push_announcement', pushAnnouncementJob)
registerJobHandler('help_request_alert', helpRequestAlertJob)
registerJobHandler('marketing_pause_alert', marketingPauseAlertJob)
registerJobHandler('go_crm', goCrmJob())
registerJobHandler('revoke_oauth_consents', revokeOAuthConsentsJob)
