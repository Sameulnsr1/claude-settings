---
name: doc-template
description: Google Docs formatting templates for PRDs, memos, status updates, and general documents
disable-model-invocation: true
allowed-tools:
  - mcp__universal-doc__create_document
  - mcp__universal-doc__update_document
  - mcp__universal-doc__read_document
---

<!-- CUSTOMIZE: Replace template URLs with your own Google Docs template references -->

# Google Doc Templates

For each Google Doc that I request you to create, follow the format based on what I am creating:

| Type | Template Reference |
|------|-------------------|
| PRD | {PRD_TEMPLATE_URL} |
| Memo | {MEMO_TEMPLATE_URL} |
| Status | {STATUS_TEMPLATE_URL} |
| General | {GENERAL_TEMPLATE_URL} |

When creating a new document, first read the corresponding template reference to match its formatting, structure, and style. Then apply that format to the new document content.

## Known Limitations

The `update_document` tool replaces the **entire document content** rather than editing specific sections. For documents larger than ~5KB, make changes directly in Google Docs instead. Use Google Docs Version History to recover from accidental truncation.
