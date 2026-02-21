---
name: find-blocked-tickets
description: Find all blocked tickets in current sprint across configured projects
disable-model-invocation: true
allowed-tools:
  - mcp__jira__jira_search_issues
  - mcp__jira__jira_get_sprints
  - mcp__jira__jira_get_boards
---

<!-- CUSTOMIZE: Replace {PROJECT_KEYS} with your Jira project keys (e.g., "PROJ1, PROJ2, PROJ3") -->

# Find Blocked Tickets

Find all tickets in the current sprint of projects {PROJECT_KEYS} that are in the blocked status.

Use JQL to search for issues with status = "Blocked" in the active sprint for each project.

Display results in a table grouped by project with: Key, Summary, Assignee, and any linked blocking issues.
