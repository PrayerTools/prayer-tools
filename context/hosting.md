# Hosting

One DigitalOcean droplet runs the three processes behind Caddy, beside a DigitalOcean managed Postgres cluster, with Cloudflare in front. Why: [decisions/2026-12-01-hosting-on-a-droplet.md](decisions/2026-12-01-hosting-on-a-droplet.md). Updating the server: [deploy/UPDATING.md](../deploy/UPDATING.md).

## Setup

- One Docker image per process (`apps/<app>/Dockerfile`): admin app and worker on Bun 1.4, public server on Node. All configuration through environment variables; `deploy/production-env.py` writes the env files.
- Two public server processes behind Caddy, which balances them by `CF-Connecting-IP` and health-checks `/_health/live` (never the database-backed `/_health/ready`, which would take every backend out under load).
- Two DB roles (Nuxtinator tenancy): an RLS-enforced app role (admin requests and the public server, scoped to one site's org or to one person) and a BYPASSRLS admin role for migrations and the worker's set-based sweeps.
- Connections: the admin app uses the managed PgBouncer pools in transaction mode (`prepare: false`), 2 server connections per role: a couple of transactions held open stall every admin request (`query_wait_timeout`) while the public sites keep working. The public server and the worker connect directly with `DB_PREPARE=true`; prepared statements through PgBouncer break after any column change ([decision](decisions/2026-12-02-direct-db-connections.md)). Connection counts per process fit the database plan's limit and are set in `deploy/make-env.sh` / `deploy/production-env.py`.
- Object storage outside the server: Cloudflare R2, two buckets on one endpoint and one set of credentials. `S3_BUCKET_NAME` is private (signed URLs). `S3_PUBLIC_BUCKET_NAME` is public-read (images, audio, `pt-images/`) at `S3_PUBLIC_BASE_URL` (with `https://`, no trailing slash); without it, public uploads fall back to the private bucket.
- Migrations run on boot of the admin app only. Deploys follow [decisions/2026-12-01-deploy-pipeline.md](decisions/2026-12-01-deploy-pipeline.md).
- Mail: Mailgun. `mail.prayer.tools` sends everything including reminders, `news.prayer.tools` marketing, `inbox.prayer.tools` the inbox and feedback.

## Cloudflare

- DNS, TLS and edge caching for everything.
- The origin's proxy (Caddy) trusts only Cloudflare's published address ranges for `X-Forwarded-For`, so the apps see the visitor's address. The public server takes the site from the request's own `Host`, never from `X-Forwarded-Host`.
- Cache rules make site hosts eligible for caching, and the origin's `Cache-Control` decides: `s-maxage` is cached, `private`, `no-store` or none bypasses, and a page that sets a cookie isn't cached. Shared pages are cached 10 minutes with background refresh; browser TTL follows the origin. `/_nuxt/` is cached a year, so a page from before a deploy can still load the old build. `app.prayer.tools` and names that aren't sites are left alone. The pray4movement.org zone has the same two rules.
- **Cloudflare for SaaS** for champions' custom domains: champions CNAME to a fallback origin; hostnames and certificates are created through the Cloudflare API. First 100 hostnames free, then $0.10 / hostname / month. Off for launch (`PT_CUSTOM_DOMAINS` unset).

## Sizing

- Production: a Premium AMD 2 vCPU droplet with two public server processes, and the 1 GB managed database ([decision](decisions/2026-12-03-production-sizing.md)). Scale up when monitoring shows a limit.
- Target: 10,000 people praying per day, designed and load-tested for 10× ([scripts/load/README.md](../scripts/load/README.md)).

| Workload | Estimate |
|---|---|
| Prayer session pings | ~150k / day, peaks around 20 writes/s |
| Reminder emails | ~5–20k / day depending on email vs app delivery |
| Public pages | mostly served from Cloudflare cache |
| Data | ~4M session rows / year; well under 10 GB total |

## Operations

- Nightly `pg_dump` (`deploy/backup.sh`) to write-only object storage, plus the managed database's own backups and point-in-time recovery; a heartbeat monitor on backups.
- Ubuntu installs security updates by itself; everything else waits for a person ([deploy/UPDATING.md](../deploy/UPDATING.md)).

## Monitoring

- **Errors:** Sentry for the admin app, public server, worker and mobile app; tagged with site id and app version; emails and names stripped before sending.
- **Logs:** structured, with a request id and site id on every line; read in the host's log viewer.
- **Jobs:** an operator page lists failed jobs with a retry button.
- **Uptime Kuma:** push monitors for heartbeats from the worker loop, each daily job and the backups; HTTP monitors on `app.prayer.tools`, `prayer.tools` and one campaign page.
- **Alerts:** reminders running late (the oldest due, unsent reminder is more than ~10 minutes old); bounce or complaint rate above the provider's safe level; an error spike in Sentry; uptime failures; missed backup heartbeats; droplet CPU, memory and disk. The database's connection count has no alert yet.
