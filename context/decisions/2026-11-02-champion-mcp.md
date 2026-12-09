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

## Ruled out

- Operator tools
- Per-site opt-in
- Markdown
- Base64 images (URL fetch with SSRF guards instead)
