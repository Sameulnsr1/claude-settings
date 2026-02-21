# MLflow — Known Issues & Workarounds

---

- **2026-02-19**: MLflow MCP server setup — Claude Code loads MCP servers from `mcp.json`, NOT from `settings.json`'s `mcpServers` key. The `mlflow-mcp` config must be in `~/.claude/mcp.json`. Global env vars (`MLFLOW_TRACKING_URI`, `MLFLOW_CLAUDE_TRACING_ENABLED`) stay in `settings.json`. URI: `http://127.0.0.1:5000`. Requires session restart after changes.
- **2026-02-19**: Created `~/tag_traces.py` — interactive CLI to tag MLflow traces. Two modes: default (failure_mode tagging) and `--save` (category + save bookmark for skill distillation). Also supports `--view <trace_id>` to inspect full request/response, `--saved-only` / `--category <name>` filters. Config in `~/.mlflow_failure_modes.json`. Auto-refreshes memory files after tagging.
- **2026-02-19**: Created `~/refresh_failure_patterns.py` — queries traces tagged with `failure_mode` (excluding `none`), groups by mode, writes to `~/.claude/memory/domain/failure-patterns.md`. Flags: `--max N` (default 200), `--days N` (default 30).
- **2026-02-19**: Created `~/refresh_saved_traces.py` — queries traces tagged `save=true`, groups by `category`, writes to `~/.claude/memory/domain/saved-traces.md`. Flags: `--max N` (default 200), `--days N` (default 90).
