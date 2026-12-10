# Deploys: images built in CI, pulled over SSH

**Date:** 2026-12-01
**Status:** accepted

## Decision

- GitHub Actions builds the admin, public and worker images and pushes them to GHCR.
- A deploy job connects over SSH with a key restricted to one command (`deploy.sh <commit hash>`) and passes its token on stdin, so packages stay private and no registry credential is stored on the server.
- Order: stop the worker, start the admin (runs migrations), wait for `/_health/ready`, then start the public servers and the worker. Rollback returns to the previous tag.
- Production deploys from `server-*` tags on `main`.

## Why

- Nitro doesn't wait for the async migration plugin, so the admin answers before migrations finish; the readiness route waits for them.
- Migrations aren't reversed on rollback, so each must stay compatible with the release before it.

## Ruled out

- Building on the server (used once, before the workflow existed).

## Where it lives now

[deploy/UPDATING.md](../../deploy/UPDATING.md), [hosting.md](../hosting.md)
