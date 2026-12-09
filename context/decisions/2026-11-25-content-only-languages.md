# Content-only languages

**Date:** 2026-11-25
**Status:** accepted

## Decision

- Any ISO 639-1 language (generated into code by `scripts/generate-languages.ts`) can be added as "Content only": content in it, interface in English.
- The default language must be a translated UI language (the server refuses otherwise).
- Content-only languages aren't text-translation targets.
- New sites start English-only, and libraries can hold content-only languages.

## Why

- Champions pray in languages the interface isn't translated into; they can still create content in them (Corsac).
- A dropdown was confusing (Corsac).
- Accepted cost: every language code is a reserved slug.

## Ruled out

- A dropdown
- Ticking every UI language by default
