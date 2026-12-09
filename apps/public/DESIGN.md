# Public site design rules

For anyone building pages on the public server: campaign sites, My prayer (`/my`) and the other platform-host pages. Read this before UI work in `apps/public` and follow it. The admin app follows core's `apps/admin/_layers/core/DESIGN.md` instead.

Add a rule here when a design decision is made, and a line to the decision log at the end.

## Who the pages are for

- Mostly phones, often in a second language, and often arriving from an email link. Controls are touch-sized, keyboard focus is visible, and text and controls meet AA contrast (4.5:1) in light and dark.
- Every page works in light and dark mode and in right-to-left languages.
- A campaign site has one accent: the champion's colour (`--ui-primary`, set per site for light and dark). Platform pages use the Prayer.Tools orange.

## Containers

- **Content sits in a container, never loose on the page.** Each group of text and controls is a `SectionCard` (`app/components/SectionCard.vue`): the title in its header, optional `#badge` and `#actions`, the content in the body (`py-5` for padding), and an optional `#footer`.
- The page background holds only the page heading, notices and the cards.
- This includes pages with a single action, like the pages emailed links open: the explanation and the button go in one card.
- A site page that is only one card uses `PageCard` (`app/components/PageCard.vue`): a `max-w-lg` column with a `SectionCard` whose title is the page's `h1`. Don't put a separate heading above it that repeats the card's title.
- A card for something finished or ended uses `muted`.

## Page layout

- **Campaign site pages** sit inside the site shell, in a centred column (`max-w-5xl mx-auto px-4 py-8 sm:py-10`, narrower for reading pages).
- **Platform pages** (My prayer and the pages its links open) use the `platform-page` wrapper with `PlatformHeader` and `PlatformFooter`, a `max-w-4xl` column, and the My prayer heading: the short orange bar above a `text-3xl sm:text-4xl font-semibold tracking-tight` title. A page that belongs to My prayer, such as a sign-in confirmation, keeps the "My prayer" heading and puts its own title on the card. A card with a single form or action is `max-w-lg`.
- Every page sets its document title with `useHead`: the page's own part, then `· <site name>` or `· Prayer.Tools`.

## Colours and dark mode

- Use `bg-white`, `text-stone-*`, `border-stone-*` and `bg-stone-*`. `app/assets/css/dark-theme.css` maps them to the dark palette, so they work in both modes. A colour outside these needs its own `.dark` rule in that file.
- Buttons take the site's colour through Nuxt UI's `primary`. The text on a solid primary button is `--ui-text-inverted`, which campaign sites set from the brand's on-colour so it stays readable when a champion picks a light colour.

## Buttons

- One solid primary button per card: the action the card is for. Give it an icon.
- Secondary actions are `variant="outline"`. Quiet row actions (download, unsubscribe) are `variant="ghost"` or `"link"` with `color="neutral"`.
- Destructive actions are `color="error"` and confirm in a modal first.
- Icons that point a direction (arrows, back) get `rtl:rotate-180` (through `:ui` for a button's icon).

## Words

- All interface text is translated in every language in `i18n/locales/`; a new string goes into all of them.
- Body text says something the title doesn't. No line that repeats the heading.
- When the page asks for an unexpected step (check your email, press a button), say why in one sentence and whether it happens again.
- Notices at the top of a page are a soft `UAlert` with a title; one that needs the reason too adds a `description`.

## Pages that emailed links open

- Opening the link (a GET, which mail scanners also do) changes nothing. The page explains what will happen and a button sends the POST that does it.
- When the browser that started the request opens the link, the page may finish it at once without the button (see the sign-in confirmation's `pt_identity_link` cookie).

## Not yet following these rules

- Dark mode on platform pages: white text on the dark-mode orange button falls below 4.5:1.

## Decision log

Newest first. One line each: the date, the decision, and where it shows.

- 2026-12-09: The home page links to My prayer as "My prayer times" (header, hero, footer), so visitors see it is the campaigns they signed up to pray for, not ones they lead; the My prayer intro says the same.
- 2026-12-08: Single-card site pages (unsubscribe, stop reminders, start again, link expired, not found, archived) use `PageCard`; their main buttons carry icons and their extra links are buttons.
- 2026-12-08: Sign-in confirmation page (`ConfirmIdentityView`) uses the My prayer heading with the action in a `SectionCard`; the email-check notice after Google / Apple sign-in explains why the email is needed and that it happens once.
- 2026-11-17: `SectionCard` is the container for content on public pages, starting with the manage page; solid buttons stay readable in dark mode through `--ui-text-inverted`.
