# Admin design rules (prayer.tools screens)

For anyone building prayer.tools' own admin screens: the site setup and campaign wizards, the landing editor, content and libraries, email, and site settings. Core's `apps/admin/_layers/core/DESIGN.md` comes first; this file adds prayer.tools' rules and records where it departs from core on purpose. Navigation is in [context/admin-navigation.md](../../../../context/admin-navigation.md).

Add a rule here when a design decision is made, and a line to the decision log at the end.

## Setup wizard

- **Start:** "How do you want to start?" shows template cards (pills say what each fills in), then "Blank campaign" after an "or". Nothing is preselected. A blank campaign that looks like Ramadan gets a nudge, and dated blanks that overlap Ramadan get Ramadan guides suggested. Switching template replaces only the names a template filled in.
- **Goal step:** no goal is recommended or preselected. The order is "Amount of prayer", "Number of people", 24/7. The prayer target is entered as hours per day. Defaults come from `DEFAULT_GOAL_TARGET` (100 people; 1,500 minutes, so it doesn't read as 24/7) and are stored only when changed. Switching goal resets the target; "track time" is on by default. A reason line sits under the question, unlike core's rule.
- **Content doesn't block publishing:** prayer content is `important`, not `required`. It shows a red "(missing)", but the campaign can still be published. "Write my own content" comes first and is the default; its library is created on Continue, not on click.
- **One section open at a time** in the Look and Landing steps: the others show as ticked chips or headings, and Done saves and opens the next. "Next up: Publish" is always available on Landing. The standalone pages keep everything open.
- **The wizard never links out.** Steps say where something can be done after setup. A tester looped between a link out and the checklist.
- **Autosave:** the inline steps and the landing editor autosave, and changing step saves what's waiting first. Autosave doesn't refetch (that would drop text typed during the save), and nothing saves until the loaded state is marked, so loading template text never triggers a save. Creating a campaign stays a button, and the Look and sharing rows keep Save / Cancel. This departs on purpose from core's SaveBar rule for forms.

## Landing editor

- Translation is done by switching the page language: field labels name the language ("Subtitle (French)"). The per-field "Translations (n/m)" expander is removed here only. On wide screens the language switcher sits in the preview's sticky toolbar.

## Content and libraries

- **Catalog:** libraries have a series and edition, and only the newest edition shows ("Show N earlier editions"). Ranking is template fit, then coverage of the site's languages, then closest length. The top result sits in a "Best match" box with its reason. Seasonal (Ramadan) libraries are never the best match elsewhere. The preview opens on Details.
- **Scripture lookup** defaults to BSB. Empty or identical-verse replies (translations Biblica withdrew) show a polite message suggesting BSB or pasting the text. The translation field stays free text, so custom labels and pasted NIV keep working.

## Email

- The audience picker shows one card per campaign, then the update opt-ins, waiting lists and custom consents, and each person is emailed once. "Everyone / current / past campaigns" was confusing.

## Images

- One stored upload (rotated, at most 1600px WebP), cropped per use: the logo is a freeform PNG crop, the share image a 1200×630 JPEG, and the hero keeps a focal point dragged in a wide-and-phone frame. The source and crop rectangle are kept for re-cropping.
- Alt text is optional for the header image, logo and share image, with a hint to leave it empty when the image is decorative. It stays required for content, custom-section and library images.

## Colours

- A random brand colour never picks slate: in dark mode it turns grey and buttons look disabled. Champions can still choose it.

## Decision log

Newest first. One line each: the date, the decision, and where it shows.

- 2026-12-08: Random brand colours never pick slate; alt text optional for decorative images (header, logo, share image).
- 2026-12-07: The setup wizard never links out; own content's status and Remove sit under "Write my own content".
- 2026-12-04: Template picker with "Blank campaign" after an "or"; Scripture lookup defaults to BSB.
- 2026-12-01: One open section at a time in the wizard's Look and Landing steps.
- 2026-11-25: Goal step order and hours-per-day target; autosave in the wizard and landing editor; landing fields follow the page language switcher; image cropping per use; admin menu grouped under Site, Prayer, Communication, Manage.
- 2026-11-16: Email audiences shown per campaign.
- 2026-11-03: Library catalog ranking with a "Best match".
- 2026-10-28: Missing prayer content doesn't block publishing.
