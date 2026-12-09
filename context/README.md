# context

What we know about this project and why it is the way it is: the living docs that state how things are now, and dated decisions that record how they got that way. Agents read this index before working.

## Living docs

| Doc | What it owns |
|---|---|
| [hosting.md](hosting.md) | How production is hosted: droplet, database, connections, Cloudflare, mail, size, monitoring. |
| [admin-navigation.md](admin-navigation.md) | The admin app's rail and in-section navigation. |
| [dev-context.md](dev-context.md) | Conventions and local environment: layout, scripts, local setup, RLS and scopes, standing rules. |
| [USE_CASES.md](USE_CASES.md) | Who prayer.tools is for and what each of them needs to do, with what is not built or still open. |
| [features/](features/) | How built features work, with links to their code. `features/prayer-content/` covers the prayer page, Amen, group prayer, praying now and sharing. |
| [mobile-app/todos.md](mobile-app/todos.md) | What the use cases expect of the mobile app that this repo's side can't do yet. |
| [screenshots/](screenshots/) | Reference screenshots of past UI work. |

## Plans

[plans/](plans/README.md) holds the plans, named `YYYY-MM-DD-<topic>.md` for the day each was written: goals, architecture, admin app, public server, campaign setup, libraries, analytics, hosting, migration from WordPress, mobile app. Start at `plans/README.md`. A plan says what was intended and why; it changes while its work is ahead of the code, and is kept as written once built. Changes after that are decisions, and the current behaviour goes into a living doc above. Where no living doc covers an area yet, its plan is the closest description, and the root README lists where the build differs. `plans/ideas.md` is the running list of ideas not yet planned.

## Decisions

[decisions/](decisions/) holds one file per decision, named `YYYY-MM-DD-<slug>.md`: what was decided, why, what was ruled out, and what is still open. A decision that reverses an earlier one marks the earlier file `superseded`. When a decision changes a current rule, the living doc that owns the rule is updated too.

## Elsewhere in the repo

| Doc | What it covers |
|---|---|
| [../AGENTS.md](../AGENTS.md) | Rules for AI agents: commands, architecture, tenancy, conventions. Claude Code and other AI tools read it directly. |
| [../README.md](../README.md) | Layout, local setup, and where the build differs from the plans. |
| [../apps/public/DESIGN.md](../apps/public/DESIGN.md) | Public site design rules and their decision log. |
| `apps/admin/_layers/core/DESIGN.md` | Admin UI rules from Nuxtinator core (fetched by `bun run setup`). |
| [../apps/mobile/AGENTS.md](../apps/mobile/AGENTS.md), [../apps/mobile/README.md](../apps/mobile/README.md), [../apps/mobile/docs/](../apps/mobile/docs/) | Mobile app code style, running and theming, plan and data layer. |
| [../deploy/UPDATING.md](../deploy/UPDATING.md) | How to update the production server (Ubuntu packages, Docker, Caddy, reboots). |
| [../scripts/load/README.md](../scripts/load/README.md) | Load testing. |
