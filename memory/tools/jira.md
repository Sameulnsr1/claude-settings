# Jira — Known Issues & Workarounds

---

- **2026-02**: `jira_rank_issues` fails with `Cannot deserialize value of type java.lang.String from Array value`. MCP server sends array where Jira API expects string. Workaround: drag and drop in Jira UI to reorder issues.
- **2026-02**: `jira_get_boards` may error via MCP tool. Workaround: use Docker container `curl` fallback.
