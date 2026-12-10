# The mobile app starts from Doxa's Flutter app

**Date:** 2026-09-25
**Status:** accepted

## Decision

- The app is a copy of Doxa's Flutter app (with permission) that becomes its own codebase.
- Identifiers, per-device credentials, the `api.` base URL and the deep-link hosts change.

## Why

- Doxa's app has already shipped, with local reminders, offline content and Tiptap rendering.

## Ruled out

- The Expo-vs-Flutter spike and the unused Pray4Movement prototypes
