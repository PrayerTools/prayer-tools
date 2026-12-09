# Translation: AI in development, a translate button for champions

**Date:** 2026-09-25
**Status:** accepted

## Decision

- Interface and template strings are AI-translated during development and committed to the repo.
- Champion text has an AI translate button. Translations stay editable; editing the source marks the other languages out of date instead of overwriting them.
- Scripture comes from bolls.life and is never AI-translated.
- There is no public "AI translated" label.
- A translator role exists for teams that don't want AI translation.

## Why

- No translation workflow to run or host, and champions get every language without waiting.
- Overwriting edited translations on every source change would lose champions' fixes.

## Ruled out

- Weblate or an in-app translation screen.

## Where it lives now

[plans/README.md](../plans/README.md), [plans/2026-09-25-libraries.md](../plans/2026-09-25-libraries.md)
