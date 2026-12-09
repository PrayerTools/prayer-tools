# prayer.tools v3 — with orgs

Implementation of the plans in [context/plans/](context/plans/): each site is a Nuxtinator org; the admin app is Nuxtinator (core, tenancy, mail, social-auth, oauth, mcp, ai, records, crm, inbox, views, feedback) plus a prayer.tools layer and a marketing layer; the public server and the worker are separate processes on the same Postgres. The mobile app (Flutter) lives in `apps/mobile` and talks to the public server's app API.

## Layout

| Path | What |
|---|---|
| `packages/shared` | Domain logic used by every process: DB types and the two RLS scopes (site, person), campaign setup and templates, commitment schedules and 24/7 coverage (DST-exact), subscriptions and signup, CRM and inbox adapters, email transport (Mailgun / SMTP) and branded templates with email i18n, signed links, stats, Statinator relay, Cloudflare for SaaS, Turnstile, the marketing host adapter. |
| `apps/admin` | `app.prayer.tools` — Nuxtinator host (SPA). Fetched layers in `_layers/` (see `layers.ts`, `layers.lock.json`); our layers in `apps/admin/apps/`: `prayertools` (sites, campaigns, content, libraries, landing page, intercessors, stats, domains, team, operator screens) and `marketing` (site email, templates, multi-site sends, one-click unsubscribe, and a generic host for orgs that aren't sites, such as News from Prayer.Tools in the staff org; written to move into Nuxtinator later). Owns every migration. |
| `apps/public` | Site domains, `api.` (app API, OpenAPI at `/v1/openapi.json`), `go.`, and `/my` — Nuxt SSR with i18n (the 26 languages in `UI_LANGUAGES`; others fall back to English UI). |
| `apps/mobile` | The Flutter app for intercessors (iOS and Android), on the `api.` host's `/v1` API. Built and released with Flutter's own tooling (see `apps/mobile/README.md`), not bun; it is no bun workspace and is left out of the Docker images. Its history up to the move is that of the former `mobile-prayer-tools` repo. |
| `apps/worker` | Reminder sweep, job queue (thank-yous, check-ins, domain alerts, push announcements), marketing delivery, hourly/daily sweeps (closing campaigns, personal-start completion, check-ins, unverified cleanup, app inactivity, stats refresh, domain health, retention, partitions). |
| `scripts/` | `db-setup.ts` (roles + database), `migrate.ts` (migrations without booting the admin app), `seed-dev.ts` (sample library and sites), `seed-use-cases.ts` (a site per use case in `context/USE_CASES.md`), `admin-shots.ts` (screenshots + console errors). |
| `compose.yaml` | Postgres and Mailpit for local development (production's compose files are in `deploy/`). |
| `context/` | Project knowledge: the plans (the spec), conventions and local environment (`dev-context.md`), use cases, feature notes, and dated decisions. Index in `context/README.md`. |

## Local setup

Needs [Bun](https://bun.sh) and Docker (Docker Desktop, OrbStack or similar). Postgres and Mailpit run in containers from `compose.yaml`, at pinned versions; the three apps run on your machine with bun. To use a Postgres and Mailpit you already have instead, see [Without Docker](#without-docker).

1. Install, and create the env files from the examples:

   ```bash
   bun run setup                                  # install, fetch Nuxtinator layers, install again
   cp .env.example .env                           # ports, PG_SUPERUSER_URL, PT_TEST_DB (and NUXTINATOR_SOURCE_DIR when used)
   cp apps/admin/.env.example apps/admin/.env
   cp apps/public/.env.example apps/public/.env
   cp apps/worker/.env.example apps/worker/.env
   ```

   In `apps/admin/.env`, fill `JWT_SECRET`, `NUXT_TENANT_FLOW_SECRET` and `OAUTH_CONSENT_COOKIE_SECRET` (`openssl rand -base64 32` each) and `NUXT_SECRET_ENCRYPTION_KEY` (`openssl rand -hex 32`). Then set `PT_SECRET` (`openssl rand -hex 32`) to one value in all three apps, and copy `NUXT_SECRET_ENCRYPTION_KEY` into `apps/worker/.env` too. Links fail to verify when `PT_SECRET` differs, and the worker stops sending mail when the encryption key does.

2. **If ports 5432, 1025 or 8025 are taken** (another project's Postgres or Mailpit), pick free ones in the repo-root `.env` and use the same everywhere:

   | Repo-root `.env` | Also change |
   |---|---|
   | `PT_PG_PORT=5433` | the port in `PG_SUPERUSER_URL` (same file), and in `DATABASE_URL` / `APP_DATABASE_URL` in `apps/admin/.env`, `apps/public/.env` and `apps/worker/.env` |
   | `PT_SMTP_PORT=1026` | `SMTP_PORT` in `apps/admin/.env` and `apps/worker/.env` |
   | `PT_MAILPIT_UI_PORT=8026` | nothing; the Mailpit UI is then http://localhost:8026, and the smoke test reads it from here |

3. Start Postgres and Mailpit, and create the roles and databases:

   ```bash
   docker compose up -d --wait                    # waits until Postgres accepts connections
   bun run scripts/db-setup.ts prayer_tools_v3_with_orgs_3        # roles pt2_admin (BYPASSRLS) / pt2_app (RLS) + the dev database
   bun run scripts/db-setup.ts prayer_tools_v3_with_orgs_3_test   # the test database, named by PT_TEST_DB
   ```

   `db-setup.ts` connects as the superuser in `PG_SUPERUSER_URL` (repo-root `.env`) and prints the URLs the apps' `.env` files should hold.

4. Run the apps:

   ```bash
   bun run dev:admin                              # http://localhost:2480 (NUXT_PORT) — runs migrations on boot
   bun --env-file=apps/admin/.env run scripts/seed-dev.ts   # sample library and sites, once the admin app has migrated
   bun run dev:public -- --port 3480              # http://<slug>.localhost:3480, http://localhost:3480/my, http://api.localhost:3480
   bun run dev:worker
   ```

   `setup` is needed once. After a pull, `dev:*`, `all`, `test` and `typecheck` first run `bun run ensure`: it fetches only the Nuxtinator layers whose ref in `layers.lock.json` moved (each fetched layer records its ref in `_layers/<id>/.layer-ref`; no network when all are current), then runs `bun install`. If a fetch fails, it names the layer and stops rather than leaving Nuxt stuck on "Starting Nuxt…". `bun run setup` refetches every layer.

   Mail lands in Mailpit at http://localhost:8025 (or your `PT_MAILPIT_UI_PORT`). The public server only queues mail: once the admin app is running, copy the outbox public key from **Admin → Email** into `MAIL_OUTBOX_PUBLIC_KEY` in `apps/public/.env`.

`docker compose down` stops the containers and keeps the database; `docker compose down -v` deletes it, after which step 3 and the seed run again. Changing Postgres' major version in `compose.yaml` needs that fresh start.

### Without Docker

Any Postgres 16 and Mailpit work, as long as the ports match the `.env` files.

- **Postgres:** set `PG_SUPERUSER_URL` in the repo-root `.env` to a role that can create roles and databases, e.g. `postgres://postgres:<password>@localhost:5432/postgres`. With Homebrew's `postgresql@16`, your macOS user is that superuser with no password, so you can delete the line: the default is `postgres://localhost:5432/postgres`. The repo-root `.env` holds `PT_PG_PORT` for the test suites too, so set it to your server's port if that isn't 5432.
- **Mailpit:** run it however you like (e.g. `brew install mailpit && brew services start mailpit`). `SMTP_PORT` in `apps/admin/.env` and `apps/worker/.env` must be its SMTP port, and `PT_MAILPIT_UI_PORT` in the repo-root `.env` its UI port, for the smoke test.

Then continue from `db-setup.ts` in step 3.

To work against a local Nuxtinator checkout instead of the tagged releases, set `NUXTINATOR_SOURCE_DIR=/path/to/nuxtinator` in `apps/admin/.env` and the repo-root `.env`: every layer in `layers.ts` then loads from that repo (`<dir>/<subdir>`), edits there show up live, and `sync-layers` fetches nothing.

## MCP for AI clients

The admin app is an MCP server at `<NUXT_PUBLIC_SITE_URL>/mcp`, so champions can add prayer.tools to claude.ai or ChatGPT as a custom connector and sign in through OAuth (set `OAUTH_CONSENT_COOKIE_SECRET` and `OAUTH_ALLOW_DCR=true`). The prayer.tools tools (`apps/admin/apps/prayertools/mcp/`) create sites and campaigns, edit the landing page and signup form, and stack, write and translate prayer content; the site email tools (`apps/admin/apps/marketing/mcp/`) save drafts only. Content goes in and out as a flat block list (`@prayertools/shared/content-blocks`), not Tiptap JSON. Publishing, sending, ending a campaign, deleting and domains stay in the admin. Tools never return intercessors' personal data, except the inbox layer's tools; the CRM and views layers' MCP tools are turned off (`mcpDisabledApps`): a view can list contacts, and the staff org's feedback board is reached with the feedback layer's tools. Recovering an account (its address proved while the account was unverified, or an email change undone from the old address) disconnects its connected apps, along with clearing its password, admin sign-ins, Google / Apple links and a change of address pending in the admin app (`resetAdminAccess`).

## CLI for platform libraries

`bun pt …` (from the repo root; `apps/cli`) manages platform libraries through the admin app, so content packs go in without a database URL. Operators only.

```bash
bun pt login                          # local admin (http://localhost:3030), signs in through the browser
bun pt login prod https://<admin host> # once per server; later commands take --prod
bun pt libraries list
bun pt libraries push building/ramadan-packs/   # preview, confirm, write drafts; --publish to release
bun pt libraries pull ramadan-2026              # drafts and images as a pack folder
bun pt libraries publish ramadan-2026
bun pt libraries delete ramadan-2026            # refuses while sites follow it; --detach freezes their copies first
bun pt packs unzip pack.zip                     # pack zip → pack folder
```

Sign-in is OAuth (needs `OAUTH_CONSENT_COOKIE_SECRET` and `OAUTH_ALLOW_DCR=true` on the admin app) with the `pt.operator.libraries` scope; the routes under `/api/pt/admin/libraries` that accept it also check `users.is_admin` on every call. Tokens go to the macOS Keychain or `secret-tool`, else to a credentials file readable only by the user. A pack's `key` matches it to its library ahead of the title, and `push` refuses to overwrite entries edited in the admin since the last push unless given `--overwrite`.

## Tests

```bash
bun run test     # shared unit tests, worker (test DB), public unit tests, marketing (test DB)
# admin API and public server end-to-end checks against running dev servers:
ADMIN_URL=http://localhost:2480 DATABASE_URL=… PUBLIC_URL=http://localhost:3480 ADMIN_DATABASE_URL=… bun run smoke
```

## Deployment

One image per process: `apps/<app>/Dockerfile`, built with the repo root as context. The public and worker images install only their own workspace's dependencies, plus the mail kernel fetched at the tag `layers.lock.json` pins; the public image ships just the Nitro `.output` on Node. Two DB URLs everywhere (`DATABASE_URL` BYPASSRLS, `APP_DATABASE_URL` RLS); the public server only needs the RLS one. PgBouncer in transaction mode is supported (`prepare: false`, GUCs are `SET LOCAL`). Behind a proxy, set `PT_TRUST_PROXY=true` on the public server so it reads the visitor's address and scheme from the proxy's headers (`CF-Connecting-IP`, `X-Forwarded-For`, `X-Forwarded-Proto`); without it those headers are ignored. The site is always the request's own `Host`, never `X-Forwarded-Host`, so the proxy must pass `Host` through.

On the droplets Cloudflare is in front of Caddy. Caddy (`deploy/Caddyfile.*`) accepts `X-Forwarded-For` only from Cloudflare's published ranges, so the header it passes on ends with the visitor's address followed by Cloudflare's; the admin app steps over trusted proxies from the right (`NUXT_TRUSTED_PROXIES`, default `loopback,private,cloudflare`) and so reaches the visitor. The admin app's cookies carry the prefix `__Host-pt_admin_` (`NUXT_PUBLIC_COOKIE_PREFIX`) in staging and production, which keeps sites under the same domain from setting them; it needs HTTPS, so local development uses a plain prefix.

A push to `main` that changes server files (the paths in `.github/workflows/images.yml`) runs the typecheck and tests (`.github/workflows/checks.yml`, also run on pull requests), then builds the images and deploys them to staging; a failing check builds and deploys nothing. Pushing a `server-*` tag on a commit in `main` deploys that commit's images to production (`.github/workflows/deploy-production.yml`), waiting for their build if it is still running and failing if it fails, so a tag can go out with its commit: `git tag server-<date> && git push --atomic origin main server-<date>`. A push that only changes `apps/mobile` or docs builds nothing.

The admin app and the public server answer `GET /_health/live` (the process is serving) and `GET /_health/ready` (the database answers and, on the admin app, boot migrations have finished; 503 otherwise) on any host, never cached. Both return the commit the image was built from (`PT_RELEASE`, a build argument). Each image's `HEALTHCHECK` calls the first.

## Mail

All mail goes through Nuxtinator's mail kernel (`@nuxtinator/mail`). Provider accounts, domains, the domain each stream sends from, and suppressions are managed on the admin app's **Admin → Email**; a site can send from its own domain once it proves it owns it, except on `confirmations`, which always goes out through the platform's own account. prayer.tools' streams are defined once in `@prayertools/shared/email/mail`:

| Stream | Carries |
|---|---|
| `confirmations` | links the person just asked for (verification, manage links, sign-in links, Google / Apple sign-in confirmations, address changes); reaches even a suppressed address |
| `site` | a site's mail to its intercessors: reminders, welcomes, check-ins, thank-yous |
| `marketing` | site marketing, delivered from the marketing layer's own queue |
| `platform` | Prayer.Tools' notices to site teams and accounts |

The public server only queues mail on the kernel's outbox (`MAIL_OUTBOX_PUBLIC_KEY`); the worker and the admin app send it (`NUXT_SECRET_ENCRYPTION_KEY`, which must match). The env account (`MAILGUN_API_KEY` + `MAILGUN_DOMAIN`, or `MAIL_DOMAIN` with `MAIL_TRANSPORT=smtp` in development) must be identical in the admin app and the worker. Provider webhooks go to the URLs Admin → Email shows (`MAIL_WEBHOOK_SECRET` signs them); bounces and complaints land on the kernel's list, and a site's complaints also pause its marketing past the complaint-rate limit.

## Where this differs from the plans, or stops short

- **Nuxtinator upgrades are done here, not upstream.** The marketing layer lives in `apps/admin/apps/marketing`; the CRM "system actor" is a no-login system user; the consent log's wording/surface/source go in the CRM event `meta`.
- **Manage and unsubscribe links are signed tokens** (rotatable per subscription through `manage_version`, manage links expire after 400 days) rather than stored random tokens; verification, check-in and account codes (sign-in links, Google / Apple sign-in confirmations, hand-offs, email changes) are random and stored hashed.
- **Admin UI is English only**; the public site ships 26 languages (`UI_LANGUAGES` in `packages/shared/src/languages.ts`).
- **Site owners don't see the CRM's schema builder or permissions matrix.** `register-pt.ts` withholds `crm.schema.manage` from the `admin` role (core's `withholdFromAdmin`), so no one on a site holds it unless it is granted to them individually; operators included.
- **Accounts stop short in a few places.** App installs can't yet add an email to their account. Apple sign-in on the public server doesn't keep Apple's refresh token, so deleting an account from My prayer doesn't revoke it at Apple; an account whose admin app Apple sign-in holds one is kept until it is deleted in the admin app, which revokes it.
- **News is kept in step with the Gospel Ambition CRM.** The signup box grants two staff-org consents, News from Prayer.Tools (`platform_news`, the CRM's `list_23`) and Gospel Ambition News (`go_news`, `list_22`); My prayer has a switch for each. The worker's `go_crm` job subscribes the address in the CRM with the campaign and Ramadan lists, and every withdrawal of either (My prayer, unsubscribe links, unsubscribe everywhere, deleting the account) unsubscribes that list there; `setConsent` queues it. An email change moves the lists to the new address. Changes made in the CRM or Brevo come back signed to `/api/pt/go-crm/consent` on the admin app (`PT_GO_CRM_WEBHOOK_SECRET`); one sent before a newer choice in prayer.tools is ignored. A new site sends its owner to the CRM's champion lists; a new Ramadan campaign sends the owner and, if a member of the site, whoever created it to the Ramadan champion lists. `scripts/go-crm-consents.ts` sets both consents from the CRM for every address prayer.tools holds. Gospel Ambition News is sent by Gospel Ambition from its CRM, so the staff org's email offers no audience for it. List IDs are in `@prayertools/shared/go-crm`; the CRM's address and site-link token are the worker's `PT_GO_CRM_*` env.
- **A crisis hands on within one site.** The 4-day crisis template's thank-you invites people to the next campaign on the same site, with `?from=<slug>` on the signup link so `joined_from` records it; a follow-up campaign on another site needs the champion's own button.
- **Not built:** the one-step 4-day → 12-day join (only `joined_from` is recorded), an operator cross-site inbox view (operators see only the conversations site teams send them as help requests, under Admin → Help requests), the cross-site "all my people" list (deferred: it would need cross-org reads), CI axe/RTL screenshot jobs and size budgets, the WordPress importer (legacy URL handling is in place).
- **Layers follow Nuxtinator's newest release.** No layer in `layers.ts` sets a `version`, so `layers:update` locks each one to its newest released tag (`layers.lock.json`), and the build fetches exactly those tags. A Nuxtinator change reaches the app once it is tagged and `/sync-layers` (or `bun run --cwd apps/admin layers:update`) commits the new lock; a push to Nuxtinator master alone ships nothing.
