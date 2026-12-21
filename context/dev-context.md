# Development context (for everyone working in this repo)

Monorepo for prayer.tools v3 (with orgs). Plans live in `context/plans/`, dated and kept as written; how things work now is in the living docs listed in `context/README.md`.

## Layout

| Path | What |
|---|---|
| `packages/shared` | `@prayertools/shared`: DB types (`src/db/schema.ts`), connections and RLS scopes (`src/db/connect.ts`, `src/db/scope.ts`, `src/db/json.ts`), domain logic (setup, schedule, coverage, content, subscriptions, stats, links, crm/inbox adapters, mail streams on the mail kernel and email templates, i18n for email, statinator, cloudflare, turnstile, rate limit). Import as `@prayertools/shared/<file>` e.g. `@prayertools/shared/db/scope`. |
| `apps/admin` | Nuxtinator host (SPA) on port **2480** (`NUXT_PORT`). Layers fetched into `_layers/` (never edit), or loaded from a local Nuxtinator checkout when `NUXTINATOR_SOURCE_DIR` is set. prayer.tools' own layers in `apps/admin/apps/*`. Owns ALL migrations (`apps/admin/apps/prayertools/migrations/pt_T001_schema.ts`). |
| `apps/public` | Public server (Nuxt SSR) on port **3480** (`--port 3480`): site domains, `api.` host, `go.` host, `/my`. |
| `apps/worker` | Background worker (plain TypeScript run by bun). |
| `scripts/db-setup.ts` | Creates roles `pt2_admin` (BYPASSRLS) / `pt2_app` (RLS) and a database. |
| `scripts/seed-dev.ts` | Seeds a platform library and three sites (`ramadan-demo` published, `demo-247` published coverage, `draft-site` draft). |
| `scripts/seed-use-cases.ts` | Seeds a site per use case in `context/USE_CASES.md` (`pray-france`, `ramadan-morocco`, `pray-mozambique`, `ten-days`, `oakridge-school`, `grace-church`, `sahel-senegal` / `-mali` / `-niger`), with dates relative to the day it runs, and intercessors (`…@example.com`, plus app installs) on every published campaign. Needs `DATABASE_URL`, `APP_DATABASE_URL` and `PT_SITE_BASE_HOST`; uses the platform libraries already in the database. A running worker emails these intercessors their reminders, so point it at Mailpit. |

## Local environment

- `compose.yaml` (repo root) runs Postgres 16 and Mailpit for development, pinned to exact image versions; the apps run on the host. Host ports come from the repo-root `.env`: `PT_PG_PORT` (default 5432), `PT_SMTP_PORT` (1025), `PT_MAILPIT_UI_PORT` (8025). Change them when another project holds the defaults, and use the same ports in the apps' `.env` files. Without Docker, any Postgres 16 and Mailpit on those ports work the same.
- Postgres on localhost:`PT_PG_PORT`. Dev DB `prayer_tools_v3_with_orgs_3`; test DB named by `PT_TEST_DB` in the repo-root `.env` (`prayer_tools_v3_with_orgs_3_test`, see `.env.example`). `scripts/db-setup.ts` creates both roles and a database, connecting as the superuser in `PG_SUPERUSER_URL` (repo-root `.env`; with compose `postgres://postgres:postgres@localhost:<PT_PG_PORT>/postgres`).
  - Admin role URL: `postgres://pt2_admin:dev@localhost:<PT_PG_PORT>/<db>` (BYPASSRLS; migrations, worker sweeps)
  - App role URL: `postgres://pt2_app:dev@localhost:<PT_PG_PORT>/<db>` (RLS enforced; admin requests, public server)
  - The test suites (`scripts/test-db.ts`) build the test DB's URLs from `PT_TEST_DB` and `PT_PG_PORT`.
- Migrations run when the admin app boots; `scripts/migrate.ts` runs the same set standalone (the test suites use it), loading layer migrations from `NUXTINATOR_SOURCE_DIR` when set.
- Mailpit: SMTP localhost:`PT_SMTP_PORT` (`SMTP_PORT` in the admin app and the worker), UI http://localhost:`PT_MAILPIT_UI_PORT`, which the public smoke test also reads (`MAIL_TRANSPORT=smtp`, `MAIL_DOMAIN=mail.localhost` in the admin app and the worker; the public server gets `MAIL_OUTBOX_PUBLIC_KEY` from Admin → Email).
- Sites in dev: `http://<slug>.localhost:3480`; platform host (My prayer) `http://localhost:3480/my`; API `http://api.localhost:3480`; go host `http://go.localhost:3480`. (`PT_SITE_BASE_HOST=localhost:3480`.) Browsers refuse `localhost` as a cookie domain, so there sites get the My prayer sign-in by hand-off. To try the sign-in shared across subdomain sites, use `PT_SITE_BASE_HOST=lvh.me:3480` and `PT_SITE_SCHEME=http` in every app, and start the public server with `--host 127.0.0.1` (`lvh.me` and its subdomains resolve to 127.0.0.1). Cookies ignore ports: a second public server on another port shares the dev server's sign-in, so testing there can sign you out.
- `bun run smoke` needs the seeded campaigns to be running. When the dev database's have ended, run it against a throwaway database (`scripts/db-setup.ts`, `scripts/migrate.ts`, `scripts/seed-dev.ts`), with the servers' database URLs pointed at it and the worker's `PT_GO_CRM_*` blank. The admin half expects no `NUXT_PUBLIC_COOKIE_PREFIX`. The public half uses all 5 My prayer link requests allowed a minute (20 an hour), so restart the public server between repeated runs.
- Tiptap: `vite.optimizeDeps.include` in `apps/admin/nuxt.config.ts` lists every `@tiptap/*` and `@tiptap/pm/*` entry in use. Add each new Tiptap import there, or dev loads a second ProseMirror and editors crash on mount.
- Worktrees: run `bun install` in the worktree. A symlinked root `node_modules` resolves the `@prayertools/*` workspace links into the main checkout, so the worktree silently runs the main checkout's `packages/shared`.

