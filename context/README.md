# context

What we know about this project and why it is the way it is: the living docs that state how things are now, and dated decisions that record how they got that way. Agents read this index before working.

## Living docs

| Doc | What it owns |
|---|---|
| [hosting.md](hosting.md) | How production is hosted: droplet, database, connections, Cloudflare, mail, size, monitoring. |
| [admin-navigation.md](admin-navigation.md) | The admin app's rail and in-section navigation. |
| [email-series.md](email-series.md) | The email series for intercessors and champions: who gets which, when each email goes out, stopping, and the writing guidelines. |
| [dev-context.md](dev-context.md) | Conventions and local environment: layout, scripts, local setup, RLS and scopes, standing rules. |
| [USE_CASES.md](USE_CASES.md) | Who prayer.tools is for and what each of them needs to do, with what is not built or still open. |
| [features/](features/) | How built features work, with links to their code. `features/prayer-content/` covers the prayer page, Amen, group prayer, praying now and sharing; `features/staff-org-email.md` the staff org's email audiences and consent purposes; `features/platform-pages.md` prayer.tools' own public pages: home, About, prayer insight, give with its contact form, and Ramadan. |
| [mobile-app/todos.md](mobile-app/todos.md) | What the use cases expect of the mobile app that this repo's side can't do yet. |
| [screenshots/](screenshots/) | Reference screenshots of past UI work. |

## Plans

[plans/](plans/README.md) holds the plans, named `YYYY-MM-DD-<topic>.md` for the day each was written: goals, architecture, admin app, public server, campaign setup, libraries, analytics, hosting, migration from WordPress, mobile app. Start at `plans/README.md`. A plan says what was intended and why; it changes while its work is ahead of the code, and is kept as written once built. Changes after that are decisions, and the current behaviour goes into a living doc above. Where no living doc covers an area yet, its plan is the closest description, and the root README lists where the build differs. `plans/ideas.md` is the running list of ideas not yet planned.

## Decisions

[decisions/](decisions/) holds one file per decision, named `YYYY-MM-DD-<slug>.md`: what was decided, why, what was ruled out, and what is still open. A file is kept only for a choice between real alternatives, with a reason someone could get wrong without it; smaller UI choices go to the decision logs in the `DESIGN.md` files. A decision that reverses an earlier one marks the earlier file `superseded`. When a decision changes a current rule, the living doc that owns the rule is updated too.

Decisions dated before 2026-12-09 were reconstructed from session notes and conversations, not written when the choice was made. Where a reason is Corsac's own, it says so; other reasons are Claude's, as accepted at the time.

Read these first: they shape the whole system.

- [A site is a Nuxtinator org](decisions/2026-09-28-org-is-site.md)
- [One org per request](decisions/2026-10-19-one-org-per-request.md)
- [Admin app, separate public server, worker](decisions/2026-09-24-nuxtinator-admin-and-separate-public-server.md)
- [Commitments are rules, never future rows](decisions/2026-09-24-commitments-are-rules.md)
- [Every person is a user account](decisions/2026-10-28-every-person-a-user-account.md)
- [A campaign is four setup answers](decisions/2026-09-25-campaign-setup-answers.md)
- [All mail goes through the mail kernel](decisions/2026-11-17-mail-kernel.md)
- [Layers follow released tags](decisions/2026-11-03-layers-follow-released-tags.md)
- [Hosting on a droplet](decisions/2026-12-01-hosting-on-a-droplet.md)
- [How this folder works](decisions/2026-12-09-context-folder.md)

## Elsewhere in the repo

| Doc | What it covers |
|---|---|
| [../AGENTS.md](../AGENTS.md) | Rules for AI agents: commands, architecture, tenancy, conventions. Claude Code and other AI tools read it directly. |
| [../README.md](../README.md) | Layout, local setup, and where the build differs from the plans. |
| [../apps/public/DESIGN.md](../apps/public/DESIGN.md) | Public site design rules and their decision log. |
| [../apps/admin/apps/prayertools/DESIGN.md](../apps/admin/apps/prayertools/DESIGN.md) | prayer.tools admin screen rules (wizard, landing editor, libraries, email, images) and their decision log. |
| `apps/admin/_layers/core/DESIGN.md` | Admin UI rules from Nuxtinator core (fetched by `bun run setup`). |
| [../apps/mobile/AGENTS.md](../apps/mobile/AGENTS.md), [../apps/mobile/README.md](../apps/mobile/README.md), [../apps/mobile/docs/](../apps/mobile/docs/) | Mobile app code style, running and theming, plan and data layer. |
| [../deploy/UPDATING.md](../deploy/UPDATING.md) | How to update the production server (Ubuntu packages, Docker, Caddy, reboots). |
| [../scripts/load/README.md](../scripts/load/README.md) | Load testing. |
