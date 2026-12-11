# Campaign titles shrink to fit, with a soft length hint instead of a limit

**Date:** 2026-12-11
**Status:** accepted

## Decision

The campaign name at the top of the landing page and the ended page sizes itself from its length and the width of the hero. It stays on one line down to a minimum size (24px on phones, 30px on desktop), then wraps in balanced lines. The size is set in CSS from a character count the server renders, so the title doesn't jump when the page loads.

Campaign and site names have no hard length limit. Past 50 characters, the name field in the new-campaign form, the setup wizard and Site settings shows a help line with the count and that shorter names read best.

## Why

The front-end review asked for long titles to get smaller and stay on one line, with a minimum size, and for a recommended maximum of about 50 characters. In the back-end review, AH pointed out that a hard limit leaves someone a letter short. The soft hint was Claude's suggestion to meet both concerns; Corsac accepted it.

## Ruled out

- A hard 50-character limit: it blocks champions over a letter or two, and a long name still reads fine once it shrinks.
- Shrinking in JavaScript after the page loads: the title would render at full size and then jump.
- Size steps by character count alone: they ignore the screen width, so a name sized for desktop would still wrap on a phone.
