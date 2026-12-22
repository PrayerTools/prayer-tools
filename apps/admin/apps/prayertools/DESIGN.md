# Admin design rules (prayer.tools screens)

For anyone building prayer.tools' own admin screens: the site setup and campaign wizards, the landing editor, content and libraries, email, and site settings. Core's `apps/admin/_layers/core/DESIGN.md` comes first; this file adds prayer.tools' rules and records where it departs from core on purpose. Navigation is in [context/admin-navigation.md](../../../../context/admin-navigation.md).

Add a rule here when a design decision is made, and a line to the decision log at the end.

## Setup wizard

- **Start:** "How do you want to start?" shows template cards (pills say what each fills in), then "Blank campaign" after an "or". Nothing is preselected. A blank campaign that looks like Ramadan gets a nudge, and dated blanks that overlap Ramadan get Ramadan guides suggested. Switching template replaces only the names a template filled in.
- **Stages:** Start (site onboarding only), Landing page, Prayer content, About page, Publish, shown as a stepper. There is no link preview stage: until a campaign has its own description, search results, shared links, the app and the directory show the opening of "Why we pray" (about 160 characters), else the subtitle, as the page shows them; this is worked out when shown, never stored, and the checklist asks for a description only when "Why we pray" is hidden. Choosing how to start creates the campaign with the template's answers, so the preview has a page; a dated campaign the template gives no dates starts tomorrow for the template's length or 30 days until the champion sets them.
- **Landing page walk-through:** the questions go from the top of the page down, beside the live page, with what each answer changes outlined there: campaign name, header image, color, logo, languages, subtitle, then each section, one stop each. The campaign type, dates, timezone (right under the dates) and goal are asked at the signup section; the progress section above it says the goal is chosen there. The About section's text is written here too. Languages come before the first text so the rest can be written per language. On a site's later campaigns the color, logo and languages start ticked. Each question's save status sits beside its Done button, so nothing moves under the cursor.
- **Goal step:** no goal is recommended or preselected; the template's goal waits for the champion's choice until the walk-through passes the signup section. The order is "Amount of prayer", "Number of people", 24/7. The prayer target is entered as hours per day. Defaults come from `DEFAULT_GOAL_TARGET` (100 people; 1,500 minutes, so it doesn't read as 24/7) and are stored only when changed. Switching goal resets the target; "track time" is on by default. A reason line sits under the question, unlike core's rule.
- **Content doesn't block publishing:** prayer content is `important`, not `required`. It shows a red "(missing)", but the campaign can still be published. "Write my own content" comes first and is the default; its library is created on Continue, not on click.
- **One question open at a time** in the landing walk-through and the About page stage: the others show as ticked chips or headings, and Done saves and opens the next. "Next up" on the landing page waits for a goal. The standalone pages keep everything open.
- **The wizard never links out**, except to write prayer content: the checklist's prayer content items open the content editor. Steps say where something can be done after setup. A tester looped between a link out and the checklist.
- **Autosave:** the inline steps and the landing editor autosave, and changing step saves what's waiting first. Autosave doesn't refetch (that would drop text typed during the save), and nothing saves until the loaded state is marked, so loading template text never triggers a save. Creating a campaign stays a button, and the Look and sharing rows keep Save / Cancel. This departs on purpose from core's SaveBar rule for forms.

## Names

- Campaign and site names have no hard length limit. Past 50 characters the name field shows a help line with the count and that shorter names read best; the public hero shrinks long names to fit.

## Landing editor

- The selected section is yellow (amber-400) on both sides, in light and dark: a ring around its block in the editor and an outline in the preview, around the whole section or, for a part such as the title or the subtitle, just outside it with a glow. Hovering a section in the preview outlines it in the same yellow, dashed. Empty parts and sections show as dashed placeholders that only the editor's preview shows.
- Translation is done by switching the page language: field labels name the language ("Subtitle (French)"). The per-field "Translations (n/m)" expander is removed here only. On wide screens the language switcher sits in the preview's sticky toolbar.

## Content and libraries

- **Catalog:** libraries have a series and edition, and only the newest edition shows ("Show N earlier editions"). Ranking is template fit, then coverage of the site's languages, then closest length. The top result sits in a "Best match" box with its reason. Seasonal (Ramadan) libraries are never the best match elsewhere. The preview opens on Details.
- **Libraries card:** Prayer content's "Libraries shown every day" card sits at the top of the right column whenever the person can write content, even with one library, with "Add a library" in its footer. Reorder arrows show only with two or more; the explanation is behind an (i).
- **My Libraries** lists only the champion's own and shared libraries, with one line under the heading saying what they are for. This departs on purpose from core's no-intro rule: the tab had no explanation and was confused with the catalog.
- **Add to a campaign** on a library's page picks a site (starting on the header's site) and a campaign; campaigns that have ended or already show the library are left out. Hints say when the campaign's rhythm or length differs from the library, and a warning shows when nothing in it is published.
- **One word:** the admin says "library", never "prayer guide" or "section".
- **Images in the editor** resize by dragging a corner, as in the email editor; the width shows on the public site and in emails. To put text beside an image, select it and choose Columns: it moves into the first column with the cursor in the next one.
- **Scripture lookup** defaults to BSB. Empty or identical-verse replies (translations Biblica withdrew) show a polite message suggesting BSB or pasting the text. The translation field stays free text, so custom labels and pasted NIV keep working.

## Email

