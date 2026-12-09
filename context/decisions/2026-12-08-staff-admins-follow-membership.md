# The Staff admins audience follows org membership

**Date:** 2026-12-08
**Status:** accepted

## Decision

- The staff org's "Staff admins" email audience is the org's members with the `admin` role and a verified account address, read from `memberships` each time the audience is counted or sent.
- The generic marketing host supports this as a role audience (`role` on an audience). Missing CRM email channels are created when the audience resolves, since consent and unsubscribes are recorded per channel.
- The audience uses the opt-out purpose `staff_updates`: every admin gets the mail until they unsubscribe. The purpose is not registered with the CRM, so it does not appear in the contact consent panel.
- No tags and no consent rows are written for staff admins.

## Why

- Membership is the source of truth for who is an admin; reading it directly means adding or removing an admin changes the audience with nothing to keep in sync. (Claude's argument, accepted.)
- The marketing layer needs a purpose for every audience: it checks consent per channel and the unsubscribe link records an opt-out on that purpose.
- Corsac: staff admins don't need to see this purpose on contacts; registration only lists a purpose in the panel and allows staff to set it by hand.

## Ruled out

- Tagging staff admins in the staff org's CRM: the tag drifts when someone's role changes.
- Recording an opt-in when someone becomes a staff admin: needs membership hooks and a backfill for a small internal list.
- A switch in the email builder that skips consent: the layer has none, and the unsubscribe link still needs a purpose to write to.
