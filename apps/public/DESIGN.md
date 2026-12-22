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
- Platform pages made for reading (About, prayer insight) are the exception: `PlatformArticle` sets long text directly on the page, under a dark title band that continues the header, with thin lines or numbers between items instead of cards.

## Page layout

- **Campaign site pages** sit inside the site shell, in a centred column (`max-w-5xl mx-auto px-4 py-8 sm:py-10`, narrower for reading pages).
- **Platform pages** (My prayer and the pages its links open) use the `platform-page` wrapper with `PlatformHeader` and `PlatformFooter`, a `max-w-4xl` column, and the My prayer heading: the short orange bar above a `text-3xl sm:text-4xl font-semibold tracking-tight` title. A page that belongs to My prayer, such as a sign-in confirmation, keeps the "My prayer" heading and puts its own title on the card. A card with a single form or action is `max-w-lg`.
- Every page sets its document title with `useHead`: the page's own part, then `· <site name>` or `· Prayer.Tools`.

## Colours and dark mode

- Pages follow the system colour scheme (light when unknown). On campaign sites the toggle is the last item in the site menu, saved per browser. Platform pages have no toggle and always follow the device.
- Use `bg-white`, `text-stone-*`, `border-stone-*` and `bg-stone-*`. `app/assets/css/dark-theme.css` maps them to the dark palette, so they work in both modes. A colour outside these needs its own `.dark` rule in that file. Opacity variants (`bg-white/60`) aren't mapped and stay light, so fade with `opacity-*`. Placeholders use `bg-stone-200`, because `bg-stone-100` becomes the card colour in dark mode. Modals on platform pages use `:portal="false"` to keep the orange.
- The light and dark primary colours are both rendered as CSS variables and the `.dark` class picks one. Never compute markup from `useColorMode()` during server rendering: dark-mode visitors get a hydration mismatch that Vue doesn't repair in production.
- Buttons take the site's colour through Nuxt UI's `primary`. The text on a solid primary button is `--ui-text-inverted`, which campaign sites set from the brand's on-colour so it stays readable when a champion picks a light colour.

## Buttons

