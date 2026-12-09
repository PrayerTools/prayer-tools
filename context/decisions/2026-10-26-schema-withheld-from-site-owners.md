# The CRM schema builder is withheld from site owners

**Date:** 2026-10-26
**Status:** accepted

## Decision

- `withholdFromAdmin(['records.schema.manage'])` keeps the CRM schema builder and permissions matrix from site admins.
- The server refuses the routes, and operators lose access too (accepted).
- Unused default contact fields are dropped in code.

## Ruled out

- Hiding in the UI only
- Rewriting `canManage` in middleware
- Per-org role overrides
