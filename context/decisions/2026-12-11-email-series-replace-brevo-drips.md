# Prayer.Tools sends its own email series in place of the Brevo drips

**Date:** 2026-12-11
**Status:** accepted

## Decision

- Prayer.Tools sends four email series itself: general and Ramadan, for intercessors and for champions. A Ramadan campaign's series replaces the general one. The Brevo automations for Ramadan are turned off at launch. How they work now is in [email-series.md](../email-series.md).
- Intercessor series come from the site, with their own stop link. Champion series come from Prayer.Tools (the staff org) and go to the site's owner, and also to whoever created the campaign when that's someone else.
- Each series has its own opt-out (`intercessor_series`, `champion_series`), separate from site updates and Updates for champions.
- The series, their timing and their text are defined in code and translated through the email translation files. Champions see their intercessors' series read-only, with previews, on an Email series tab; staff see the champion series in the staff org.
- Each email is timed from joining, or from the campaign's start or end. Late joiners catch up one a day, and some emails are lead-up only. Emails go out at 9am local time, at most one a day per person across every series and site.
- An email is tracked by its id, so nobody gets the same email twice, even from two sites. Ramadan emails repeat once per Ramadan.
- These series don't mention Prayer.Global or Gospel Ambition. That goes in a separate Prayer.Tools series, for people who opt in to News from Prayer.Tools, built later.
- Photos are kept in the repo and served by the public server.
- The mobile app is left out until the app exists.

## Why

- Corsac: the rebuild sends the drips directly from Prayer.Tools instead of through Brevo, and Ramadan champions and intercessors get their own series.
- Corsac: defining the series in code makes translating into 20-some languages much easier. Letting champions choose, edit and add their own emails can come in a later version.
- Corsac: tracking code emails by id, so the same id is never sent twice, keeps that later version workable.
- Corsac: the series sent to champions and intercessors shouldn't talk about Prayer.Global and Gospel Ambition; a separate Prayer.Tools series does that for people who check the News box.
- Claude's argument, accepted: timing emails from the campaign's dates fits Ramadan, where people join anywhere from six weeks before to partway through. Counting only from joining would send "what to expect" weeks early to some and after they had started to others.
- Claude's argument, accepted: a separate opt-out for the champion series, because it is setup help for a campaign just created, while Updates for champions is staff news; someone may want one and not the other.
- Claude's argument, accepted: photos in the repo change and get reviewed together with the text that uses them, and previews work locally without bucket keys.

## Ruled out

- Keeping the Brevo automations (see Why). They also depended on the CRM's list sync, and none was pointed at the Ramadan 2027 lists.
- Counting every email from the joining day only, as Brevo did.
- Champion-editable series in the first version.
- Sending the champion series under Updates for champions.

## Open

- Translations of the series into the other languages, once the English is settled.
- The Prayer.Tools series for people who opt in to News from Prayer.Tools.
