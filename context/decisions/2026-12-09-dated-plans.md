# Plans are dated and kept as written

**Date:** 2026-12-09
**Status:** accepted

## Decision

- Plan files are named `YYYY-MM-DD-<topic>.md` for the day each was written. `plans/README.md` (the overview) and `plans/ideas.md` (the running list of ideas) keep their names.
- A plan says what was intended and why. It changes while its work is ahead of the code; once built it is kept as written, with a note at the top pointing to how things work now.
- How things work now lives in living docs at the top of `context/` (`hosting.md`, `admin-navigation.md`, `dev-context.md`, `features/`) and is updated with the code.
- A change to a built plan's design is a decision file, plus an edit to the living doc that owns it.

## Why

- A plan was right for the day it was written. Rewriting it to follow the code loses what was intended, and turns it into a second, unreliable description of the current system.
- Dated names sort the plans by when they were written and let a later plan for the same area sit beside the first.

## Ruled out

- Updating plans as the code changes (what "the plans are the spec" meant until now).
- A `specs/` folder for current-state docs: "spec" reads as what should be built, the same as a plan.

## Open

- Most areas have no living doc yet; their plan, plus the root README's list of differences, is still the closest description. Living docs get written as areas change.
