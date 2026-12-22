# A directory site hidden until updated is a request with a review time

**Date:** 2026-12-22
**Status:** accepted

## Decision

- Operators have a third choice beside Approve and Unlist: "Hide until updated". The site is not in the public directory and leaves the review list until its team works on it again.
- It is not a status of its own. The entry keeps (or goes back to) `requested`, with `reviewed_at` set to when it was hidden. `directoryReview` in `packages/shared/src/directory.ts` compares that time with the team's latest edit and with `requested_at` each time the page loads.
- An edit is a change to the site, to a campaign, to the site's prayer content, or a new version of a followed library that a person owns. Sign-ups, a campaign reaching its end date and new versions of platform libraries don't count.
- A site that comes back must still meet the review rule: published prayer content, and a campaign that is upcoming, or active with someone signed up.
- An approved site can be hidden too; it leaves the directory and needs approval again.

## Why

- Corsac doesn't want to permanently unlist a site that just isn't being updated for a while, and wants it back in the list when its admin starts updating the campaign again.
- Working it out from times already stored needs no migration, no job that wakes sites up, and no delay (Claude's reasoning).
- Changes nobody on the team made would bring quiet sites back for no reason, so they are left out (Claude's reasoning).

## Ruled out

- A new status value: it needs a migration and something to reset it when the team edits.
- Making Unlist itself come back: operators also need a choice that lasts.

## Consequences

- Any code that changes a site, campaign or prayer content for the team must set `updated_at`, or the edit won't bring a hidden site back. Code that changes them on the platform's behalf must not.
- The site's team sees "Waiting for review" while hidden.
- Edits made by an operator through support access count as the team's.
