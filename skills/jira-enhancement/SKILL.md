---
name: jira-enhancement
description: Create an enhancement ticket with formatted description, epic link, sprint, and story points
allowed-tools:
  - mcp__jira__jira_create_issue
  - mcp__jira__jira_get_issue
  - mcp__jira__jira_update_issue
  - mcp__jira__jira_add_issues_to_epic
  - mcp__jira__jira_add_issues_to_sprint
---

<!-- CUSTOMIZE: Replace {PROJECT_KEY} with your Jira project key -->
<!-- CUSTOMIZE: Replace {EPIC_KEY} with your epic issue key -->
<!-- CUSTOMIZE: Replace {EPIC_NAME} with your epic name -->
<!-- CUSTOMIZE: Replace {SPRINT_ID} with your target sprint ID -->
<!-- CUSTOMIZE: Replace {BOARD_ID} with your board ID -->
<!-- CUSTOMIZE: Replace {STORY_POINTS_FIELD_ID} with your story points custom field ID -->

# Enhancement Ticket Template

Use this when creating a new enhancement ticket (pipeline changes, SLA updates, etc.) and prepping it for sprint planning.

## Prompt

```
Create enhancement ticket in {PROJECT_KEY} with title "[TITLE]" and description:
- Background: [CONTEXT]
- A/C: [ACCEPTANCE_CRITERIA]
```

## What It Does

Creates the ticket and applies all updates in one shot:

| Field | Value |
|-------|-------|
| Project | {PROJECT_KEY} |
| Issue Type | Story |
| Epic Link | {EPIC_KEY} ({EPIC_NAME}) |
| Sprint | {SPRINT_NAME} (Sprint ID: {SPRINT_ID}) |
| Story Points | 0 |

## Description Format (Jira Wiki Markup)

```
h2. Background

[CONTEXT — what changed, why this work is needed, who requested it]


h2. Acceptance Criteria

# [AC_1 — primary data action]
# [AC_2 — pipeline behavior, SLA compliance]
```

## Example

```
h2. Background

The vendor has provided the historical file for ingestion.
Please delete current data and reference the new file in the SFTP bucket.

* *Bucket:* [https://console.aws.amazon.com/s3/buckets/your-bucket?prefix=prod/sftp/your-vendor/]

Moving forward, we expect Weekly Data to be provided.
* *Date Range:* Monday - Saturday of the Previous Week
* *SLA:* Weekly, Wednesday 12:00pm PST

h2. Acceptance Criteria

# Delete all historical data and update with the new file
# Ensure the pipeline runs based on the SLA and uses overwrite/append methodology for backfills
```

## Reference IDs

| Item | ID |
|------|-----|
| Board | {BOARD_ID} |
| Target Sprint | {SPRINT_ID} |
| Alternate Sprint | {SPRINT_ID_ALT} |
| Epic | {EPIC_KEY} ({EPIC_NAME}) |

## Steps Performed

1. `jira_create_issue` — create Story in {PROJECT_KEY} with formatted description
2. `jira_add_issues_to_epic` — link ticket to {EPIC_KEY}
3. `jira_add_issues_to_sprint` — add ticket to sprint {SPRINT_ID}
4. `jira_update_issue` — set `{STORY_POINTS_FIELD_ID}` (story points) to 0

## Input Checklist

Before creating the ticket, confirm these fields:

| Field | Required | Example |
|-------|----------|---------|
| Title | Yes | Vendor Data Backfill |
| Background | Yes | Vendor provided historical file |
| Acceptance Criteria | Yes | Delete historical + replace; pipeline SLA compliance |
| Epic | Default | {EPIC_KEY} (override if needed) |
| Story Points | Default | 0 (override if needed) |
