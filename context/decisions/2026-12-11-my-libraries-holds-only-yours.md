# My Libraries holds only your libraries; the catalog is browsed from a campaign

**Date:** 2026-12-11
**Status:** accepted

## Decision

- The second tab of Content is "My Libraries": the libraries you made and those shared with you, usable on any of your sites. It is not tied to the site open in the admin.
- The platform catalog is not on My Libraries. It is browsed only from Prayer content's "Add a library", where choosing one adds it to the campaign being edited.
- A library's own page has "Add to a campaign" for anyone who can read the library and writes content on at least one site. It picks a site and a campaign that hasn't ended and doesn't show the library yet, adds it there, and leaves the admin's open site unchanged. Its endpoint (`/api/pt/libraries/:id/campaigns`) visits each site in its own org.

## Why

- Corsac's reasons: "If I click use on one of them, it brings me to a page that I can't do anything with", and "It's confusing to have the global libraries in this My Libraries section." The catalog's "Use" on that tab only opened the library's page, which is read-only for a platform library.
- Without a way to add from a library's page, someone who has just written a library, or was given view access to one, had no next step there.
- The add goes through its own endpoint because naming another site on the usual site endpoints saves that site as the user's open site.

## Ruled out

- Making "Use" on the tab add the library to the campaign being edited: the tab isn't tied to a site or campaign, so it breaks when none is chosen.
- Relabelling "Use" as "Preview" and keeping the catalog there: a second catalog that can't do what people open it for.
- Moving the tab into the personal Library area with templates and blocks: a bigger change to where people look, worth revisiting if one "my things" place is wanted.

## Open

- An operator who opens a private library they don't own sees "Add to a campaign", but the add is refused.
