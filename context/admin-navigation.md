# Admin navigation

How the admin app (`app.prayer.tools`) is navigated. Registered in `apps/admin/apps/prayertools/server/plugins/register-pt.ts`.

## The rail

The rail is the only main navigation; there is no app sidebar. It starts with "Your sites" (church icon, `/orgs`) on every page, core's launcher relabelled in `apps/admin/app/app.config.ts`, then a divider before the site's entries. Every site entry means "this, for the current site". Switching sites is the header switcher's job ("Sites", "New site").

The rail opens with names showing (`rail.expanded: true`), because people don't know the icons; a browser's saved choice wins.

| Heading | Entries |
|---|---|
| Site | Dashboard, Landing page, Images |
| Prayer | Campaigns, Content, Stats |
| Communication | Intercessors (the CRM's contacts), Inbox, Email |
| Manage | Team, Settings |

Admin sits at the bottom, for operators only. The dashboard's links use the same groups.

The Library (the champion's personal library) is not on the rail: it is used from inside campaigns and content and reached from Your sites.

## Search

The "Search…" box (⌘K / Ctrl+K) finds sites, campaigns across sites, and the current site's pages, tabs and settings, filtered by permission. The index is in code (`apps/admin/apps/prayertools/app/utils/pt-site-search.ts`): a new page or setting must be added there. Results open the page and tab but don't scroll to the field.

## Inside a section

- Sections with several pages use in-page tabs.
- Content, Landing page, Share, Stats and Test emails edit the campaign chosen in a shared switcher (the campaign on the site's root address by default; the browser remembers a choice until that campaign ends). A site with one campaign shows its name instead of a switcher.
- Content has two tabs: Prayer content (the campaign's libraries and its days) and My Libraries (the champion's own and shared prayer libraries, usable on any site and not tied to the open one). The platform catalog is browsed only from Prayer content's "Add a library"; a library's own page adds it to a campaign on any site where the champion writes content. See [My Libraries holds only yours](decisions/2026-12-11-my-libraries-holds-only-yours.md).
- Multi-site sends are never in the rail: "Send to several sites…" is in the overflow menu of a site's Email list and on each Library template, only when the user can send on at least two sites.
- The CRM and the inbox keep their own in-page navigation. Champions never see the CRM's schema builder or permissions matrix.

Decisions behind it: [one org per request](decisions/2026-10-19-one-org-per-request.md), [campaign switcher](decisions/2026-10-27-landing-per-campaign-and-drafts.md). Menu headings and other admin UI choices: [apps/admin/apps/prayertools/DESIGN.md](../apps/admin/apps/prayertools/DESIGN.md).