- The audience picker shows one card per campaign, then the update opt-ins, waiting lists and custom consents, and each person is emailed once. "Everyone / current / past campaigns" was confusing.
- All email settings are one form in the Email page's Settings tab, for site owners: the header and footer card, then who emails come from (from name, address, reply-to, signature), beside a live preview of the welcome email in a chosen site language. Site settings has no Email tab.
- The header defaults to the logo with the name beside it; the layout cards are logo beside the name, logo above it, logo only, name only. The name in the header defaults to the site name, the logo to the site logo, and the colour is always the site colour.
- The footer is small print in each site language, shown above the "why you're receiving this" line.

## Images

- One stored upload (rotated, at most 1600px WebP), cropped per use: the logo is a freeform PNG crop, the share image a 1200×630 JPEG, and the hero keeps a focal point dragged in a wide-and-phone frame. The source and crop rectangle are kept for re-cropping.
- Alt text is optional for the header image, logo and share image, with a hint to leave it empty when the image is decorative. It stays required for content, custom-section and library images.
- On a site, the image picker lists the site's image library, shared by its team, and uploads go into it. On pages outside a site (prayer libraries, blocks, the staff's email) it only uploads.
- The Images page (under Site) archives and restores images; there is no delete. The image panel's Save and Archive sit under the fields, because the feedback button covers the bottom right of a panel's footer.

## Your sites

- A site whose team you aren't on says so on its dashboard, not "isn't a prayer campaign site". Host admins get "Open for support" there (joins the team as an owner, logged), the same support access as Admin → Sites.
- An owner can delete a draft site from its card's ⋯ menu, after a confirm dialog; published and archived sites are deleted only from Settings → Status, where the site address must be typed. A tester looked for delete on the list and didn't find the Settings row.

## Team

- The Team page lists every role with what it can do, under the members, so people can choose a role without opening the invite dialog. The wording comes from the role descriptions the invite dialog shows. A tester asked for the roles to be defined.

## Site address

- Site settings → General shows the site address with a Change button for owners; it opens a modal with the live availability check from the new-site form. Once anyone has signed up or asked to hear when the campaign runs again, confirmed or not, the modal says how many and the address can't change, since emails link to it. The availability check treats the site's own sending address as free. A tester looked in Settings for a way to rename the site's link and didn't find one.

## Colours

- A random brand colour never picks slate: in dark mode it turns grey and buttons look disabled. Champions can still choose it.

## Decision log

Newest first. One line each: the date, the decision, and where it shows.

- 2026-12-22: Admin → Directory rows link to the site and its dashboard in a new tab, and have a third choice, "Hide until updated": unlisted and off the review list until the site's team edits it, then back with an "Updated since you hid it" badge. All three choices stay visible as buttons, since the page is for working through a queue.
- 2026-12-22: Admin → Directory asks only about sites waiting for review whose campaign has published prayer content and is either upcoming, or active with someone signed up; every other listing is in a collapsed "Other listings" below.
- 2026-12-21: Images in the prayer content editor resize by their corners, and a selected image moves into new columns instead of being replaced by them.
- 2026-12-17: The Team page explains each role (name and what it can do) in a card under the members, with the owner rule beneath.
- 2026-12-17: Host admins see a Sites panel on staff org contacts: each site whose team the person is on, with role, status and campaigns, linking to its dashboard.
- 2026-12-17: Opening a site you aren't on says so, and offers host admins "Open for support" on the dashboard.
- 2026-12-17: The site address locks on any signup or notify-me request, confirmed or not; the change-address modal's availability check treats the site's own sending address as free.
- 2026-12-17: Owners change the site address from Site settings → General (Change, modal with the availability check), only until someone signs up; old links aren't redirected.
- 2026-12-11: Email settings move to a Settings tab on the Email page with a live preview; site email headers default to the logo beside the name, with a layout, header name, logo and footer to choose; the colour stays the site's.
- 2026-12-11: Draft sites can be deleted from their card on Your sites (owners, ⋯ menu, confirm dialog).
- 2026-12-11: A soft hint past 50 characters on campaign and site names (new campaign, setup wizard, Site settings), no hard limit.
- 2026-12-11: Libraries card at the top of Prayer content; My Libraries without the catalog, with a one-line explanation; "Add to a campaign" on a library's page; "library" replaces "prayer guide" and "section".
- 2026-12-10: Images page under Site with Library and Archived views and no delete; image panel actions under the fields; the header picker's built-in group is "Built-in images".
- 2026-12-10: The About page's "Why we pray together" and "Why Prayer.Tools" can be hidden and reworded; the checklist's prayer content items open the content editor.
- 2026-12-10: Selected sections and parts are the same yellow in the editor and its preview.
- 2026-12-10: The setup wizard walks the landing page from the top down beside the live page; type, dates and goal at the signup section; content and the About page after. Link previews fall back to "Why we pray", so the wizard has no link preview stage.
- 2026-12-08: Random brand colours never pick slate; alt text optional for decorative images (header, logo, share image).
- 2026-12-07: The setup wizard never links out; own content's status and Remove sit under "Write my own content".
- 2026-12-04: Template picker with "Blank campaign" after an "or"; Scripture lookup defaults to BSB.
- 2026-12-01: One open section at a time in the wizard's Look and Landing steps.
- 2026-11-25: Goal step order and hours-per-day target; autosave in the wizard and landing editor; landing fields follow the page language switcher; image cropping per use; admin menu grouped under Site, Prayer, Communication, Manage.
- 2026-11-16: Email audiences shown per campaign.
- 2026-11-03: Library catalog ranking with a "Best match".
- 2026-10-28: Missing prayer content doesn't block publishing.
