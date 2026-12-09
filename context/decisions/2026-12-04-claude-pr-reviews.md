# Claude reviews pull requests

**Date:** 2026-12-04
**Status:** accepted

## Decision

- Automatic Claude review on `pull_request_target`, which checks out the base branch and reads the diff.
- The prompt holds the repo's checks (RLS, migrations, jsonb, code-owned defaults, i18n, mail kernel, /v1, `_layers/`).
- `@claude` runs Claude.
- A repo Actions policy allows `pull_request_target` for that workflow only.

## Why

- With `pull_request`, pull requests from forks get no secrets, so they would get no review.

## Ruled out

- `pull_request`
