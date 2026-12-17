import { registerPermissions, withholdFromAdmin } from '#core/server/utils/permissions-registry'
import { registerDefaultGrants } from '#core/server/utils/default-grants-registry'
import { registerStaticRole } from '#core/server/utils/roles-registry'
import { configureApp, registerApp } from '#core/server/utils/app-registry'
import { registerAppCategory } from '#core/server/utils/app-categories'
import { registerRailItem } from '#core/server/utils/rail-registry'
import { registerAdminSection } from '#core/server/utils/admin-section-registry'
import { registerShareTable } from '#core/server/utils/share-registry'
import { registerCrmConsentPurpose, unregisterCrmConsentPurpose } from '#crm/server'
import { getRegisteredRecordType, registerRecordType } from '#records/server'
import { registerAiFeature } from '#ai/server'
import { registerScope } from '#oauth/scopes'
import { PT_LIBRARY_SHARE, PT_OPERATOR_LIBRARIES, PT_PERMISSIONS, PT_PERMISSION_META, PT_PERSONAL_PERMISSIONS, PT_STATIC_ROLES } from '../../app/utils/pt-permissions'
import { PT_LIBRARY_APP, PT_STAFF_APP } from '@prayertools/shared/site'
import { platformConfig } from '@prayertools/shared/config'
import { PT_SHARE_TABLES } from '../utils/pt-sharing'

