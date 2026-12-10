# Project knowledge lives in context/, agent rules in AGENTS.md

**Date:** 2026-12-09
**Status:** accepted

## Decision

- Repo-wide knowledge lives in `context/`: the living docs that state how things are now (`plans/`, `dev-context.md`, `USE_CASES.md`, `features/`, `mobile-app/todos.md`), and `decisions/`, one dated file per decision. `context/README.md` is the index.
- Agent rules live in `AGENTS.md`, with no `CLAUDE.md`, so Claude Code and other AI tools read the same file. `apps/mobile` has its own `AGENTS.md` the same way.
- App-scoped docs stay beside their app (`apps/public/DESIGN.md`, `apps/mobile/`), runbooks stay beside their scripts (`deploy/UPDATING.md`, `scripts/load/README.md`), and `README.md` stays at the root. `context/README.md` lists them.
- Gitignored material (such as `building/`) never moves into `context/`.
- A decision gets its own file in `decisions/` (what, why, ruled out, open). When it changes a current rule, the living doc that owns the rule is updated too, and a decision that reverses an earlier one marks the earlier file superseded.

## Why

- Decisions and their reasons were only in private session logs, where teammates and their agents couldn't see them. Git history shows what changed, not why.
- Most AI tools read `AGENTS.md`, and Claude Code reads it directly when a repo has no `CLAUDE.md` (v2.1.277 and later). One rules file serves all of them.
- Living docs alone lose the reasoning each time they are rewritten; dated decision files alone force a reader to replay every decision to learn the current rules. Both together give the current state and the why.
- The same `context/` layout across repos lets an agent new to a repo start in the same place.

## Ruled out

- Leaving docs in `docs/`, `plans/` and the root: knowledge stays scattered, with no single index.
- Moving app-scoped docs into `context/`: agents load a nested `AGENTS.md` and nearby docs when working in a folder, and people look for an app's design rules beside the app.
- A `CLAUDE.md` alongside `AGENTS.md`, as an `@AGENTS.md` import or a symlink: Claude Code reads `AGENTS.md` itself, and a `CLAUDE.md` in the repo stops it from doing so unless it imports `AGENTS.md`, so the extra file only adds a way to get it wrong.
- One append-only decisions log file: parallel branches conflict on it, and a file per decision gives each one a stable link.
- Fixed file names beyond `README.md` and `decisions/`: they become empty stubs in repos with nothing to put in them.
