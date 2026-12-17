# Marketing email: lists, builder, testers

> Plan written 2026-12-17, kept as written. How things work now: the living docs listed in [context/README.md](../README.md) and the decisions in [decisions/](../decisions/).

The marketing layer (`apps/admin/apps/marketing`) grows into a full marketing email tool, for prayer.tools now and for the GO CRM once it runs on Nuxtinator. It has to handle sends like these:

- Campaign creators who have an active or upcoming campaign.
- Everyone subscribed to News from Prayer.Tools.
- Everyone subscribed to News from Prayer.Tools who prayed in this year's Ramadan campaigns.
- On the GO CRM: everyone who has donated, and everyone on the Prayer.Tools and Prayer Global newsletters.

The existing layer is extended, not replaced: its consent checks, suppressions, one-click unsubscribe, complaint pause, throttled delivery and language versions carry over unchanged. It stays in this repo for this whole plan. Moving it to the Nuxtinator monorepo is a separate project afterwards.

## What was decided

Settled in discovery with Corsac on 2026-12-10 to 2026-12-17.

- **Lists are rules.** A list combines conditions with AND, OR and NOT. The layer provides tag, consent purpose, member role, language and date added. Each app adds its own conditions. A hand-made list is "has tag X".
- **Every list sends under a consent purpose.** Rules only narrow who gets the email; consent and suppressions are always checked on top. Purposes are opt-in (News) or opt-out (staff updates, the email series) and stay defined in code. Someone on several lists gets the email once, under the first purpose they are opted into.
- **Build inline, save if useful.** Rules are built in the email's audience step, with "Save as list". Saved lists belong to the org and show their live count and members.
- **Live until sending.** An email follows its lists' current rules until sending starts. Then recipients are fixed (as delivery rows already are), and the email keeps a copy of the rules it used.
- **Cross-site conditions for platform orgs only.** The staff org (and the operator) get conditions that read across sites ("prayed in campaigns …", "champion of an active or upcoming campaign"). They run read-only on the admin connection and return account ids only. Campaign sites never see them.
- **Every org gets the list builder.** It reads like a sentence, so champions can use it too.
- **Two editors.** Platform orgs and the GO CRM get a drag-and-drop builder. Campaign sites keep today's template editor, so champions can't dress up unrelated mail. An operator can switch the builder on for a trusted site. The switch is stored only when on.
- **Builder emails are one layout with translated text.** Moving a section moves it in every language, and translation (by hand or AI) changes only the words. Template-editor emails keep one document per language, as today.
- **Templates:** built-in templates from code, and org templates made in the admin. Personal templates are removed; production has none.
- **Testers** are an org's members plus CRM contacts tagged "tester". Tests go only to them, never to typed addresses.
- **Guardrails:** an operator feed of champion sends with a per-site pause, and automatic pauses on a high complaint rate (exists) or unsubscribe rate (new), each emailing the operators.
- **Clicks are tracked, opens are not.** Links go through a redirect on prayer.tools' own host. That gives per-link counts and a "clicked a link in email X" condition. Per-person click data is never shown on contacts and is deleted after a set period.
- **The MCP tools write builder emails:** full layouts, starting from a template, and translation of text without touching the layout.
- **Not in this plan:** automated series (PR 82's email series stay in code), open tracking, purposes created in the admin, moving the layer to the monorepo.

## Order of work

Each step is one PR. Step 1 is a throwaway prototype that decides step 7. The guardrails come before lists, so champions get the protections before they get the new power.

### 1. Editor prototypes, and choosing one

Two ways to build the drag-and-drop editor, both on Tiptap with the same email-shaped canvas: a palette of blocks to drag in, drag handles to move blocks, a settings panel for the selected block, and the real email HTML in a preview beside it.

- **A. Hand-written nodes.** Each block (button, section with a background, spacer) is a Tiptap node with its own editor HTML, a settings form written for it, and its own case in the shared renderer (`packages/shared/src/tiptap.ts`). A host adds a block by writing all three.
- **B. Component blocks** (the Nuxt Studio pattern). Each block is one definition: its fields, and a Vue render function with email-safe inline styles. The editor node, the settings form, the editor preview and the sent HTML all come from that definition. A host adds a block by writing one file. Blocks render on the server through Vue's server renderer inside any host's renderer, so the worker can render them too.

Both prototypes include prayer.tools' campaign card, so adding a host block can be compared directly. The work is on the `proto/email-builder` branch in `.claude/worktrees/email-builder`, which already has B's block definitions and renderer, A's nodes and renderer cases, the settings forms and the campaign card both ways. Still to do there: the builder shell (palette, canvas, drop indicator, settings panel) and a comparison page in the marketing section that shows both builders over the same starting email.

Choose by:

- How well the canvas matches the sent email (B shows the email's own HTML; A approximates it).
- How the same email looks in Gmail, Apple Mail and Outlook, sent to Mailpit and checked there.
- What adding the campaign card took in each.
- Whether B's token-swap rendering holds up with the host's renderer (inner blocks get the host's styles).

The branch is deleted after the choice. The chosen approach is rebuilt properly in step 7, and the choice is recorded as a decision.

### 2. Guardrails

- **Unsubscribe-rate pause.** It sits beside the complaint-rate gate in `apps/admin/apps/marketing/lib/deliver.ts`, as a new pause reason, with a code-owned threshold. Proposed: 3% of at least 200 sends.
- **Operators hear about pauses.** A host hook is called when an org's sending pauses for complaints or unsubscribes. prayer.tools' host emails the operators through the mail kernel.
- **Operator feed.** A new operator page next to `apps/admin/apps/prayertools/app/pages/admin/pt/sites.vue` lists recent marketing emails across campaign sites: site, subject, status, audience size, sent, complaint and unsubscribe rates, and a preview. It reads on the admin connection, like the other operator views.
- **Per-site pause.** The feed has a "Pause email for this site" switch, stored on the site only while paused. A paused site can't start or schedule sends, and its queued deliveries wait. The host tells the layer through a new "can this org send" check, which the composer shows as the reason.

### 3. Lists: rules, conditions, evaluation

- **Host contract.** `MarketingHost` (`apps/admin/apps/marketing/lib/types.ts`) gains a list of conditions per org. Each condition has a key, its sentence wording, its parameters (a campaign picker, a number of days, a date range, a choice), whether it returns contacts or accounts, and a function that returns the matching ids. Conditions that return accounts are matched to the org's contacts through their linked account.
- **Rules.** A rule is a group (all of / any of, optionally "not") of conditions and nested groups. The layer evaluates each condition to a set of ids and combines the sets. It then takes the org's contacts with a verified email address in that set, and runs them through today's consent and suppression checks under the list's purpose (`collectRecipients` in `apps/admin/apps/marketing/lib/audiences.ts`).
- **Storage.** A new org-owned table of saved lists (name, purpose, rules), with tenant isolation. An email's audience keeps today's audience keys, plus saved lists by id, plus inline rules with their purpose. When sending starts, the email stores a copy of every list's rules and purpose. Code-owned built-in audiences (News from Prayer.Tools, Champions, Staff admins, each campaign's subscribers) stay as they are, and can be used as conditions too.
- **Layer conditions** (every org): has tag, opted into a purpose, member role, language, contact added between dates.
- **Campaign site conditions** (prayer.tools host): subscribed to campaign(s), prayed in the last N days, never prayed, has an active commitment. These come from the subscriptions, commitments and per-person totals (`pt_person_total`), never from raw prayer sessions.
- **Staff org conditions** (prayer.tools host, platform orgs only):
  - Champion of an active or upcoming campaign: members who own or admin a site with such a campaign (`campaignStatus` in `packages/shared/src/setup.ts`).
  - Prayed in campaigns matching a rule, and subscribed to campaigns matching a rule. The rule is a template plus a year, where Ramadan uses PR 82's definition (`ramadanOf` in `packages/shared/src/go-crm.ts`).
  - These run in a read-only transaction on the admin connection, return account ids only, and are registered only when the host says the org is a platform org. A test checks that a campaign site never lists them and that they never return anything but ids.
- **Scale.** Counts run on every change in the audience step, so each condition is a set-based query, with indexes checked against production-sized data (the load-test setup in `scripts/load/`).

### 4. List builder and Lists screen

- **Audience step.** The composer's audience picker (`apps/admin/apps/marketing/app/components/MarketingComposer.vue`) keeps the built-in audience cards and adds "Add a list" (pick a saved one) and "Build a list". Build a list opens the sentence-style builder: "People opted in to *News from Prayer.Tools* who *prayed in Ramadan 2026 campaigns*". The live count and the languages update as you edit. "Save as list" names it.
- **Lists screen.** A new tab beside the emails list: saved lists as cards with their purpose and live count. Opening one shows its rules and its members (name, address, language), paged.
- **Saved list in use.** Editing a list used by a scheduled email warns which emails use it.
- The same builder works in the multi-site composer for conditions every chosen site offers.

### 5. Testers

- **Who.** The org's members with a verified address, plus open contacts tagged "tester" (the tag is code-owned).
- **Test dialog.** "Send test" lists them as avatars, all ticked by default, and sends the language tab in view to each ticked tester, with the test banner. The server checks every recipient against the tester list, and caps a test at a code-owned number of people.
- **The existing self-test** (`apps/admin/apps/marketing/server/routes/api/marketing/test.post.ts`) becomes this dialog, with the signed-in member among the testers.
- **Email series.** Once PR 82 is merged, its series preview sends tests to the same tester list.

### 6. Templates

- **Org templates.** Templates move from the person to the org: one migration that replaces the personal template table and its share table with an org-owned table under tenant isolation. Production has no personal templates. "Save as template" saves to the org.
- **Built-in templates.** They live in code. prayer.tools' host provides them (for example a newsletter, an announcement and a campaign launch), shown in a "Built-in" row with "Copy" (core `DESIGN.md`). The GO CRM's host provides its own later.
- The picker shows built-in templates, then the org's. The multi-site composer offers the built-in templates plus the org templates of the chosen sites.
- The personal-library sharing parts used only by templates go away.

### 7. The drag-and-drop builder

- **The chosen editor** from step 1, built into the composer for orgs whose host says "builder". prayer.tools: the staff org and the operator get it, and campaign sites get the template editor unless an operator turns on "Full email builder" on the site (operator sites page; stored only when on). Every other host gets the builder.
- **Content model for builder emails.** One design and the words per language. The design is the source language's document, with a stable id on every block. Each other language stores the text for each block id: a text block's content, and the text fields of a component block. Rendering a language swaps its text into the design and falls back to the source text where a block isn't translated. Template-editor emails keep today's one document per language. Each email records which editor it was written in, and everything that reads content (rendering, translation, MCP, templates) handles both.
- **Translation.** The language tabs show "N blocks not translated". AI translation sends only the text and writes it back per block.
- **Blocks:** text, heading, list, image, button, columns, section, divider and spacer from the layer, plus host blocks: prayer.tools' campaign card first, prayer content and saved blocks through the existing inserters (`apps/admin/apps/marketing/app/utils/marketing-inserters.ts`).
- **Templates** made in the builder are designs. Using one copies its design into the email.

### 8. MCP tools for builder emails

- **Block format.** The block format in `packages/shared/src/content-blocks.ts` gains the layout blocks (section, columns, button, spacer, host blocks), and `mcpContent` converts both ways for builder emails.
- **Tools.** `email_save_draft` (`apps/admin/apps/marketing/mcp/marketing-tools.ts`) takes an optional template to start from and works with lists: the built-in audiences, saved lists by name, and rules. New tools translate an email's text into a language, and list and read saved lists.
- **Champions.** Champion orgs stay on the template editor through the MCP too.

### 9. Click tracking

- **Rewriting.** At send time each link in a marketing email is rewritten to a short signed link on the public server's `go.` host. The link carries the delivery and the link's position, under a path that can't be a site slug. Unsubscribe, manage, `mailto:` and `tel:` links are left alone. The redirect records the click and forwards to the original address. This keeps click tracking on prayer.tools' own host, as the overview plan requires.
- **Bots.** Clicks from link scanners are ignored where they can be recognized: HEAD requests, and clicks within seconds of delivery.
- **Storage.** An org-owned table of clicks per delivery and link. Counts per link show in the email's stats. A layer condition "clicked a link in email X" uses the rows, and nothing shows clicks per person on a contact.
- **Retention.** A daily worker sweep deletes click rows older than a code-owned period (proposed: 12 months), and the condition only looks back that far.

## Tests

- **Marketing tests** (`apps/admin/apps/marketing/test/`): rule evaluation and set combination, purpose and suppression on top of rules, rules copied at send start, the unsubscribe-rate pause, tester-only test sends, builder content rendering per language with fallback, link rewriting with the excluded links left alone.
- **Worker and RLS tests:** the new org-owned tables carry tenant isolation (`apps/worker/test/isolation.test.ts`), cross-site conditions are read-only and offered only to platform orgs, and the click sweep deletes only expired rows.
- **Smoke** (`bun run smoke`): build a list in the staff org, send a test to a tester, send to the list, click a link.

## Risks

- **Cross-site reads in admin requests are new.** They must stay read-only, return only account ids, and be fast enough for live counts across hundreds of campaigns.
- **Two content shapes in one pipeline.** Builder and template emails are stored differently. The difference should stay inside rendering and editing, never in delivery.
- **Live campaign email.** Every change to audiences and delivery lands in a system already sending to intercessors. Tests come first in those PRs.
- **The template limits looks, not content.** Off-topic champion sends are caught by the feed and the auto-pauses, after the fact.
- **Tracked links** can look more like spam to filters, and link scanners create false clicks.

## Docs

Decision files (lists always under a purpose, per-site builder switch, clicks only, org templates only, the chosen editor) and the living-doc updates (`context/features/staff-org-email.md`, a new feature doc for lists) are written separately from the feature PRs.
