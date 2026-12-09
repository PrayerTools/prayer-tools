# AGENTS.md

Guidance for AI coding agents working in this repository.

Read `context/README.md` before working: it indexes the living docs and the dated decisions in `context/decisions/`.

prayer.tools v3 ("with orgs"): every prayer site is a Nuxtinator org. Bun monorepo, Nuxt 4 + Nuxt UI 4, Postgres via Kysely. `context/plans/` holds the dated plans: what was intended when each part was designed, kept as written (start at `context/plans/README.md`). How things work now is in the living docs listed in `context/README.md`; where no living doc covers an area yet, its plan is the closest description, and `README.md` lists where the build differs from the plans or stops short. `context/dev-context.md` holds the full RLS rules and local environment notes.

This project is a re-implementation of https://github.com/DiscipleTools/disciple-tools-prayer-campaigns that was built on Disciple.Tools. 

## Purpose

The main goal of prayer.tools is **Discipleship Through Prayer**. Champions create campaigns for people groups, locations and events, usually around a cause or a goal. Prayer changes the place, and it also changes the intercessor who prays, so campaigns teach and equip intercessors through biblical, strategic prayer content. Personas and use cases are in `context/USE_CASES.md`.

## Commands

```bash
bun run setup                         # once: install, fetch Nuxtinator layers into apps/admin/_layers, install again
bun run ensure                        # refetch only layers whose locked ref moved, then bun install; dev:*, all, test and typecheck run it first
docker compose up -d --wait          # Postgres 16 + Mailpit (compose.yaml; ports from the repo-root .env)
bun run scripts/db-setup.ts <db>      # roles pt2_admin (BYPASSRLS) / pt2_app (RLS) + a database, as PG_SUPERUSER_URL
bun run dev:admin                     # admin SPA (NUXT_PORT; runs migrations on boot)
bun run dev:public -- --port <port>   # public SSR server
bun run dev:worker                    # worker (bun --watch)
bun run all                           # all three in parallel (public on 3031)
DATABASE_URL=… bun run scripts/seed-dev.ts   # sample library + sites ramadan-demo, demo-247, draft-site
DATABASE_URL=… bun run scripts/migrate.ts    # migrations without booting the admin app
bun pt --help                         # CLI for platform libraries (apps/cli): login, libraries push/pull/publish/delete

bun run test        # shared, worker (test DB), public, marketing (test DB)
bun run typecheck   # shared, public, admin (admin skips errors inside Nuxtinator layers); one app: bun run --cwd apps/<app> typecheck
bun run --cwd apps/admin lint
bun run lint:context   # docs: privacy leaks and stale links, paths, commands, identifiers (CI runs it without the identifier and doc-age checks)
bun run smoke       # e2e against running dev servers; needs ADMIN_URL, DATABASE_URL, PUBLIC_URL, ADMIN_DATABASE_URL
```

