---
name: jira-prompts
description: Jira prompt templates for common operations like ticket updates, sprint queries, project planning, and reporting
disable-model-invocation: true
allowed-tools:
  - mcp__jira__jira_search_issues
  - mcp__jira__jira_get_issue
  - mcp__jira__jira_update_issue
  - mcp__jira__jira_create_issue
  - mcp__jira__jira_transition_issue
  - mcp__jira__jira_add_comment
  - mcp__jira__jira_get_boards
  - mcp__jira__jira_get_sprints
  - mcp__jira__jira_get_sprint_issues
  - mcp__jira__jira_create_issue_link
  - mcp__jira__jira_add_issues_to_sprint
  - mcp__jira__jira_add_issues_to_epic
---

<!-- CUSTOMIZE: Replace {PROJECT_KEY} references with your actual project keys -->

# Jira Prompt Library

A collection of prompt templates for common Jira operations.

**Routing:** Check `$ARGUMENTS` to determine the mode:
- `$ARGUMENTS` is empty or matches a prompt category → **Browse mode**: Display the available prompt categories and ask which one the user wants to use. If $ARGUMENTS matches a category or template name, jump directly to it.
- `$ARGUMENTS` contains `save` → **Save mode**: Capture the most recent Jira operation from the conversation as a reusable template. Follow the [Save Mode](#save-mode) instructions below.

Reference data (sprint IDs, board IDs, project keys, MCP workarounds) lives in `~/.claude/memory/domain/jira.md` and `~/.claude/memory/tools/jira.md`. Load those files before executing any prompt.

## Ticket Updates

### Update Ticket to Sprint
```
Update this ticket to the target sprint and update the epic link to {EPIC_KEY} in the {PROJECT_KEY} Project with a point value of 1 [TICKET_URL]
```

### Bulk Update Tickets
```
Update these tickets to [STATUS] and assign to [ASSIGNEE]: [TICKET-1], [TICKET-2], [TICKET-3]
```

## Sprint & Board Queries

### Active Tickets in Sprint
```
Show active tickets in [PROJECT] this sprint
```

### Tickets by Assignee
```
What tickets are assigned to [NAME] in the [PROJECT] project?
```

### Sprint Rollover Analysis
```
For the last three sprints, which assignee has had the most tickets roll over in the [PROJECT] project?
```

## Project Planning

### Create Epics from Document
```
I have a document called [FILENAME] that I want to translate into Jira Epics and Tickets.
1. Create new [PROJECT] Epics under [PARENT_TICKET_URL]
2. Each section should be a new Epic using the Split From linking method
3. Based on the requirements, build the necessary tickets and link them to their Epic
```

## Reporting & Analysis

### Bug Analysis
```
How many bugs were opened in the last 10 days in [PROJECT]?
```

### Status Count
```
Count the number of [ISSUE_TYPE] by status in [PROJECT] that are not Done
```

### Blocked Tickets
```
Show all blocked tickets in [PROJECT] and their blockers
```

## Quick Actions

### Transition Ticket
```
Move [TICKET_KEY] to [STATUS]
```

### Add Comment
```
Add a comment to [TICKET_KEY]: "[YOUR_COMMENT]"
```

### Update Story Points
```
Update [TICKET_KEY] to [X] story points
```

### Link to Epic
```
Add [TICKET_KEY] to epic [EPIC_KEY]
```

## Save Mode

When `$ARGUMENTS` contains `save`, follow these steps to capture the most recent Jira operation as a reusable template.

### Step 1: Find the Jira Operation

Review the conversation for the most recent Jira tool call(s). Look for:
- `jira_create_issue`
- `jira_update_issue`
- `jira_add_issues_to_epic`
- `jira_add_issues_to_sprint`
- `jira_transition_issue`
- `jira_create_issue_link`
- `jira_add_comment`

If no Jira operation is found in the conversation, tell the user: "No Jira operation found in this conversation. Run a Jira operation first, then use `/jira-prompts save` to capture it." Then stop.

### Step 2: Extract Details

From the tool calls and their parameters, extract:
- **Project key**
- **Issue type** (e.g., Story, Bug, Task, Enhancement)
- **Fields set** and their values (summary, description, epic link, sprint, story points, etc.)
- **Tool calls made**, in order, with what each one accomplished
- **Any Jira ticket key** created or updated

### Step 3: Ask for a Name

Ask the user for a short descriptive name for this template (e.g., "vendor-backfill", "discovery-story"). This name will be used as the filename.

### Step 4: Generate the Template File

Create a `.md` file at `~/.claude/skills/jira-prompts/{name}.md` following this format:

```markdown
# [Descriptive Title]

Created: [YYYY-MM-DD]
Jira Ticket: [TICKET_KEY] (if one was created/updated)
Epic: [EPIC_KEY] ([epic name])
Sprint: [Sprint Name] (ID: [sprint_id])

## Ticket Template

**Project:** [PROJECT_KEY]
**Issue Type:** [TYPE]
**Summary:** [summary text]
**Epic Link:** [EPIC_KEY]

### Description
\`\`\`
[The description content exactly as it was sent to Jira]
\`\`\`

## Steps to Recreate
1. `[tool_name]` — [what it does and key parameters]
2. `[tool_name]` — [what it does and key parameters]
```

Omit any sections that don't apply (e.g., skip Description if none was set, skip Epic if none was linked).

### Step 5: Update SKILL.md

Add a reference line to the [Saved Templates](#saved-templates) section at the bottom of this file:
```
- **[Descriptive Title]** — See [{name}.md]({name}.md)
```

### Step 6: Confirm

Tell the user: "Template saved to `~/.claude/skills/jira-prompts/{name}.md` and added to the Saved Templates index."

## Dedicated Template Skills

For ticket creation workflows, use these standalone skills instead:

- `/jira-backfill` — Create/update a backfill ticket (epic, sprint, points)
- `/jira-enhancement` — Create an enhancement ticket (formatted description, epic, sprint, points)

## Saved Templates

_(none yet — use `/jira-prompts save` after a Jira operation to capture the first one)_
