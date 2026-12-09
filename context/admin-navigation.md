# Admin navigation

How the admin app (`app.prayer.tools`) is navigated. Registered in `apps/admin/apps/prayertools/server/plugins/register-pt.ts`.

## The rail

The rail is the only main navigation; there is no app sidebar. Every entry means "this, for the current site". Switching sites is the header switcher's job ("Sites", "New site").

| Heading | Entries |
|---|---|
| Site | Dashboard, Landing page |
| Prayer | Campaigns, Content, Stats |
| Communication | Intercessors (the CRM's contacts), Inbox, Email |
| Manage | Team, Settings |

Admin sits at the bottom, for operators only. The dashboard's links use the same groups.

The Library (the champion's personal library) is not on the rail: it is used from inside campaigns and content and reached from Your sites.

## Inside a section

- Sections with several pages use in-page tabs.
- Content, Landing page, Share, Stats and Test emails edit the campaign chosen in a shared switcher (the campaign on the site's root address by default; the browser remembers a choice until that campaign ends). A site with one campaign shows its name instead of a switcher.
- Multi-site sends are never in the rail: "Send to several sites…" is in the overflow menu of a site's Email list and on each Library template, only when the user can send on at least two sites.
- The CRM and the inbox keep their own in-page navigation. Champions never see the CRM's schema builder or permissions matrix.

Decisions: [rail-only navigation](decisions/2026-10-19-rail-only-navigation.md), [menu headings](decisions/2026-11-25-admin-menu-headings.md), [campaign switcher](decisions/2026-10-27-landing-per-campaign-and-drafts.md).
