# Load test

Tests the platform at ten times the launch target: 100,000 people praying a day, with a Ramadan-morning spike. It covers prayer pings, web signups and the reminder sweep, with mail going through the outbox and the worker.

| File | What it does |
|---|---|
| `seed.ts` | Creates synthetic sites `load-001`… with a published 30-day campaign and verified subscribers made by `createWebSignup`. Writes `targets.json` for k6. Re-running tops the sites up. |
| `load.js` | k6 script. Each virtual user in the `pray` scenario is one person praying: an optional page load, pings for 5–20 minutes on the prayer page's schedule (on opening, at 30 s and 60 s, then every minute; `PING_EVERY=<seconds>` sets a fixed interval instead), then amen. The `signup` scenario posts web signups at a fixed rate. |
| `arm.ts` | Makes every reminder on the load sites fall due in one burst. |
| `watch.ts` | Prints the database side every few seconds: reminders due and lag, people praying, signups, the mail outbox, connections per role. |

## Profiles (`-e PROFILE=…`)

| Profile | People praying at once | Signups / min | Length |
|---|---|---|---|
| `smoke` | 20 | 6 | 2.5 min |
| `steady` | `PEOPLE` (3,000), reached at minute 4 | 30 | 8 min |
| `step` | Each of `STEPS` (1,000, 2,000, 3,000, 4,000) for 2 minutes | 30 | 8 min |
| `spike` | `PEOPLE`, rising to `PEAK` (10,000) at minute 5 and held for 5 min | 180 | 12 min |
| `soak` | `PEOPLE` | 20 | `HOURS` (8) |

100,000 people a day, praying about 15 minutes each, average about 1,000 praying at once. 3,000 is a normal peak and 10,000 is a Ramadan morning: about 170 pings a second once most people are on minute pings, 330 with a ping every 30 seconds.

The step test is the one to compare changes with: the step where latency climbs is the capacity. Add `--out csv=<file>` to any run to get each request's time, so throughput and latency can be read minute by minute.

`PAGE_RATE` (default 0.1) is the share of sessions that load the prayer page from the origin. In production Cloudflare serves the rest.

## Running it on do.prayer.tools

The test droplet's name and addresses are in DigitalOcean. Commands marked **droplet** run there as `deploy` in `/srv/prayertools`. `$WORKER` is the worker image the droplet runs (`docker compose images worker`).

### 1. Prepare

1. **Back up the database** (droplet), over a direct connection as `pt_admin`: `pg_dump -Fc`. The imported data is put back afterwards by a reset and re-import (step 5).
2. **Turn Turnstile off** (droplet): remove `TURNSTILE_SECRET_KEY` from `public.env`, then `docker compose up -d public`. With no secret every signup passes.
3. **Check `PT_TRUST_PROXY=true`** is in `public.env`. k6 sends a random `CF-Connecting-IP` per person so the per-address rate limits behave as they do behind Cloudflare.
4. **Mail goes to Mailpit**, as it already does on the test droplet. Mailpit keeps only its newest 500 messages.
5. **Copy this folder** to the droplet: `scp -r scripts/load deploy@<test droplet>:/srv/wp/load`.
6. **Seed** (droplet), about 80 minutes for 100,000 people:
   ```sh
   docker run --rm --network prayertools_default --env-file worker.env -v /srv/wp/load:/app/scripts/load -w /app --entrypoint bun $WORKER \
     scripts/load/seed.ts --sites 50 --people 100000 --concurrency 10 --out scripts/load/targets.json
   ```
   Signups run on the `pt-app` pool, which has 12 connections, so `--concurrency` above 10 gains nothing. Each query takes about 5 ms through the pooler and a signup makes dozens, so this runs at about 20 people a second. The seed can be stopped and run again; it continues where it stopped.

### 2. Load generator

A separate droplet, so the test measures the server and not the generator:

