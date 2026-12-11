export default defineAppConfig({
  orgSwitcher: {
    title: 'Sites',
    choose: 'Choose a site',
    empty: 'You don\'t have any sites yet.',
    newLabel: 'New site'
  },
  marketing: {
    tabs: [
      { label: 'Email series', to: '/marketing/email-series', icon: 'i-lucide-list-ordered' },
      { label: 'Test emails & push', to: '/marketing/test-emails', icon: 'i-lucide-mail-check' },
      { label: 'Settings', to: '/marketing/settings', icon: 'i-lucide-settings', permission: 'pt.site.manage' }
    ]
  }
})