export default defineNitroPlugin(() => {
  // Fails at startup when required configuration is missing.
  platformConfig()
  registerPermissions(PT_PERMISSIONS, PT_PERMISSION_META)
  registerDefaultGrants('pt', {
    member: ['pt.access', 'pt.site.read', 'pt.setup.read', 'pt.stats.read'],
    admin: PT_PERMISSIONS.filter(p => !PT_PERSONAL_PERMISSIONS.includes(p))
  })
  for (const role of PT_STATIC_ROLES) {
    registerStaticRole({ ...role, source: 'pt' })
  }

  // The rail's section headings: the site's pages under Site and Prayer, the
  // apps for reaching intercessors under Communication, and the site's team
  // and settings last, under Manage.
  registerAppCategory({ id: 'site', title: 'Site', order: 10 })
  registerAppCategory({ id: 'prayer', title: 'Prayer', order: 15 })
  registerAppCategory({ id: 'communication', title: 'Communication', order: 20 })
  registerAppCategory({ id: 'manage', title: 'Manage', order: 30 })

  // Every site has the same apps, turned on when the site is created
  // (PT_ORG_APPS); site owners can't switch them off.
  registerApp({ id: 'site', title: 'Site', path: '/site', icon: 'i-lucide-church', requiredPermission: 'pt.access', order: 10, defaultStatus: 'host_controlled', category: 'site' })
  configureApp('crm', { defaultStatus: 'host_controlled', category: 'communication' })
  configureApp('inbox', { order: 60, defaultStatus: 'host_controlled', category: 'communication' })
  configureApp('marketing', { title: 'Email', order: 70, category: 'communication' })
  configureApp('feedback', { defaultStatus: 'host_controlled', category: 'communication' })
  // Feedback's project board is a view, so the staff org has Views on too (PT_STAFF_ORG_APPS); sites don't.
  configureApp('views', { defaultStatus: 'host_controlled', category: 'communication' })
  registerApp({ id: PT_STAFF_APP, title: 'Staff', path: '/settings', icon: 'i-lucide-shield', requiredPermission: 'org.settings.access', order: 95, defaultStatus: 'host_controlled', category: 'manage' })
  // Sites use the record kernel only through CRM contacts; its own app (items, tasks) stays off.
  configureApp('records', { defaultStatus: 'disabled' })
  // The champion's own library (templates, images, blocks) and multi-site
  // sends, the same from every site.
  registerPermissions([PT_LIBRARY_SHARE], { [PT_LIBRARY_SHARE]: { title: 'Share library items', description: 'Share your libraries, templates, images and blocks with named people.' } })
  registerApp({ id: PT_LIBRARY_APP, title: 'Library', path: '/personal', icon: 'i-lucide-library-big', description: 'Your templates and blocks, usable on any of your sites.', scope: 'user', permissions: [...PT_PERSONAL_PERMISSIONS, PT_LIBRARY_SHARE], defaultStatus: 'default', order: 90 })
  for (const table of PT_SHARE_TABLES) registerShareTable({ appId: PT_LIBRARY_APP, table })
  registerPermissions([PT_OPERATOR_LIBRARIES], { [PT_OPERATOR_LIBRARIES]: { title: 'Manage platform libraries', description: 'Operators only: import, publish, export and delete platform libraries.' } })
  registerScope(PT_OPERATOR_LIBRARIES)

  // The rail is the only main navigation; every entry is "this, for the
  // current site". Sections with several pages use in-page tabs.
  // A page with a category sits under that heading instead of its app's.
  const rail: [string, string, string, string, string, number, string?][] = [
    ['site', 'Dashboard', '/@:orgSlug/site', 'i-lucide-layout-dashboard', 'pt.access', 10],
    ['site', 'Campaigns', '/@:orgSlug/site/campaigns', 'i-lucide-calendar-range', 'pt.site.read', 20, 'prayer'],
    ['site', 'Content', '/@:orgSlug/site/content', 'i-lucide-book-open', 'pt.setup.read', 30, 'prayer'],
    ['site', 'Landing page', '/@:orgSlug/site/landing', 'i-lucide-panels-top-left', 'pt.setup.read', 40],
    ['site', 'Images', '/@:orgSlug/site/images', 'i-lucide-images', 'pt.setup.read', 45],
    ['crm', 'Intercessors', '/@:orgSlug/crm/contacts', 'i-lucide-users', 'crm.contacts.read', 50],
    ['site', 'Stats', '/@:orgSlug/site/stats', 'i-lucide-chart-line', 'pt.stats.read', 80, 'prayer'],
    ['site', 'Team', '/@:orgSlug/site/team', 'i-lucide-user-cog', 'org.members.read', 90, 'manage'],
    ['site', 'Settings', '/@:orgSlug/site/settings', 'i-lucide-settings', 'pt.setup.read', 100, 'manage'],
    [PT_STAFF_APP, 'Settings', '/@:orgSlug/settings', 'i-lucide-settings', 'org.settings.access', 100, 'manage']
  ]
  for (const [appId, title, path, icon, requiredPermission, order, category] of rail) {
    registerRailItem({ appId, id: title.toLowerCase().replace(/\s+/g, '-'), title, path, icon, requiredPermission, order, category })
  }
  // The library is used from inside campaigns and content and reached from
  // Your sites, so it stays off the rail: its only rail item needs a
  // permission no one holds.
  registerRailItem({ appId: PT_LIBRARY_APP, id: 'library', title: 'Library', path: '/personal', requiredPermission: 'pt.library.rail' })

  registerAdminSection({ appId: 'pt', title: 'Sites', path: '/admin/pt/sites', icon: 'i-lucide-church', order: 20 })
  registerAdminSection({ appId: 'pt', title: 'Directory', path: '/admin/pt/directory', icon: 'i-lucide-list-checks', order: 21 })
  registerAdminSection({ appId: 'pt', title: 'Libraries', path: '/admin/pt/libraries', icon: 'i-lucide-library', order: 22 })
  registerAdminSection({ appId: 'pt', title: 'Stories', path: '/admin/pt/stories', icon: 'i-lucide-heart-handshake', order: 23 })
  registerAdminSection({ appId: 'pt', title: 'Reports', path: '/admin/pt/reports', icon: 'i-lucide-flag', order: 24 })
  registerAdminSection({ appId: 'pt', title: 'Help requests', path: '/admin/pt/help-requests', icon: 'i-lucide-life-buoy', order: 24.5 })
  registerAdminSection({ appId: 'pt', title: 'Site email', path: '/admin/pt/email', icon: 'i-lucide-mails', order: 24.7 })
  registerAdminSection({ appId: 'pt', title: 'Jobs', path: '/admin/pt/jobs', icon: 'i-lucide-list-restart', order: 25 })
  registerAdminSection({ appId: 'pt', title: 'Exports', path: '/admin/pt/exports', icon: 'i-lucide-file-down', order: 26 })

  // Intercessors are CRM contacts without the CRM's assignment, nickname and gender fields.
  // An intercessor has one email address.
  const contacts = getRegisteredRecordType('contacts')
  if (!contacts?.fields.contact_email) throw new Error('[pt] the CRM contacts record type must be registered before prayer.tools changes it')
  const { assigned_to, nickname, gender, ...fields } = contacts.fields
  registerRecordType({ ...contacts, fields: { ...fields, contact_email: { ...fields.contact_email!, single: true } } })

  // Site owners hold the admin role; the CRM's schema builder and permissions matrix stay hidden from them.
  withholdFromAdmin(['records.schema.manage'])

  // The CRM layer's default purposes; prayer.tools sends under its own.
  unregisterCrmConsentPurpose('marketing')
  unregisterCrmConsentPurpose('transactional')
  registerCrmConsentPurpose('site_updates', { title: 'Updates from this site', description: 'Campaign news and relaunch invitations from this site.' })
  registerCrmConsentPurpose('platform_news', { title: 'News from Prayer.Tools', description: 'Platform news, held in the staff org.' })
  registerCrmConsentPurpose('go_news', { title: 'Gospel Ambition News', description: 'Occasional communication from GospelAmbition.org, held in the staff org and kept in step with the Gospel Ambition CRM.' })
  registerCrmConsentPurpose('champion_updates', { title: 'Updates for champions', description: 'Prayer.Tools updates to everyone who has created a site, held in the staff org. Granted when they create a site; they can opt out.' })

  registerAiFeature({ key: 'pt.translate', label: 'Prayer.Tools — translate content and site text' })
})
