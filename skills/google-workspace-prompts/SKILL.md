---
name: google-workspace-prompts
description: Unified prompts for creating and managing Google Docs, Sheets, and Slides
allowed-tools:
  - mcp__universal-doc__create_document
  - mcp__universal-doc__read_document
  - mcp__universal-doc__update_document
  - mcp__universal-doc__search_documents
  - mcp__jira__jira_get_issue
  - mcp__jira__jira_search_issues
---

# Google Workspace Prompts

A unified collection of prompts for authoring and managing Google Docs, Sheets, and Slides.

**Routing:** Check `$ARGUMENTS` to determine the mode:
- `$ARGUMENTS` is empty or matches a prompt name → **Browse mode**: Display the Available Prompts table and ask which one the user wants to use. If $ARGUMENTS matches a prompt name, jump directly to it.
- `$ARGUMENTS` contains `save` → **Save mode**: Capture the most recent Google Workspace operation from the conversation as a reusable template. Follow the [Save Mode](#save-mode) instructions below.

## Available Prompts

| Prompt | Type | File |
|--------|------|------|
| _(none yet — use save mode to add prompts)_ | | |

## Usage

Tell the agent which prompt to use by name. For example:
- "Use the [prompt name] prompt to create/update the document"

## Save Mode

When `$ARGUMENTS` contains `save`, follow these steps to capture the most recent Google Workspace operation as a reusable template.

### Step 1: Find the Google Workspace Operation

Review the conversation for the most recent Google Workspace tool call(s). Look for:
- `create_document`
- `update_document`
- `read_document`
- `search_documents`
- `write_spreadsheet_range`
- `append_spreadsheet_rows`
- `add_slide`

If no Google Workspace operation is found in the conversation, tell the user: "No Google Workspace operation found in this conversation. Run a Google Docs/Sheets/Slides operation first, then use `/google-workspace-prompts save` to capture it." Then stop.

### Step 2: Extract Details

From the tool calls and their parameters, extract:
- **Document type** (Google Docs, Sheets, or Slides)
- **Document title/name**
- **Document URI** (if available, e.g., `doc://google/document/...`)
- **Content or structure** created/updated (headings, sections, data layout)
- **Tool calls made**, in order, with what each one accomplished
- **Any related Jira tickets or external links** referenced in the content

### Step 3: Ask for a Name

Ask the user for a short descriptive name for this template (e.g., "weekly-report", "status-update"). This name will be used as the filename.

### Step 4: Generate the Template File

Create a `.md` file at `~/.claude/skills/google-workspace-prompts/{name}.md` following this format:

```markdown
# [Descriptive Title]

Created: [YYYY-MM-DD]
Type: [Google Docs | Google Sheets | Google Slides]
Document: [URL or URI if available]

## Background
[One or two sentences describing what this document is for and when to use it]

## Content Structure
[Outline the sections, headings, or data layout that was created]

## Steps to Recreate
1. `[tool_name]` — [what it does and key parameters]
2. `[tool_name]` — [what it does and key parameters]
```

Omit any sections that don't apply.

### Step 5: Update SKILL.md

Add a row to the **Available Prompts** table in this file:
```
| [Descriptive Title] | [Type] | [{name}.md]({name}.md) |
```

### Step 6: Confirm

Tell the user: "Template saved to `~/.claude/skills/google-workspace-prompts/{name}.md` and added to the Available Prompts table."
