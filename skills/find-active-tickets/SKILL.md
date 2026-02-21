---
name: find-active-tickets
description: Find all active tickets in current sprint across configured Jira boards, export to CSV, and update Google Sheet
disable-model-invocation: true
allowed-tools:
  - Bash
  - mcp__jira__jira_search_issues
  - mcp__jira__jira_get_boards
  - mcp__jira__jira_get_sprints
  - mcp__jira__jira_get_sprint_issues
  - mcp__universal-doc__clear_spreadsheet_range
  - mcp__universal-doc__write_spreadsheet_range
  - mcp__universal-doc__list_sheets
---

<!-- CUSTOMIZE: Replace {PROJECT_KEYS} with your Jira project keys (e.g., "PROJ1, PROJ2, PROJ3") -->
<!-- CUSTOMIZE: Replace {JIRA_BASE_URL} with your Jira instance URL -->
<!-- CUSTOMIZE: Replace {MCP_DOCKER_IMAGE} with your Docker image name -->
<!-- CUSTOMIZE: Replace {SHEET_ID} with your Google Sheet ID -->
<!-- CUSTOMIZE: Replace {SPRINT_FIELD_ID}, {EPIC_NAME_FIELD_ID}, {EPIC_LINK_FIELD_ID} with your Jira custom field IDs -->

# Find Active Tickets

Find all active tickets that are open, in progress, or in review in {PROJECT_KEYS} Jira boards in the current sprint. Export results to a CSV on the Desktop, update the Google Sheet, and display a summary table.

## Google Sheet Reference

**Sheet ID:** `{SHEET_ID}`
**URI:** `doc://google/spreadsheet/{SHEET_ID}`

**Primary method:** Bash with `python3` calling the Jira REST API directly.
**Fallback:** MCP Jira tools (only if the primary method fails entirely).

## Step 1: Verify Connection

Check the Docker container is running and extract the Jira token:

```bash
CONTAINER_ID=$(docker ps -q --filter ancestor={MCP_DOCKER_IMAGE})
if [ -z "$CONTAINER_ID" ]; then
  echo "ERROR: {MCP_DOCKER_IMAGE} container is not running. Run /connect-jira first."
  exit 1
fi
JIRA_TOKEN=$(docker exec "$CONTAINER_ID" printenv JIRA_TOKEN)
```

Quick-test the API:

```bash
curl -sf --max-time 10 \
  -H "Authorization: Bearer $JIRA_TOKEN" \
  "{JIRA_BASE_URL}/rest/api/2/myself" > /dev/null
```

If the container is not running, tell the user to run `/connect-jira` and stop. If the API returns 401, tell the user their token has expired.

## Step 2: Query Tickets and Export CSV

Run the following as a single `python3` script via Bash. The script handles everything: querying, parsing, epic resolution, CSV export, and summary display.

