---
name: find-sprint-tickets
description: Find tickets matching a filter in a specific sprint and export to CSV
disable-model-invocation: true
allowed-tools:
  - Bash
---

<!-- CUSTOMIZE: Replace {JIRA_BASE_URL} with your Jira instance URL -->
<!-- CUSTOMIZE: Replace {MCP_DOCKER_IMAGE} with your Docker image name -->
<!-- CUSTOMIZE: Replace {PROJECT_KEY} with your Jira project key -->
<!-- CUSTOMIZE: Replace {SPRINT_NAME} with the sprint name to query -->
<!-- CUSTOMIZE: Replace {SUMMARY_FILTER} with the summary search term -->
<!-- CUSTOMIZE: Replace {SPRINT_FIELD_ID}, {EPIC_NAME_FIELD_ID}, {EPIC_LINK_FIELD_ID} with your Jira custom field IDs -->

# Find Sprint Tickets

Find all tickets matching a summary filter in the **{SPRINT_NAME}** sprint and export results to a CSV on the Desktop.

**Method:** Bash with `python3` and `curl` calling the Jira REST API directly.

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

## Step 2: Query and Export

Run the query and export in two steps. First fetch results to a temp file using `curl -G` with `--data-urlencode` (avoids URL encoding issues with parentheses and quotes), then process with a `python3` heredoc script.

### Step 2a: Fetch from Jira

```bash
JIRA_TOKEN=$(docker exec $(docker ps -q --filter ancestor={MCP_DOCKER_IMAGE}) printenv JIRA_TOKEN) && \
curl -s --max-time 30 -G \
  -H "Authorization: Bearer $JIRA_TOKEN" \
  -H "Content-Type: application/json" \
  --data-urlencode 'jql=project = {PROJECT_KEY} AND sprint = "{SPRINT_NAME}" AND summary ~ "\"{SUMMARY_FILTER}\"" ORDER BY key DESC' \
  --data-urlencode 'fields=summary,status,assignee,priority,issuetype,{SPRINT_FIELD_ID},{EPIC_NAME_FIELD_ID},{EPIC_LINK_FIELD_ID}' \
  --data-urlencode 'maxResults=100' \
  "{JIRA_BASE_URL}/rest/api/2/search" -o /tmp/sprint_filter_results.json
```

### Step 2b: Parse, resolve epics, export CSV, display summary

```bash
python3 << 'PYEOF'
import json, csv, os, sys, re, subprocess
from urllib.parse import quote
from datetime import date

JIRA_BASE = "{JIRA_BASE_URL}"
TOKEN = os.popen('docker exec $(docker ps -q --filter ancestor={MCP_DOCKER_IMAGE}) printenv JIRA_TOKEN').read().strip()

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
        raise RuntimeError(f"curl failed (exit {result.returncode})")
    return json.loads(result.stdout)

def parse_sprint_name(sprint_field):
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

data = json.load(open("/tmp/sprint_filter_results.json"))
issues = data.get("issues", [])

rows = []
epic_keys_to_resolve = set()

for issue in issues:
    fields = issue.get("fields", {})
    key = issue.get("key", "")
    project = key.split("-")[0] if "-" in key else ""
    summary = fields.get("summary", "")
    status = (fields.get("status") or {}).get("name", "")
    assignee = (fields.get("assignee") or {}).get("displayName", "Unassigned")
    priority = (fields.get("priority") or {}).get("name", "")
    issue_type = (fields.get("issuetype") or {}).get("name", "")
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

# Resolve epic names
epic_name_map = {}
if epic_keys_to_resolve:
    keys_list = list(epic_keys_to_resolve)
    for i in range(0, len(keys_list), 50):
        batch = keys_list[i:i+50]
        keys_jql = quote(f"key in ({','.join(batch)})")
        url = f"{JIRA_BASE}/rest/api/2/search?jql={keys_jql}&fields=summary&maxResults=50"
        try:
            d = jira_get(url)
            for ei in d.get("issues", []):
                epic_name_map[ei["key"]] = ei["fields"].get("summary", "")
        except Exception as e:
            print(f"  Warning: Could not resolve epics: {e}")

    for row in rows:
        if row["Epic Link"] and not row["Epic Name"]:
            row["Epic Name"] = epic_name_map.get(row["Epic Link"], "")

# Export CSV
csv_path = os.path.expanduser(f"~/Desktop/sprint_filtered_tickets_{date.today().isoformat()}.csv")
columns = ["Project", "Key", "Summary", "Status", "Assignee", "Priority", "Issue Type", "Sprint Name", "Epic Name", "Epic Link"]

with open(csv_path, "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=columns)
    writer.writeheader()
    writer.writerows(rows)

# Summary
print(f"\nTotal tickets: {len(rows)}")
print()

status_counts = {}
for row in rows:
    status_counts[row["Status"]] = status_counts.get(row["Status"], 0) + 1
print("By Status:")
for s in sorted(status_counts):
    print(f"  {s}: {status_counts[s]}")
print()

print(f"CSV exported to: {csv_path}\n")

header = f"{'Key':<16} {'Type':<12} {'Status':<18} {'Assignee':<24} {'Priority':<10} {'Summary':<55} {'Epic Name':<30}"
print(header)
print("─" * len(header))
for row in sorted(rows, key=lambda r: (r["Status"], r["Key"])):
    s = row["Summary"][:52] + "..." if len(row["Summary"]) > 55 else row["Summary"]
    e = row["Epic Name"][:27] + "..." if len(row["Epic Name"]) > 30 else row["Epic Name"]
    print(f"{row['Key']:<16} {row['Issue Type']:<12} {row['Status']:<18} {row['Assignee']:<24} {row['Priority']:<10} {s:<55} {e:<30}")

PYEOF
```

## Custom Field Reference

| Field | Custom Field ID | Notes |
|-------|----------------|-------|
| Sprint | `{SPRINT_FIELD_ID}` | List of sprint strings; parse `name=` from entry |
| Epic Name | `{EPIC_NAME_FIELD_ID}` | Often `null` — resolve via Epic Link if empty |
| Epic Link | `{EPIC_LINK_FIELD_ID}` | The key of the parent Epic issue |

## Key Details

- **Sprint name:** `{SPRINT_NAME}` (this may be a future-state sprint used as a backlog/queue, not an active sprint)
- **JQL uses** `sprint = "{SPRINT_NAME}"` (sprint name filter, not status)
- **Summary filter:** exact phrase using `summary ~ "\"{SUMMARY_FILTER}\""`
- **Important:** Use `curl -G` with `--data-urlencode` for the Jira query to avoid URL encoding issues with parentheses and quotes. Save results to a temp file first, then process with a separate `python3` heredoc script.

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| Container not running | Docker container stopped | Tell user to run `/connect-jira` |
| `401 Unauthorized` | Token expired or invalid | Tell user to regenerate their Jira Personal Access Token |
| `Connection refused` / timeout | VPN not connected or Jira down | Tell user to check VPN connection |
| Empty results | Sprint name changed or no matching tickets | Verify sprint name in Jira board settings |
