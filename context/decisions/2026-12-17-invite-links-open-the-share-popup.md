# Invite buttons in series emails open the site's share popup

**Date:** 2026-12-17
**Status:** accepted

## Decision

The "Invite someone to pray" button in series emails links to the campaign page with `?invite=<referral code>`. The page remembers the code, drops it from the address, and opens the same share popup intercessors see after confirming their account, which gives them a share link carrying their code (`?r=`). The welcome email keeps printing the `?r=` link itself, because that link is meant to be forwarded as it is.

## Why

- Corsac: there was already a popup that opens after people confirm their account; reuse it.

## Ruled out

- A share page or prompt built for the emails: the popup already does this.
