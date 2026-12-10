# Start anytime campaigns may have a start date

**Date:** 2026-12-10
**Status:** accepted

## Decision

- A start anytime (personal-start) campaign may set a start date. People who sign up before it begin at day 1 on that date, and their reminders wait for it; anyone who signs up later begins at day 1 the day they sign up. Without a start date it starts as soon as it is live, as before.
- Before its start date the campaign is upcoming: the signup form says when it starts and the prayer page says prayer starts on that date.
- The Natural disaster template stays a 4-day campaign on fixed dates from tomorrow, and leaves the campaign type open so the champion can switch it to start anytime; the start date is kept.
- A side campaign always runs on fixed dates.
- Moving the start date later doesn't move people already signed up, as with dated campaigns.

## Why

- Corsac's reason: a crisis campaign should let people start praying right away when they sign up, and someone who finds it a few days late should still start at day 1 of the content. A champion also needs to say it starts tomorrow or later.
- Corsac chose to keep the disaster template on fixed dates by default and offer start anytime as a switch.
- With a start date the crisis campaign keeps handing its people on to the next campaign, which is chosen by start date.

## Ruled out

- Making Natural disaster start anytime by default: a start anytime main campaign has no end of its own and holds the site's main slot until it is ended by hand.
- Using the publish date as the start of a campaign without one, so the hand-on works: not needed once a start date can be set.
- A dated campaign where late joiners start at day 1: a larger change to how days are counted.
- Clearing the start date when a campaign is switched to start anytime: the form shows the date with a Clear button.
