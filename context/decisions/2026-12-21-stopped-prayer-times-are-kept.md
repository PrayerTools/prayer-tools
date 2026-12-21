# A stopped prayer time is kept, and leaves every current count

**Date:** 2026-12-21
**Status:** accepted

## Decision

- When a person removes a prayer time (manage page, My prayer, the app, or the stop reminders page), it is stopped and kept (`left_at`), not deleted. It can't be restarted; they add a new one. Leaving a campaign stops all of their times in it the same way.
- Numbers about who is praying now leave stopped times out: the daily prayer goal, the "Prayer times" counts on the public site and in the admin, the intercessor export, and the checks for whether someone is already praying with a campaign.
- Numbers about the whole run keep them: "Time committed" on an ended campaign, the people count of a fixed campaign, and signups so far.
- Its last day is today if today's prayer time has begun, otherwise yesterday, so a 24/7 slot still ahead today opens up at once.
- A campaign anyone has ever had a prayer time in can be ended but not deleted, even when every time is stopped.

A champion removing someone's prayer time in the admin still deletes it.

## Why

Deleting the row erased the history of someone who had been praying. Keeping it means every query that asks "who is praying now" has to filter it out; the review of PR #87 found several that didn't. Corsac approved each fix; the reasons are Claude's, as accepted.

## Ruled out

- Leaving stopped times out of `activeRules` itself: simpler, but "Time committed" would lose the prayer from before the time was stopped.
- Always ending on today: tonight's 24/7 slot would look covered with nobody coming and no reminder sent.