```sh
doctl compute droplet create pt-loadgen --image ubuntu-24-04-x64 --size s-2vcpu-4gb --region nyc1 \
  --vpc-uuid <default-nyc1 VPC id> --ssh-keys <key-id> --wait
doctl compute firewall add-rules <test firewall id> --inbound-rules "protocol:tcp,ports:443,droplet_id:<pt-loadgen id>"
```

On the generator, install k6 from Grafana's apt repository (https://grafana.com/docs/k6/latest/set-up/install-k6/), run `ulimit -n 65535`, and copy over `load.js` and `targets.json` (`/srv/wp/load` on the test droplet).

k6 sends each site host to Caddy's private address. Caddy presents the Cloudflare origin certificate, which k6 accepts without verification. Cloudflare is left out on purpose: through it, every request would come from the generator's one address and the app's rate limits would turn most of them away.

### 3. Run

Start the watch in one terminal (droplet):

```sh
docker run --rm --network prayertools_default --env-file worker.env -v /srv/wp/load:/app/scripts/load -w /app --entrypoint bun $WORKER scripts/load/watch.ts
```

and `docker stats` in another. Then, from the generator:

```sh
k6 run -e PROFILE=smoke -e ORIGIN=<test droplet private address> load.js
k6 run -e PROFILE=steady -e ORIGIN=<test droplet private address> load.js
k6 run -e PROFILE=step -e ORIGIN=<test droplet private address> --out csv=step.csv load.js
k6 run -e PROFILE=spike -e ORIGIN=<test droplet private address> load.js
k6 run -e PROFILE=soak -e ORIGIN=<test droplet private address> load.js
```

For the spike, arm the reminders right after starting k6, so they fall due at its peak (droplet):

```sh
docker run --rm --network prayertools_default --env-file worker.env -v /srv/wp/load:/app/scripts/load -w /app --entrypoint bun $WORKER \
  scripts/load/arm.ts --in 5 --spread 2 --count 30000
```

That makes 30,000 of the seeded reminders due 5–7 minutes from now, a Fajr burst. Five minutes of `watch.ts` give the send rate; the whole drain takes the burst size divided by that rate. Without `--count` all of them are armed. Re-arm before each run that should include them.

### 4. Basic vs Premium

Run steady and spike on `s-2vcpu-4gb`, then resize and run them again:

```sh
doctl compute droplet-action power-off <test droplet id> --wait
doctl compute droplet-action resize <test droplet id> --size s-2vcpu-4gb-amd --wait
doctl compute droplet-action power-on <test droplet id> --wait
```

The disk stays the same size, so the resize can be reversed.

### 5. Clean up

- Destroy `pt-loadgen` and remove its firewall rule.
- Put `TURNSTILE_SECRET_KEY` back in `public.env` and `docker compose up -d public`.
- Empty the database and re-import (`building/production-deploy-plan.md`, section 6), which removes the load sites and their 100,000 accounts.

## Pass line

| Measure | Pass |
|---|---|
| k6 thresholds | Errors under 1%. p95 for pings under 500 ms, for pages under 1.5 s, for signups under 2 s |
| Reminders | `oldest_s` in `watch.ts` stays under 600 (the late alert). The outbox drains, and `failed` stays at 0 |
| Droplet | CPU not pinned. Each container's memory levels off in the soak instead of climbing |
| Database | DO graphs: CPU under ~80%, connections under the cluster's 25 |

The reminder loop runs once a minute (`REMINDER_INTERVAL_MS`), so a reminder can go out up to a minute after it falls due.

## Locally

The same scripts run against a local stack. Use a separate database (`bun run scripts/db-setup.ts <db>`, then `scripts/migrate.ts`) and run the public server and worker on it. Run the admin app against it once too: on boot it creates the mail sender from env, and without one, mail stays queued as `no_sender`. Then:

```sh
DATABASE_URL=… APP_DATABASE_URL=… PT_SITE_BASE_HOST=localhost:<public port> bun run scripts/load/seed.ts --sites 5 --people 2000
k6 run -e PROFILE=smoke -e SCHEME=http scripts/load/load.js
```
