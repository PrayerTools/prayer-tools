# Account deletion and the nightly cleanup

**Date:** 2026-11-16
**Status:** accepted

## Decision

- "Delete my data" deletes a Google/Apple-only account unless something still ties it (operator, team, app install, password, records), and the reply names the reason.
- The nightly cleanup still keeps any account with a provider link.

## Why

- The cleanup would otherwise silently delete champions who signed up with Google and built a personal library.