Single tests:
- shared: `cd packages/shared && npx vitest run test/schedule.test.ts -t "<name>"`
- worker: `cd apps/worker && npx vitest run test/jobs.test.ts -t "<name>"` (runs files serially against one shared test DB)
- marketing: `cd apps/admin/apps/marketing && npx vitest run test/deliver.test.ts`
- public: `cd apps/public && bun test tests/ics.test.ts` (bun's runner, not vitest)

Worker and marketing tests use the database named by `PT_TEST_DB` in the repo-root `.env`; their global setup migrates it with `scripts/migrate.ts`. Run one scheduled worker job once: `cd apps/worker && bun src/index.ts --run <name>`.

Ports come from each app's `.env`: `NUXT_PORT` for admin, `--port` for public, and `PT_SITE_BASE_HOST` / `PT_ADMIN_URL` must point at them in all three apps. Sites are `http://<slug>.localhost:<public>`, plus `api.localhost`, `go.localhost`, and `localhost:<public>/my`. Postgres 16 and Mailpit run from `compose.yaml` (`docker compose up -d --wait`); their host ports are `PT_PG_PORT` / `PT_SMTP_PORT` / `PT_MAILPIT_UI_PORT` in the repo-root `.env` (defaults 5432 / 1025 / 8025), and the apps' `.env` files must use the same ones. Mail goes to Mailpit. `PT_SECRET` must match across admin, public and worker.

## Architecture

Three processes on one Postgres, one Docker image each (`apps/<app>/Dockerfile`, built from the repo root):

- **`packages/shared`** (`@prayertools/shared`, imported as `@prayertools/shared/<file>`, e.g. `@prayertools/shared/db/scope`): all domain logic: DB types (`src/db/schema.ts`), connections and RLS scopes, campaign setup, commitment schedules and DST-exact coverage, subscriptions/signup, CRM and inbox adapters, mail streams on the Nuxtinator mail kernel (`email/mail.ts`) and email templates with email i18n, signed links, stats. Shared functions take the shared `Tx` type; the admin app casts its transaction with `ptTx()` (`apps/admin/apps/prayertools/server/utils/pt-context.ts`).
- **`apps/admin`**: Nuxtinator host (SPA). `layers.ts` lists the fetched Nuxtinator layers (core, tenancy, mail, social-auth, oauth, mcp, ai, records, crm, inbox, views, feedback), each locked to its newest released tag in `layers.lock.json` by `layers:update` and fetched into `_layers/`. **Never edit `_layers/`.** `NUXTINATOR_SOURCE_DIR` loads every layer from a local Nuxtinator checkout instead; `NUXTINATOR_<ID>_PATH` overrides one layer. Develop with `NUXTINATOR_SOURCE_DIR` set when changing Nuxtinator alongside the app. prayer.tools' own layers are globbed from `apps/admin/apps/*`:
  - `prayertools`: sites, campaigns, content, libraries, landing page, stats, domains, team, operator (`/admin/pt/*`) screens. `server/plugins/register-pt.ts` registers permissions, roles, apps, rail items and admin sections with Nuxtinator's registries.
  - `marketing`: site email, templates, multi-site sends, one-click unsubscribe. Campaign sites use the campaign host (`@prayertools/shared/marketing-host`); other orgs (the staff org) use the layer's generic host, routed in `apps/admin/server/marketing-hosts.ts`. Written to move into Nuxtinator later.
  - The admin app **owns every migration** (`apps/admin/apps/*/migrations/`). Tenancy-retrofit migrations are named `*_T<NNN>_*` and run after all regular ones.
- **`apps/public`**: Nuxt SSR with i18n (26 languages, listed in `UI_LANGUAGES` in `packages/shared/src/languages.ts`; `i18n/locales/`). `server/middleware/01.host.ts` classifies the host (`api.` → app API under `/v1` only, OpenAPI at `/v1/openapi.json`; `go.` → short links; platform host → `/my`; any other host must resolve to a site or 404). `02.view.ts` builds a view model (`shared/view.ts`) server-side; the single catch-all page `app/pages/[...slug].vue` renders it, and client navigation fetches the same model from `/api/view`. Uses only the RLS role (`APP_DATABASE_URL`).
- **`apps/worker`**: plain TS run by bun. Global reminder sweep (`FOR UPDATE SKIP LOCKED` on `next_reminder_utc`), Postgres job queue (`src/jobs/`), marketing delivery, and croner-scheduled sweeps (`src/daily/`). Nothing loops over every site; set-based queries find due work on the BYPASSRLS connection, then per-site writes run inside that site's org on the RLS role.
- **`apps/mobile`**: the Flutter app (iOS and Android), a client of the public server's `/v1` app API. Dart, built with `flutter`, not bun; not a bun workspace and excluded from the Docker images (`.dockerignore`). A change to the `/v1` API and the matching app change can land in one PR.

### Tenancy and RLS (summary; full rules in `context/dev-context.md`)

- Two DB URLs everywhere: `DATABASE_URL` (BYPASSRLS: migrations, sweeps, operator views) and `APP_DATABASE_URL` (RLS: requests).
- Site tables carry `org_id` with policy `tenant_isolation`. Use `withOrg(db, orgId, tx => …)`; inserts omit `org_id`. Person scope: `withPerson(db, userId, …)` for a person's own subscriptions/commitments across sites.
- **One site per transaction, always.** Cross-site work visits each site in turn (`listUserOrgs` / `withOrgScope` from `#tenant/server`, `forEachOrg` in the worker).
- User-owned tables (`pt_personal_*`, `marketing_template`, `marketing_parent`) use `user_isolation` via `withUserContext(event, { appId: PT_LIBRARY_APP }, …)`; library items shared with named people use core share tables and `user_read`/`user_update`/… policies instead (see `context/dev-context.md`).
- A new table with `org_id` but no RLS must be added to the allow-list in `apps/worker/test/isolation.test.ts`, or that test fails.
- GUCs are `SET LOCAL` and `prepare: false`, so PgBouncer transaction mode works. Never use `prepare: true` through PgBouncer ([context/hosting.md](context/hosting.md)).
- jsonb writes go through `jsonb(value)` from `@prayertools/shared/db/json` (bare `JSON.stringify` stores a jsonb string). Arrays use `pgArray(values, type)`.
- DATE columns come back as `YYYY-MM-DD` strings from shared's `createDb`, and as `Date`s from Nuxtinator's `db` in the admin app. Normalize with `toIsoDate`.

## Conventions

- Mail goes through the mail kernel (`@nuxtinator/mail`, the `mail` layer): the admin app's kernel is core's (`server/plugins/mail.ts` registers prayer.tools' streams), the worker builds a sending one and the public server an enqueue-only one; shared code reaches whichever with `ptMail()`. Suppressions are the kernel's `mail_suppressions` (`@prayertools/shared/email/suppression`). README's Mail section lists the streams and env.
- Settings follow code-owned defaults: the DB stores only explicit overrides; defaults and labels live in code / i18n.
- Manage and unsubscribe links are signed tokens (rotated via `manage_version`); the pray-page and calendar link token is a short subscription id + HMAC that credits prayers and serves the calendar but never signs anyone in; verification, check-in and account codes (`pt_auth_code`: sign-in links, hand-offs to other hosts, email changes) are random and stored hashed.
- Every person is a `users` row (`@prayertools/shared/accounts`). The account owns name and email; site contacts link to it via `records_entries.user_id` and get those fields copied. Public-server sign-ins are rows in `pt_account_session`: one cookie for `.<site base host>` shared by My prayer and subdomain sites, and host-bound sessions for custom domains.
- The admin UI is English only; the public site is translated.
- Nuxtinator improvements needed by prayer.tools are made in this repo (e.g. the marketing layer), not upstream. A flaw in a Nuxtinator layer's own code is fixed in Nuxtinator instead, so every host gets the fix; it reaches this repo through a layer release.
- Don't read other worktrees (`.worktrees/`, `.claude/worktrees/`) or branches. Scope repo searches to `apps packages scripts deploy .github` rather than `.`.
- The repo is public. Security reviews go in git-ignored `building/`. Security issues and PRs describe the behaviour change and what to check, with no attack steps, and fix commits are named `sec N`, not `#N`.
- Never put the GO CRM's address (the value of `PT_GO_CRM_URL`) or its site-link token in anything public: code, comments, commits, PR or issue text, docs. Write `<the CRM's address>`.

## UI rules

Before any UI work — in the host or in your own app layer — read `apps/admin/_layers/core/DESIGN.md` and follow it. It lists the core components to use (help icons, sidebars, settings rows, confirm dialogs) and the styling rules every nuxtinator page shares. It updates with core, so re-read it after a core update.

Headings say what the section decides on their own ("Who to notify on new submissions", not "Notify"): explanations sit behind help icons, so the heading is the only visible description.

Before UI work on prayer.tools' own admin screens, read `apps/admin/apps/prayertools/DESIGN.md` after core's, and log design decisions there the same way.

Before UI work on the public site (`apps/public`), read `apps/public/DESIGN.md` and follow it. When a design decision is made for the public site, add or change the rule there and add a line to its decision log in the same change.
