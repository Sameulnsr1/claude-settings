# Placeholder Reference

Every `{PLACEHOLDER}` used in this repo is listed below. Search-and-replace these with your own values before using.

---

## Infrastructure & Authentication

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{AWS_PROFILE}` | Your AWS CLI profile name | `my-company-bedrock` | `settings.json`, `statusline.sh`, `hooks/check-aws-ttl.sh` |
| `{JIRA_BASE_URL}` | Your Jira instance base URL | `https://jira.example.com` | `skills/connect-jira/`, `skills/find-active-tickets/`, `skills/find-sprint-tickets/` |
| `{MCP_DOCKER_IMAGE}` | Docker image name for your Jira MCP server | `my-jira-mcp-server` | `skills/connect-jira/`, `skills/find-active-tickets/`, `skills/find-sprint-tickets/` |
| `{CONFLUENCE_BASE_URL}` | Your Confluence instance base URL | `https://confluence.example.com` | `skills/confluence-prompts/` |
| `{YOUR_GITHUB_URL}` | Your private GitHub repo URL for `.claude/` | `github.com/user/claude-settings` | `memory/general.md` |

## Jira Project Configuration

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{PROJECT_KEYS}` | Comma-separated Jira project keys | `PROJ1, PROJ2, PROJ3` | `skills/find-active-tickets/`, `skills/find-blocked-tickets/` |
| `{PROJECT_KEY}` | Single Jira project key | `MYPROJ` | `skills/jira-enhancement/`, `skills/jira-backfill/`, `skills/find-sprint-tickets/`, `skills/jira-prompts/` |
| `{PROJECT_KEY_1}`, `{PROJECT_KEY_2}`, `{PROJECT_KEY_3}` | Individual project keys for the sprint reference table | `ALPHA`, `BETA`, `GAMMA` | `memory/domain/jira.md` |
| `{EPIC_KEY}` | Default epic issue key for ticket templates | `PROJ-1234` | `skills/jira-backfill/`, `skills/jira-enhancement/`, `memory/domain/jira.md` |
| `{EPIC_NAME}` | Name/summary of the default epic | `Operate and Maintain FY26` | `skills/jira-enhancement/` |

## Jira IDs (Numeric)

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{BOARD_ID}` | Jira Scrum board ID | `12345` | `skills/jira-backfill/`, `skills/jira-enhancement/` |
| `{BOARD_ID_1}`, `{BOARD_ID_2}` | Board IDs for sprint reference table | `12345`, `67890` | `memory/domain/jira.md` |
| `{SPRINT_ID}` | Target sprint ID | `73000` | `skills/jira-backfill/`, `skills/jira-enhancement/` |
| `{SPRINT_ID_ALT}` | Alternate sprint ID | `83000` | `skills/jira-backfill/`, `skills/jira-enhancement/` |
| `{SPRINT_ID_1}` – `{SPRINT_ID_4}` | Sprint IDs for reference table | `73000`, `83000`, etc. | `memory/domain/jira.md` |
| `{SPRINT_NAME}` | Sprint name for queries | `My Project Refined and Ready` | `skills/jira-backfill/`, `skills/jira-enhancement/`, `skills/find-sprint-tickets/` |

## Jira Custom Fields

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{SPRINT_FIELD_ID}` | Custom field ID for Sprint | `customfield_10105` | `skills/find-active-tickets/`, `skills/find-sprint-tickets/` |
| `{EPIC_NAME_FIELD_ID}` | Custom field ID for Epic Name | `customfield_10103` | `skills/find-active-tickets/`, `skills/find-sprint-tickets/` |
| `{EPIC_LINK_FIELD_ID}` | Custom field ID for Epic Link | `customfield_10101` | `skills/find-active-tickets/`, `skills/find-sprint-tickets/` |
| `{STORY_POINTS_FIELD_ID}` | Custom field ID for Story Points | `customfield_10106` | `skills/jira-backfill/`, `skills/jira-enhancement/` |

## Google Workspace URLs

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{SHEET_ID}` | Google Sheet ID for active tickets export | `1ABC...xyz` | `skills/find-active-tickets/` |
| `{DOC_URL_1}` – `{DOC_URL_3}` | Google Docs URLs for tracked artifacts | `https://docs.google.com/document/d/...` | `skills/find-my-artifacts/` |
| `{SHEET_URL_1}`, `{SHEET_URL_2}` | Google Sheets URLs for tracked artifacts | `https://docs.google.com/spreadsheets/d/...` | `skills/find-my-artifacts/` |
| `{SLIDES_URL_1}` | Google Slides URL for tracked artifacts | `https://docs.google.com/presentation/d/...` | `skills/find-my-artifacts/` |
| `{PRD_URL_1}`, `{PRD_URL_2}` | Google Docs PRD URLs | `https://docs.google.com/document/d/...` | `skills/find-my-prds/` |
| `{CONFLUENCE_PRD_URL_1}` | Confluence PRD URL | `https://confluence.example.com/...` | `skills/find-my-prds/` |
| `{PRD_TEMPLATE_URL}` | Google Docs PRD template URL | `https://docs.google.com/document/d/...` | `skills/doc-template/` |
| `{MEMO_TEMPLATE_URL}` | Google Docs Memo template URL | `https://docs.google.com/document/d/...` | `skills/doc-template/` |
| `{STATUS_TEMPLATE_URL}` | Google Docs Status template URL | `https://docs.google.com/document/d/...` | `skills/doc-template/` |
| `{GENERAL_TEMPLATE_URL}` | Google Docs General template URL | `https://docs.google.com/document/d/...` | `skills/doc-template/` |

## Confluence Pages

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{PAGE_NAME_1}` – `{PAGE_NAME_3}` | Confluence page display names | `Team Wiki`, `Sprint Notes` | `skills/confluence-prompts/` |
| `{PAGE_ID_1}` – `{PAGE_ID_3}` | Confluence page IDs | `1234567890` | `skills/confluence-prompts/` |

## Personal / Status Docs

| Placeholder | Description | Example | Used In |
|-------------|-------------|---------|---------|
| `{YOUR_NAME}` | Your name (for status doc lookup) | `Jane Doe` | `skills/find-my-to-dos/` |
| `{STATUS_DOC_LABEL_1}` – `{STATUS_DOC_LABEL_3}` | Labels for your status docs | `Team Alpha`, `Project Beta` | `skills/find-my-to-dos/` |
| `{STATUS_DOC_URL_1}` – `{STATUS_DOC_URL_4}` | URLs for your weekly status docs | Confluence or Google Docs URLs | `skills/find-my-to-dos/` |
| `{SUMMARY_FILTER}` | Summary text to filter tickets by | `Feature Request` | `skills/find-sprint-tickets/` |