```bash
python3 << 'PYEOF'
import json, csv, os, sys, re, subprocess
from urllib.parse import quote
from datetime import date

# --- Config ---
JIRA_BASE = "{JIRA_BASE_URL}"
TOKEN = os.popen('docker exec $(docker ps -q --filter ancestor={MCP_DOCKER_IMAGE}) printenv JIRA_TOKEN').read().strip()
if not TOKEN:
    print("ERROR: Could not extract JIRA_TOKEN from container. Run /connect-jira first.")
    sys.exit(1)

JQL = (
    'project in ({PROJECT_KEYS}) '
    'AND sprint in openSprints() '
    'AND status in ("Open", "In Progress", "In Review", "In Development", "Code Review", '
    '"Ready for QA", "In QA", "To Do", "Blocked", "Reopened", "Ready for Development")'
)

FIELDS = "summary,status,assignee,priority,issuetype,{SPRINT_FIELD_ID},{EPIC_NAME_FIELD_ID},{EPIC_LINK_FIELD_ID}"
MAX_RESULTS = 100

def jira_get(url):
    """Use curl subprocess to avoid Python SSL cert issues with corporate CA."""
    result = subprocess.run(
        ["curl", "-sf", "--max-time", "30",
         "-H", f"Authorization: Bearer {TOKEN}",
         "-H", "Content-Type: application/json",
         url],
        capture_output=True, text=True
    )
    if result.returncode != 0:
        raise RuntimeError(f"curl failed (exit {result.returncode}): {result.stderr}")
    return json.loads(result.stdout)

# --- Step 2a: Paginated search ---
all_issues = []
start_at = 0
while True:
    encoded_jql = quote(JQL)
    url = f"{JIRA_BASE}/rest/api/2/search?jql={encoded_jql}&fields={FIELDS}&maxResults={MAX_RESULTS}&startAt={start_at}"
    data = jira_get(url)
    issues = data.get("issues", [])
    all_issues.extend(issues)
    if start_at + len(issues) >= data.get("total", 0):
        break
    start_at += MAX_RESULTS

# --- Step 2b: Parse results ---
def parse_sprint_name(sprint_field):
    """Extract sprint name from the sprint custom field."""
    if not sprint_field:
        return ""
    for entry in sprint_field:
        if "state=ACTIVE" in str(entry):
            match = re.search(r'name=([^,\]]+)', str(entry))
            if match:
                return match.group(1)
    for entry in reversed(sprint_field):
        match = re.search(r'name=([^,\]]+)', str(entry))
        if match:
            return match.group(1)
    return ""

rows = []
epic_keys_to_resolve = set()

for issue in all_issues:
    fields = issue.get("fields", {})
    key = issue.get("key", "")
    project = key.split("-")[0] if "-" in key else ""
    summary = fields.get("summary", "")
    status = fields.get("status", {}).get("name", "") if fields.get("status") else ""
    assignee = fields.get("assignee", {}).get("displayName", "Unassigned") if fields.get("assignee") else "Unassigned"
    priority = fields.get("priority", {}).get("name", "") if fields.get("priority") else ""
    issue_type = fields.get("issuetype", {}).get("name", "") if fields.get("issuetype") else ""
    sprint_name = parse_sprint_name(fields.get("{SPRINT_FIELD_ID}"))
    epic_name = fields.get("{EPIC_NAME_FIELD_ID}") or ""
    epic_link = fields.get("{EPIC_LINK_FIELD_ID}") or ""

    if epic_link and not epic_name:
        epic_keys_to_resolve.add(epic_link)

    rows.append({
        "Project": project, "Key": key, "Summary": summary, "Status": status,
        "Assignee": assignee, "Priority": priority, "Issue Type": issue_type,
        "Sprint Name": sprint_name, "Epic Name": epic_name, "Epic Link": epic_link,
    })

# --- Step 3: Resolve epic names ---
epic_name_map = {}
if epic_keys_to_resolve:
    keys_list = list(epic_keys_to_resolve)
    for i in range(0, len(keys_list), 50):
        batch = keys_list[i:i+50]
        keys_jql = quote(f"key in ({','.join(batch)})")
        url = f"{JIRA_BASE}/rest/api/2/search?jql={keys_jql}&fields=summary&maxResults=50"
        try:
            data = jira_get(url)
            for epic_issue in data.get("issues", []):
                ek = epic_issue.get("key", "")
                es = epic_issue.get("fields", {}).get("summary", "")
                epic_name_map[ek] = es
        except Exception as e:
            print(f"Warning: Could not resolve epics batch: {e}")

    for row in rows:
        if row["Epic Link"] and not row["Epic Name"]:
            row["Epic Name"] = epic_name_map.get(row["Epic Link"], "")

# --- Step 3b: Convert Key and Epic Link to full Jira URLs ---
for row in rows:
    if row["Key"]:
        row["Key"] = f"{JIRA_BASE}/browse/{row['Key']}"
    if row["Epic Link"]:
        row["Epic Link"] = f"{JIRA_BASE}/browse/{row['Epic Link']}"

# --- Step 4: Export CSV ---
csv_path = os.path.expanduser(f"~/Desktop/active_sprint_tickets_{date.today().isoformat()}.csv")
columns = ["Project", "Key", "Summary", "Status", "Assignee", "Priority", "Issue Type", "Sprint Name", "Epic Name", "Epic Link"]

with open(csv_path, "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=columns)
    writer.writeheader()
    writer.writerows(rows)

# --- Step 5: Display summary ---
print(f"\nTotal tickets: {len(rows)}")
print()

project_counts = {}
for row in rows:
    p = row["Project"]
    project_counts[p] = project_counts.get(p, 0) + 1
print("By Project:")
for p in sorted(project_counts):
    print(f"  {p}: {project_counts[p]}")
print()

status_counts = {}
for row in rows:
    s = row["Status"]
    status_counts[s] = status_counts.get(s, 0) + 1
print("By Status:")
for s in sorted(status_counts):
    print(f"  {s}: {status_counts[s]}")
print()

print(f"CSV exported to: {csv_path}")
print()

header = f"{'Key':<16} {'Type':<12} {'Status':<18} {'Assignee':<22} {'Priority':<10} {'Summary':<50} {'Epic Name':<30}"
print(header)
print("─" * len(header))
for row in sorted(rows, key=lambda r: (r["Project"], r["Status"], r["Key"])):
    summary_trunc = row["Summary"][:47] + "..." if len(row["Summary"]) > 50 else row["Summary"]
    epic_trunc = row["Epic Name"][:27] + "..." if len(row["Epic Name"]) > 30 else row["Epic Name"]
    print(f"{row['Key']:<16} {row['Issue Type']:<12} {row['Status']:<18} {row['Assignee']:<22} {row['Priority']:<10} {summary_trunc:<50} {epic_trunc:<30}")

PYEOF
```

## Step 3: Update Google Sheet

After the Python script completes and the CSV is exported, update the Google Sheet with the latest data:

1. **Clear existing data** using `mcp__universal-doc__clear_spreadsheet_range` with URI `doc://google/spreadsheet/{SHEET_ID}` and range `A1:J5000`
2. **Write new data** using `mcp__universal-doc__write_spreadsheet_range` with the same URI, range `A1:J{row_count+1}`, and the full data array (header row + all ticket rows)

The data array format is: `[["Project", "Key", "Summary", "Status", "Assignee", "Priority", "Issue Type", "Sprint Name", "Epic Name", "Epic Link"], [row1...], [row2...], ...]`

## Custom Field Reference

| Field | Custom Field ID | Notes |
|-------|----------------|-------|
| Sprint | `{SPRINT_FIELD_ID}` | List of sprint strings; parse `name=` from the `state=ACTIVE` entry |
| Epic Name | `{EPIC_NAME_FIELD_ID}` | Often `null` — resolve via Epic Link if empty |
| Epic Link | `{EPIC_LINK_FIELD_ID}` | The key of the parent Epic issue |

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| Container not running | Docker container stopped | Tell user to run `/connect-jira` |
| `401 Unauthorized` | Token expired or invalid | Tell user to regenerate their Jira Personal Access Token |
| `Connection refused` / timeout | VPN not connected or Jira down | Tell user to check VPN connection |
| Empty results | JQL matches no issues | Verify sprint is active and project keys are correct |