## RLS and scopes

- Site tables carry `org_id` with policy `tenant_isolation` on `app.current_org`. Use `withOrg(db, orgId, tx => …)` from `@prayertools/shared/db/scope`. Inserts omit `org_id` (defaults to `current_org_id()`).
- Person scope: `withPerson(db, userId, …)` sets `app.current_intercessor` to the person's user id; `pt_subscription`, `pt_commitment`, `pt_person_total` have a SELECT policy for the person's own rows (`user_id`) across sites. Writes always happen inside the site's org, one site at a time.
- One site per transaction, always. Work that covers several sites (Your sites, multi-site sends) visits each site in turn with `withOrgScope(orgId, …)` / `listUserOrgs(userId, { permission, appId })` from `#tenant/server` (or `forEachOrg` in the worker). No policy admits another org's rows; `apps/worker/test/isolation.test.ts` checks it.
- User-owned tables (`pt_personal_asset`, `pt_personal_block`, `marketing_template`, `marketing_parent`): policy `user_isolation` on `app.current_user`. Their handlers run in the `library` personal app: `withUserContext(event, { appId: PT_LIBRARY_APP }, …)` from `#core/server/utils/personal-apps`.
  - Shared library items (`pt_personal_asset`, `pt_personal_block`, `pt_personal_template`, `marketing_template`) have core share tables (`<table>_shares`, from `createShareTable`) and the policies `user_read` / `user_insert` / `user_update` / `user_delete` in place of `user_isolation`: the owner reads and writes, people it is shared with read it, editors update it, and only the owner inserts, deletes or shares. `pt_library` (global, filtered in code) has `pt_library_shares`; inside a site transaction, check it with `pt_library_shares_has_member(library, user)`.
- Global tables (no RLS): `orgs`, `memberships`, `users`, `sessions`, `pt_user_device`, `pt_auth_code`, `pt_library*`, and the mail kernel's `mail_*` tables. Always filter them explicitly.
- Tables with an `org_id` but no RLS, because they are read before the site is known or across sites by design; each is always filtered by `org_id` (or its own key) in code. `apps/worker/test/isolation.test.ts` holds this exact list, so a new `org_id` table without RLS fails the test:
  - `pt_site_domain` — the public server resolves a request's host to its site before any org is set.
  - `pt_legacy_key` — old links resolve to their site before any org is set.
  - `pt_directory_entry` — the public directory, reviewed by operators.
  - `pt_site_report` — reports from the public about a site, reviewed by operators.
  - `pt_job` — the worker's queue; jobs carry their site and run inside it.
  - `marketing_parent_recipient` — a multi-site send's one-email-per-person ledger: an address fingerprint (SHA-256) and the site the person was assigned to. Only the worker writes and reads it, inside each site's org in turn; its upsert has to replace a row assigned to another of the send's sites, which an org-only policy would refuse. No API serves it.
- The worker's BYPASSRLS connection only finds due work and does housekeeping; recipients are worked out inside each site's org on the RLS role.
- Scripts and jobs that create or link contacts or set consents do that work in `withOrg(app, …)` on `APP_DATABASE_URL`, as `scripts/wp-import/index.ts` does. The shared CRM helpers (`claimEmailChannel`, `primaryContacts`, and through them `upsertContact`, `contactsByEmail`, `findContactByEmail`, `replaceContactEmail`, `linkContactToAccount`) filter on `app.current_org` themselves. Dry-run such scripts anyway and check the result per site, not only totals.
- jsonb writes: use `jsonb(value)` from `@prayertools/shared/db/json` (a bare `JSON.stringify` stores a jsonb *string*). Arrays: `pgArray(values, 'text' | 'smallint' | …)`.
- DATE columns come back as `YYYY-MM-DD` strings from `createDb` (shared); from Nuxtinator's `db` in the admin app they come back as Dates — normalize with `toIsoDate`.
- A `pt_commitment` with `left_at` set is a prayer time the person stopped. Queries about who prays now filter `left_at IS NULL`; totals over a campaign's whole run keep it ([decision](decisions/2026-12-21-stopped-prayer-times-are-kept.md)).
- With prepared statements (`DB_PREPARE=true`), write ON CONFLICT constants as literals (`sql.lit`): targets built from parameters fail once a statement uses a generic plan. Pass `timestamptz[]` parameters as `Date[]`, not an array-literal string.

## Conventions (the user's standing rules)

- Comments: very sparing; one or two lines max stating what the code does and why. Describe the code as it is, never the change that produced it.
- Settings follow code-owned defaults: the DB stores only explicit overrides; defaults and labels live in code / i18n. Never persist a default value or a display label.
- Nuxt UI `USelect`/`USelectMenu`: never put an item with `value: ''` in `:items` (Reka throws); use `placeholder` for the empty state.
- Don't commit. Don't read other worktrees or branches.
- Stop any server you start before finishing.
- Core refuses cross-origin writes to the admin host. A route called from another origin registers `registerCrossOriginWrite('<path>')` in a server plugin; today `/api/marketing/unsubscribe`, `/api/pt/feedback-token` and `/api/pt/go-crm/consent`.
