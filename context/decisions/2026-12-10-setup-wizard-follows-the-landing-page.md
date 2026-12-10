# The setup wizard follows the landing page from the top down

**Date:** 2026-12-10
**Status:** accepted

## Decision

- Setting up a campaign starts with "How do you want to start?" (a template, one of the champion's own, or a blank campaign). Choosing creates the campaign with the template's answers, so there is a page to preview from the next step. A dated campaign the template gives no dates starts tomorrow and runs the template's length, or 30 days, until the champion sets them.
- The landing page is then asked one question at a time, top to bottom, beside the live page, with the part each answer changes outlined: campaign name, header image, color, logo, languages, subtitle, then each section in page order, one stop each. The campaign type, dates, timezone and goal are asked at the "Sign up to pray" section. Languages come before the first text so the rest can be written per language.
- After the landing page: prayer content (with the location prayer guides use), the About page, then Publish. There is no link preview step (see [the description fallback](2026-12-10-description-falls-back-to-why-we-pray.md)).
- A new campaign on a live site starts with the same template choice and continues in the same wizard. A relaunch keeps its own first page, then joins the wizard.
- No goal is preselected: the template's goal waits for the champion's choice until the walk-through passes the signup section.

## Why

- Corsac's reason: the Look and Share page worked better than the forms, because the champion sees what each answer does where it lands on the page. Building the campaign the way a visitor reads it keeps that for every question.
- Corsac placed the campaign type and goal at the signup section, because that is where a visitor commits to a time, and moved prayer content and the About text after the landing page.
- The campaign is created at the start because the preview needs a real page; the placeholder dates exist because a dated campaign can't be saved without them.

## Ruled out

- The tabbed wizard (Campaign, Languages, Content, Look and sharing, Landing page, Publish): answers were given as forms before the champion saw their effect.
- Asking languages after the landing page: the walk-through would have been in one language only.
- Visiting "Our progress" after the signup section: tried, then returned to its page position at Corsac's request.

## Open

- On phones the preview is hidden; the plan put it under the question.
- Choosing the goal outlines only the signup form, not the progress section too.
