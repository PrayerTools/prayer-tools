// Host-level app config: it outranks the layers' own (core declares `rail`
// defaults and loads before prayer.tools' layers).
export default defineAppConfig({
  ui: {
    colors: { primary: 'orange' },
    button: { compoundVariants: [{ color: 'primary', variant: 'solid', class: 'bg-[#c45100] text-white hover:bg-[#a94300] active:bg-[#a94300] disabled:bg-[#c45100] aria-disabled:bg-[#c45100]' }] },
    // Badges are square, and subtle ones have no outline, so a status never looks like an outline button.
    badge: {
      compoundVariants: [
        { variant: ['solid', 'outline', 'soft', 'subtle'], class: 'rounded-[4px]' },
        { variant: 'subtle', class: 'ring-0' }
      ]
    }
  },
  // The rail starts with Your sites on every page, then lists the current
  // site's sections; org settings are not offered to site owners.
  rail: {
    // Names show next to the icons until a person hides them, since the icons alone are unfamiliar.
    expanded: true,
    launcher: { title: 'Your sites', icon: 'i-lucide-church', path: '/orgs' },
    orgSettings: false
  }
})
