# A champion MCP connector

**Date:** 2026-11-02
**Status:** accepted

## Decision

- `/mcp` is a remote connector over the oauth layer.
- Tools are task-shaped, one site per call, use admin permissions and are audit-logged.
- The model writes the content and the server only translates.
- Content uses flat block JSON.
- Email is draft-only.
- No personal data except the inbox (CRM/views tools off).

## Why

- The workflows to support: create sites and campaigns, set up prayer content, answer the inbox and draft newsletters. A champion with no site yet must be able to create one from an AI assistant, for example when a crisis breaks (Corsac).
- The limits (one site per call, no personal data, email as drafts only) were chosen with the design; no reason was recorded.

## Ruled out

- Operator tools
- Per-site opt-in
- Markdown
- Base64 images (URL fetch with SSRF guards instead)
