# Email series

Short runs of teaching emails that Prayer.Tools sends on its own, in place of the Brevo drip campaigns. The series and their timing are in [series.ts](../packages/shared/src/email/series.ts), the English text in [i18n/email-series.ts](../packages/shared/src/i18n/email-series.ts) and the other 25 languages in [i18n/series/](../packages/shared/src/i18n/series/), and the sending in the worker's [series.ts](../apps/worker/src/series.ts). Admins see each series, when every email goes out and a preview under **Marketing › Email series**.

Why it works this way: [Prayer.Tools sends its own series](decisions/2026-12-11-email-series-replace-brevo-drips.md), [Ramadan champion emails timed from creation](decisions/2026-12-17-ramadan-champion-emails-timed-from-creation.md), [goal-only text](decisions/2026-12-17-goal-only-text-in-series-emails.md), [invite buttons open the share popup](decisions/2026-12-17-invite-links-open-the-share-popup.md).

## The four series

| Series | Who gets it | Sent from | Starts when |
|---|---|---|---|
| General intercessor | People who sign up to pray | The site | The site's welcome email goes out |
| Ramadan intercessor | People who sign up to pray in a Ramadan campaign | The site | The site's welcome email goes out |
| General champion | People who create a campaign | Prayer.Tools (the staff org) | The campaign is created |
| Ramadan champion | People who create a Ramadan campaign | Prayer.Tools (the staff org) | The campaign is created |

A campaign is a Ramadan campaign when it uses the Ramadan template; its dates decide which Ramadan. Its series replaces the general one: a general series still running for someone stops when they start the Ramadan series for the same role.

## When emails go out

- Each email is timed from the day the person joined (or created the campaign), or a number of days before or after the campaign's start or end date.
- An email timed from a date the campaign doesn't have (a campaign that starts anytime, or never ends) goes out a set number of days after joining instead, or is skipped if it has no such fallback.
- Some emails only make sense before the campaign starts; people who join after the start skip them.
- Some emails need more time before the start: they are skipped unless the person joined more than a set number of days before it. Ramadan champions only get "Who else could champion a Ramadan campaign?" if they create the campaign more than 2 weeks before Ramadan.
- Emails go out at 9am local time: the intercessor's own time zone, or the campaign's for champions.
- At most one series email a day to a person, across every series and site.
- Intercessors get the site's welcome email on the day they join, so their series starts the next day at the earliest.
- People who join late catch up: emails whose day has passed go out one a day, in order. Catch-up drops a lead-up only email that would land on or after the start, and an email meant for before the end that would land after the campaign ended.
- A person gets each general email once ever, and each Ramadan email once per Ramadan, even across several sites. So a champion's second campaign doesn't start the general series again.
- While a site is suspended, its intercessors' emails wait. A send the mail system refuses for good skips that one email.
- Each email goes out at most once: it is marked as sent just before it is handed to the mail outbox. If the worker stops between the two, that email is lost rather than risk sending it twice. An email that fails to queue is tried again 10 minutes later.
- One worker never runs two sweeps at once. Two worker processes overlapping, as during a deploy, could rarely send the same email from two sites.

## Stopping

- Every email's footer has a link to stop the series. Intercessors stop the series of that site; champions stop the Prayer.Tools series, and can turn them back on from My prayer, which picks up where they stopped (a past year's Ramadan series stays stopped).
- Stopping is recorded as an opt-out of `intercessor_series` (in the site's CRM) or `champion_series` (in the staff org's CRM). Neither purpose is registered with the CRM, so the contact consent panel doesn't list them.
- An intercessor's series also stops when they leave the campaign or switch to app reminders. It keeps going after their own prayer period ends in a campaign where each person starts when they join. Unsubscribing from everything stops a champion's series too.
- Addresses that bounced or complained get no series email.
- A champion's series follows a campaign they still have. If its campaign is deleted, its site archived, or they leave that site, it moves to their newest other campaign in the same series (general, or the same Ramadan), and stops if there is none.
- The champion stop link doesn't expire: it can only turn the series off, and the champion can turn it back on in My prayer.

## Writing guidelines

- Each paragraph covers one idea.
- Each email has one Bible verse, from the Berean Standard Bible, one list at most, and one main action (button).
- Don't repeat the site or campaign name in the text. Ramadan emails name the site ("with Pray for Damascus this Ramadan"), never the campaign ("Ramadan 2027").
- Champions don't just invite people to pray: they help others learn to pray. That is discipleship, the heart of Prayer.Tools.
- Only say what is true. Prayer.Tools doesn't pray for each intercessor, so the emails don't say "we're praying for you".
- Write text that stays true as things change, so it never needs an edit: "If you don't see this year's content yet, it is still being prepared", not a line that names what's ready.
- Intercessor and champion series don't mention Prayer.Global or Gospel Ambition; a separate Prayer.Tools series will, for people who opt in to News from Prayer.Tools.
- An image at the top of an email shows above the greeting.
- Emails end with "— {sender}": the site's name, or Prayer.Tools for champions, unless the site has its own email signature.
- A language without its own text for an email gets that whole email in English, so one email never mixes languages.
- Translations keep the English email's fill-ins, links, photos, goal markers and blocks; a test checks each language. Names of admin pages (Content, Settings, Stats…) stay in English, because the admin is English only. Verses quote, word for word, the Bible named in `bibleName` in `LANGUAGES` (`packages/shared/src/languages.ts`): from bolls.life where it has that Bible, otherwise from eBible.org (Wolof, Azerbaijani), bibleserver.com (Turkish) or Bible.com (Urdu, Telugu, Thai, Korean). A quote that is part of a verse is the same part in every language, marked with … where it starts or ends mid-sentence.

## Text markup

Blocks are separated by blank lines.

- `## ` starts a heading, `- ` or `1. ` lines make a list, `> ` lines make a quote.
- `[button: Label]({url})` makes a centered button; a button whose link isn't available for that person is left out.
- `![Description](image:file.jpg)` shows a photo listed in `SERIES_IMAGES`, served from `apps/public/public/email-images/`.
- `**bold**` and `[links](url)` work inside text. Links go only to `http`, `https` and `mailto` addresses.
- Fill-ins such as `{name}`, `{site}` and `{manage_url}` are listed in `SeriesVars`. A filled-in name shows as written: its characters never become links or formatting.
- Blocks between a `::: goal coverage` line and a `:::` line show only to campaigns with that goal (`people`, `prayer_time` or `coverage`; list several with commas). Use them for text that only fits some goals, such as how many people 24/7 prayer takes. Champions previewing in the staff org pick the goal in the preview.

## To do

- Link "Join another campaign" in the Ramadan intercessor email "Prayer doesn't stop when Ramadan does" to the list of other campaigns once that page exists.
