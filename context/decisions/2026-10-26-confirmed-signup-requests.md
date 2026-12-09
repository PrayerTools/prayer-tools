# Signups for confirmed addresses become requests

**Date:** 2026-10-26
**Status:** accepted

## Decision

- A signup for an address already confirmed is saved as a `pt_signup_request` (hashed token, single use, 7 days).
- The person gets an "Add these prayer times?" email with one button, and a browser with the manage cookie adds the times at once.

## Why

- Someone who just picked one or two prayer times shouldn't have to redo that work (Corsac).
- The public form still never changes an already-confirmed address's times by itself, so nobody can add times to someone else's subscription.

## Ruled out

- A manage link only
- Carrying the times in the link
- Listing unjoined campaigns on the manage page
