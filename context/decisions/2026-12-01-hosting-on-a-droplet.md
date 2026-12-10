# Production runs on one droplet with managed Postgres, behind Cloudflare

**Date:** 2026-12-01
**Status:** accepted

## Decision

- One DigitalOcean droplet runs the admin, public and worker containers behind Caddy.
- Postgres is a DigitalOcean managed cluster beside it.
- Cloudflare is in front for DNS, TLS and caching.
- Custom domains are off for launch (`PT_CUSTOM_DOMAINS` unset).
- Mail goes through Mailgun.
- Site names don't get on-demand Let's Encrypt certificates.

## Why

- The public server must answer any hostname (every site subdomain, later champions' domains), and the worker must never sleep.
- Intercessors' data and reminder state are worth point-in-time recovery and a disposable server.
- On-demand certificates for made-up names could use up the weekly allowance the domain shares.

## Ruled out

- Platforms that only serve registered hostnames or don't keep a worker alive.
- Postgres on the droplet.

## Where it lives now

[hosting.md](../hosting.md)
