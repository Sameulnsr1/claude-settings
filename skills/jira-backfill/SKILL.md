---
name: jira-backfill
description: Create or update a backfill ticket with epic link, sprint, and story points
allowed-tools:
  - mcp__jira__jira_get_issue
  - mcp__jira__jira_update_issue
  - mcp__jira__jira_add_issues_to_epic
  - mcp__jira__jira_add_issues_to_sprint
---

<!-- CUSTOMIZE: Replace {PROJECT_KEY} with your Jira project key -->
<!-- CUSTOMIZE: Replace {EPIC_KEY} with your epic issue key -->
<!-- CUSTOMIZE: Replace {SPRINT_ID} with your target sprint ID -->
<!-- CUSTOMIZE: Replace {BOARD_ID} with your board ID -->
<!-- CUSTOMIZE: Replace {STORY_POINTS_FIELD_ID} with your story points custom field ID -->

# Backfill Ticket Update Template

Use this when a new backfill ticket is created and needs to be prepped for sprint.

## Prompt

```
Update backfill ticket [TICKET_KEY]
```

## What It Does

Applies all three updates in one shot:

| Field | Value |
|-------|-------|
| Epic Link | {EPIC_KEY} |
| Sprint | {SPRINT_NAME} (Sprint ID: {SPRINT_ID}) |
| Story Points | 1 |

## Reference IDs

| Item | ID |
|------|-----|
| Board | {BOARD_ID} |
| Target Sprint | {SPRINT_ID} |
| Alternate Sprint | {SPRINT_ID_ALT} |
| Backfill Epic | {EPIC_KEY} |

## Steps Performed

1. `jira_add_issues_to_epic` — link ticket to {EPIC_KEY}
2. `jira_add_issues_to_sprint` — add ticket to sprint {SPRINT_ID}
3. `jira_update_issue` — set `{STORY_POINTS_FIELD_ID}` (story points) to 1
