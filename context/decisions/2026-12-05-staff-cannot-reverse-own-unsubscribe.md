# Staff can't reverse someone's own unsubscribe

**Date:** 2026-12-05
**Status:** accepted

## Decision

- Staff can't reactivate someone who unsubscribed themselves; `unsubscribed_by` lets staff undo only their own unsubscribes.
- Staff send a restart link instead (at most weekly), and one click reactivates.
- CRM consent follows the same rule.
- Notify-form opt-ins count only once confirmed.

## Why

- Corsac wants the admin to be able to help without overriding a person's own stop.
