---
name: confluence-prompts
description: Confluence page references and prompt templates for reading/updating Confluence pages
disable-model-invocation: true
allowed-tools:
  - mcp__confluence__get_page_content
  - mcp__confluence__search_pages
  - mcp__confluence__update_page
---

<!-- CUSTOMIZE: Replace {CONFLUENCE_BASE_URL} with your Confluence instance URL -->
<!-- CUSTOMIZE: Replace page names and IDs in the Key Pages table with your own -->

# Confluence Prompts

**Routing:** Check `$ARGUMENTS` to determine the mode:
- `$ARGUMENTS` is empty or matches a page/template name → **Browse mode**: Display the Key Pages table and Saved Templates, then ask which one the user wants to use. If $ARGUMENTS matches a page or template name, jump directly to it.
- `$ARGUMENTS` contains `save` → **Save mode**: Capture the most recent Confluence operation from the conversation as a reusable template. Follow the [Save Mode](#save-mode) instructions below.

## Key Pages

| Page | Page ID |
|------|---------|
| {PAGE_NAME_1} | {PAGE_ID_1} |
| {PAGE_NAME_2} | {PAGE_ID_2} |
| {PAGE_NAME_3} | {PAGE_ID_3} |

When the user references a Confluence page by name, use the page ID from the table above. If $ARGUMENTS matches a page name, look up the matching page and retrieve its content.

## Save Mode

When `$ARGUMENTS` contains `save`, follow these steps to capture the most recent Confluence operation as a reusable template.

### Step 1: Find the Confluence Operation

Review the conversation for the most recent Confluence tool call(s). Look for:
- `confluence_create_page`
- `confluence_update_page`
- `confluence_get_page`
- `confluence_get_page_by_title`
- `confluence_add_comment`
- `confluence_attach_file`

If no Confluence operation is found in the conversation, tell the user: "No Confluence operation found in this conversation. Run a Confluence operation first, then use `/confluence-prompts save` to capture it." Then stop.

### Step 2: Extract Details

From the tool calls and their parameters, extract:
- **Space key** (e.g., DEV, TEAM)
- **Page title**
- **Page ID** (if known)
- **Content** created or updated (headings, sections, tables, macros)
- **Parent page** (if the page was created under a specific parent)
- **Tool calls made**, in order, with what each one accomplished

### Step 3: Ask for a Name

Ask the user for a short descriptive name for this template (e.g., "sprint-notes", "status-update"). This name will be used as the filename.

### Step 4: Generate the Template File

Create a `.md` file at `~/.claude/skills/confluence-prompts/{name}.md` following this format:

```markdown
# [Descriptive Title]

Created: [YYYY-MM-DD]
Space: [SPACE_KEY]
Page ID: [page_id] (if known)
Parent Page: [parent page title or ID] (if applicable)

## Page Template

**Title:** [page title]
**Space:** [SPACE_KEY]

### Content
\`\`\`
[The page content exactly as it was sent to Confluence, in storage or markdown format]
\`\`\`

## Steps to Recreate
1. `[tool_name]` — [what it does and key parameters]
2. `[tool_name]` — [what it does and key parameters]
```

Omit any sections that don't apply.

### Step 5: Update SKILL.md

Add a reference line to the [Saved Templates](#saved-templates) section at the bottom of this file:
```
- **[Descriptive Title]** — See [{name}.md]({name}.md)
```

### Step 6: Confirm

Tell the user: "Template saved to `~/.claude/skills/confluence-prompts/{name}.md` and added to the Saved Templates index."

## Saved Templates

_(none yet — use `/confluence-prompts save` after a Confluence operation to capture the first one)_
