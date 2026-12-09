# Contact form notifications

**Date:** 2026-10-27
**Status:** accepted

## Decision

- A submission writes core notifications in the same transaction as the inbox thread (badge, bell, digest).
- The default recipients are the site admins (code-owned), and the settings store only an explicit list, plus up to 5 custom questions.
- Answers go on the inbox message, not the CRM contact.
- There's no default assignee.
