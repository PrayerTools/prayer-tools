# Production releases by tag, after checks

**Date:** 2026-12-08
**Status:** accepted

## Decision

- Only server-path pushes build and deploy staging.
- `checks.yml` gates the image build.
- Production deploys the already-built images on a `server-*` tag (separate `PROD_DEPLOY_*` secrets), waits for those images (fails on a failed build, 45 min timeout), and is pushed with `git push --atomic origin main server-<date>`.
- `deploy.sh` keeps the current and previous release's images.
- Extends [2026-12-01-deploy-pipeline.md](2026-12-01-deploy-pipeline.md).

## Why

- A release is a deliberate step, not every push. A tag is simpler than an approval environment that emails on every push (Corsac).
- The deploy waits for the images so the tag can be pushed together with the commit, with nothing to remember later (Corsac).

## Ruled out

- Required-reviewer environments
- A local watch-then-tag script
- `images.yml` triggering the deploy
- Pruning by age
