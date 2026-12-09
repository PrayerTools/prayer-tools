# A CLI manages platform libraries over OAuth

**Date:** 2026-11-16
**Status:** accepted

## Decision

- `bun pt` (`apps/cli`) signs in through the browser (OAuth code + PKCE, loopback callback, dynamic client registration) with a `pt.operator.libraries` scope. Operator routes re-check `users.is_admin` on every call.
- The `local` profile is the default; `--prod` or `--profile` switches; every write asks for confirmation unless `--yes`.
- `push` takes a folder, previews, and writes drafts; `--publish` releases. Packs carry a stable `key` matched before the title.
- `push` refuses to overwrite entries edited in the admin since the last push unless `--overwrite`; `pull` takes those edits back.
- `delete` refuses while sites follow the library; `--detach` freezes each follower's copy first.
- Production is the source of truth; pack folders are scratch space.

## Why

- Content packs went in through a raw database URL.
- Browser sign-in works for Google-only accounts, keeps passwords out of the terminal and can be revoked under Connected apps.
- Losing operator rights must end access at once.
- Publishing on production changes every following site, so drafts come first.

## Ruled out

- Password login or personal API tokens.
- A binary or npm package: the users are developers with the repo.
- Matching packs by title: a rename would duplicate the library.

## Where it lives now

[README.md](../../README.md) (CLI for platform libraries), [plans/2026-09-25-libraries.md](../plans/2026-09-25-libraries.md)