- One solid primary button per card: the action the card is for. Give it an icon.
- Secondary actions are `variant="outline"`. Quiet row actions (download, unsubscribe) are `variant="ghost"` or `"link"` with `color="neutral"`.
- Destructive actions are `color="error"` and confirm in a modal first.
- Icons that point a direction (arrows, back) get `rtl:rotate-180` (through `:ui` for a button's icon).

## Direction

- The page's `dir` follows the interface language. Champion-written text (content, title, subtitle, headings, site name) gets `dir="auto"`, so it runs in its own direction.

## Words

- All interface text is translated in every language in `i18n/locales/`; a new string goes into all of them. The exceptions are the platform host's legal, give, Ramadan, About and prayer insight pages, which are in English only.
- Body text says something the title doesn't. No line that repeats the heading.
- When the page asks for an unexpected step (check your email, press a button), say why in one sentence and whether it happens again.
- Date ranges come from an i18n string, not `Intl.DateTimeFormat.formatRange`, whose whitespace differs between server and browser.
- Notices at the top of a page are a soft `UAlert` with a title; one that needs the reason too adds a `description`.

## Landing page and prayer page

- The hero heading is the campaign name (the site name only when there is no campaign), with no eyebrow line; the subtitle is its own field. The photo credit sits behind an info button (a popover on tap or keyboard). The hero has one action, "Sign up to pray" or "Manage my prayer times". About lives in the footer and menu.
- The hero heading (`HeroTitle`) sizes itself from the name's length and the hero's width: one line down to a minimum (24px on phones, 30px on desktop), then balanced wrapping. The size comes from a character count rendered on the server, so nothing jumps on load.
- The header has an icon menu, share and the account menu ("Manage this campaign" for team members).
- Sections after the hero are full-width bands alternating between two tones, the signup band included. Section headings are centred with `LandingHeading`; prayer text stays start-aligned.
- Dates, goal and count sit in an "Our progress" section, not in the hero. It says "people committed to pray" (not "praying", which is the live count), and is hidden for start-anytime campaigns, which have no shared dates or target. Ongoing campaigns also show how many have signed up since the start, when that is bigger.
- A campaign that runs on one day never asks how often. 24/7 campaigns sign up in 2 steps (the length and that day's slots together, then contact info); the others ask only for a time. Prayer times then show their date, on the manage page, on My prayer and in emails, instead of "Every day".
- "Why we pray" shows only text the champion wrote; there is no default. The About section holds the campaign's about text.
- Content below the fold rises into view as it is scrolled to (`v-reveal`). Nothing is hidden without JavaScript, with reduced motion, in print, or in the editor preview.
- The prayer page is one centred `max-w-3xl` column with nothing beside the prayer. The day header matches the card, Amen is centred in the card footer, and the reminder and share cards follow below. Entry labels follow the cadence (Day / Week / Month N).
- The prayer timer shows whole minutes, a ring that fills, and four dots that light up in turn over 10 seconds: a number changing every second distracts, and a display that changes rarely looks stopped.

## Pages that emailed links open

- Opening the link (a GET, which mail scanners also do) changes nothing. The page explains what will happen and a button sends the POST that does it.
- When the browser that started the request opens the link, the page may finish it at once without the button (see the sign-in confirmation's `pt_identity_link` cookie).

## Not yet following these rules

- Dark mode on platform pages: white text on the dark-mode orange button falls below 4.5:1.

## Decision log

Newest first. One line each: the date, the decision, and where it shows.

- 2026-12-22: One-day campaigns have their own signup, without "How often?", because a daily time makes no sense for one day; 24/7 ones save the picked slots, so a pick from another time zone falls within the campaign's day.
- 2026-12-22: About and prayer insight set their text directly on the page (`PlatformArticle`), because long text in cards read as grey boxes. Prayer insight keeps a list of its elements beside the text on wide screens and an "On this page" menu on phones.
- 2026-12-22: Highlighted options in the platform pages' select lists get a tinted background, not the focus outline, which drew a box inside the list (Ramadan map, contact form).
- 2026-12-22: Every Ramadan page with campaigns has a map shaded by campaigns per country, with a country list that does the same as clicking, and a "See the map" button at the top. Phones start on Africa and Asia.
- 2026-12-22: Prayer.Tools' own pages have no light/dark toggle; they follow the device, and a choice saved earlier is cleared.
- 2026-12-22: The home page heading is "Strategic Prayer for Multiplying Obedient Disciples", the old site's line, so returning champions recognise it; for now, until the home page is rethought. "Sign in" there is "Manage campaigns", since it is for champions. The Ramadan button has its own row under the two main buttons.
- 2026-12-22: The give page's gift card is `max-w-lg` while choosing an amount and widens to the page column when the payment form opens, so its fields sit in two columns; a "Loading" line shows until the form is ready.
- 2026-12-22: The Ramadan pages list campaigns in one table (campaign, coverage, time committed); a campaign whose site is gone is plain text. Year buttons sit under the heading, with the invitation to start a campaign for the next Ramadan first.
- 2026-12-11: The hero's campaign name shrinks to stay on one line, down to a minimum, then wraps (landing and ended pages).
- 2026-12-09: The home page links to My prayer as "My prayer times" (header, hero, footer), so visitors see it is the campaigns they signed up to pray for, not ones they lead; the My prayer intro says the same.
- 2026-12-09: Recorded from earlier work: hero with the campaign name and one action; header with menu, share and account; the prayer page as one centred column; system colour scheme with the toggle in the site menu; `dir` follows the interface language and champion text uses `dir="auto"`; the not-started page shows a dashed skeleton with "Starting <date>"; the custom-domain sign-in confirmation is a modal.
- 2026-12-08: Single-card site pages (unsubscribe, stop reminders, start again, link expired, not found, archived) use `PageCard`; their main buttons carry icons and their extra links are buttons.
- 2026-12-08: Sign-in confirmation page (`ConfirmIdentityView`) uses the My prayer heading with the action in a `SectionCard`; the email-check notice after Google / Apple sign-in explains why the email is needed and that it happens once.
- 2026-12-04: 24/7 signup is a 3-step wizard: slots filtered by time of day with counts (covered slots stay pickable), and a reminder two hours before each time without asking; other goals keep the two-column form.
- 2026-12-03: Public site and emails in 26 languages (the old plugin's set), machine-translated and awaiting native review; page `dir` follows the interface language.
- 2026-12-02: Signing in from a platform-owned legacy domain hands off without asking; custom domains the person hasn't joined ask in a modal showing the address and the read-only name and email.
- 2026-11-30: "Admin sign-in" in the footer, and `/admin`, `/wp-admin` and `/wp-login.php` on a site, go to that site's admin. The link preview image is the campaign's share image, else the hero, never the logo; the logo keeps any shape.
- 2026-11-24: Landing page from the front-end review: "Our progress" section, alternating bands, scroll-reveal, "Why we pray" only from the champion's text; prayer timer on the prayer page; both primary colours rendered as CSS variables.
- 2026-11-18: Content keeps its stored text and highlight colours, and the public site clamps their lightness per theme so they stay readable in light and dark.
- 2026-11-17: `SectionCard` is the container for content on public pages, starting with the manage page; solid buttons stay readable in dark mode through `--ui-text-inverted`.
- 2026-11-17: Signup and add-times confirmation links land on the campaign's manage page with a banner, Pray link, calendar and share prompt, not on an "email verified" page.
- 2026-10-23: The hero is a full-width image behind the title with an 80% brand tint, chosen from suggestions per template; no image means plain brand colour. 24/7 campaigns need an end date (an open-ended grid can't be filled); slots are 5–60 minutes (15 by default) and signup uses a "Times that need someone" list, then a 24-hour grid.
