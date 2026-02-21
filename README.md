# Claude Code Settings

A power-user setup for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) — Anthropic's CLI for Claude. This repo showcases how to structure custom skills, a persistent memory system, hooks, MCP server configs, and a custom status line for a productive Claude Code workflow.

## What's Here

```
.
├── CLAUDE.md                    # Global instructions (memory rules, skill catalog, failure patterns)
├── settings.json                # Model config, hooks, environment, statusline
├── settings.local.example.json  # Permission allowlist example
├── mcp.example.json             # MCP server configurations
├── statusline.sh                # Custom status bar script
├── hooks/
│   └── check-aws-ttl.sh        # Pre-tool hook: AWS credential lifecycle management
├── memory/                      # Persistent knowledge base
│   ├── memory.md                # Index of all memory files
│   ├── general.md               # Cross-project facts and environment setup
│   ├── domain/                  # Domain-specific knowledge
│   └── tools/                   # Tool configs and workarounds
├── skills/                      # 22 custom skills (invoked via /skill-name)
│   ├── [10 generic skills]      # Strategy, design, Notion workflows
│   └── [12 work-specific]       # Jira, Confluence, Google Workspace (templatized)
└── PLACEHOLDERS.md              # Reference for all {PLACEHOLDER} variables
```

## Skills

Skills are Claude Code's custom slash commands. Each lives in `skills/{name}/` with a `SKILL.md` file defining the prompt and behavior.

### Generic Skills (ready to use)

| Skill | What it does |
|-------|-------------|
| `/dashboard-designer` | Dashboard design framework synthesized from 12 data visualization books |
| `/product-growth-expert` | B2C SaaS growth strategy using Ellis, Balfour, Chen, Verna, Eyal frameworks |
| `/building-unicorn-company` | Strategic advisor for venture-scale SaaS companies |
| `/review-my-doc` | Critique PRDs/Slides/Docs using the two strategy frameworks above |
| `/slides-template` | Google Slides formatting templates |
| `/doc-template` | Google Docs formatting templates (PRDs, memos, status updates) |
| `/knowledge-capture` | Transform conversations into structured Notion documentation |
| `/research-documentation` | Search Notion, synthesize findings, create research reports |
| `/meeting-intelligence` | Prepare meeting materials by gathering context from Notion |
| `/spec-to-implementation` | Turn product/tech specs into concrete Notion tasks |

### Work-Specific Skills (templatized — customize with your values)

These contain `{PLACEHOLDER}` variables. See [PLACEHOLDERS.md](PLACEHOLDERS.md) for what to replace.

| Skill | What it does |
|-------|-------------|
| `/connect-jira` | Verify Jira MCP Docker container is running and API is reachable |
| `/find-active-tickets` | Query active sprint tickets across projects, export CSV, update Google Sheet |
| `/find-blocked-tickets` | Find blocked tickets in current sprint |
| `/find-sprint-tickets` | Filter tickets by sprint and summary, export CSV |
| `/jira-backfill` | One-shot: link ticket to epic + add to sprint + set points |
| `/jira-enhancement` | Create enhancement ticket with formatted description |
| `/jira-prompts` | Library of Jira prompt templates with save mode |
| `/google-workspace-prompts` | Google Docs/Sheets/Slides prompt templates with save mode |
| `/confluence-prompts` | Confluence page templates with save mode |
| `/find-my-artifacts` | Track and display Google Workspace documents |
| `/find-my-prds` | Maintain a list of active PRDs |
| `/find-my-to-dos` | Pull status from weekly docs to build a to-do list |

## Memory System

The `memory/` directory is a structured knowledge base that persists across sessions. Claude reads and writes to it automatically.

- **`memory.md`** — Master index of all memory files
- **`general.md`** — Environment setup, git config, cross-project facts
- **`domain/jira.md`** — Project keys, sprint IDs, board IDs
- **`domain/failure-patterns.md`** — Auto-generated from MLflow traces; Claude silently applies prevention rules
- **`domain/saved-traces.md`** — Bookmarked sessions for skill distillation
- **`domain/artifacts.md`** — Rules for artifact tracking
- **`tools/jira.md`** — Jira MCP known issues and workarounds
- **`tools/mlflow.md`** — MLflow MCP setup and trace management scripts

The key design pattern: Claude is instructed to write to memory files immediately when it learns something worth remembering, then commit and push.

## Hooks

### `hooks/check-aws-ttl.sh` (PreToolUse)

Runs before every Bash tool call. Checks AWS credential TTL and handles refresh through the best available method:

- **tmux**: Opens a synchronous popup for credential refresh
- **macOS**: Tries silent refresh, then opens a new terminal tab
- **Expired**: Blocks the tool call and instructs the user

### Stop Hook (Notification)

Sends a macOS notification when Claude finishes or needs input. Also captures MLflow traces on session stop.

## Status Line

`statusline.sh` displays a rich status bar:

```
repo branch │ S:2 M:1 ?:3 │ $4.52 12m (api 8m) │ +45 -12 │ Opus 4 [normal] v1.2.3 @abc123  aws 47m  ctx 42% (84k/200k)
```

Features:
- Git status with 5-second cache
- Session cost and duration (wall + API time)
- Lines added/removed
- Model name, vim mode, agent name
- AWS credential TTL countdown
- Context window usage with urgency levels (warning at 70%, critical at 90%)

## MCP Servers

`mcp.example.json` shows how to configure four MCP servers:

| Server | Purpose | Transport |
|--------|---------|-----------|
| Jira | Issue tracking (search, create, update, transition) | SSE (Docker) |
| Confluence | Wiki pages (read, create, update, search) | stdio (uv + FastMCP) |
| Universal Doc | Google Workspace (Docs, Sheets, Slides) | stdio (uv) |
| MLflow | Experiment tracking and trace management | stdio (uv) |

## Setup

1. **Clone this repo** into your Claude Code config directory:
   ```bash
   git clone https://github.com/sameulnsr1/claude-settings.git ~/claude-settings-public
   ```

2. **Customize placeholders** — Open [PLACEHOLDERS.md](PLACEHOLDERS.md) and replace all `{PLACEHOLDER}` values with your own. A quick way to find them all:
   ```bash
   grep -r '{[A-Z_]*}' --include="*.md" --include="*.json" --include="*.sh" .
   ```

3. **Copy or symlink** to `~/.claude/`:
   ```bash
   # Option A: Symlink (recommended — keeps repo as source of truth)
   ln -sf ~/claude-settings-public/CLAUDE.md ~/.claude/CLAUDE.md
   ln -sf ~/claude-settings-public/settings.json ~/.claude/settings.json
   # ... etc for each file

   # Option B: Copy everything
   cp -r ~/claude-settings-public/* ~/.claude/
   ```

4. **Set up MCP servers** — Copy `mcp.example.json` to `~/.claude/mcp.json` and configure:
   - Jira: Run the Docker container on port 3000
   - Confluence: Set up your FastMCP server
   - Universal Doc: Install the universal-doc-mcp package
   - MLflow: `pip install mlflow[mcp]`

5. **Make scripts executable**:
   ```bash
   chmod +x ~/.claude/statusline.sh ~/.claude/hooks/check-aws-ttl.sh
   ```

## How Skills Work

Each skill is a directory under `skills/` with at least a `SKILL.md` file. The YAML frontmatter controls:

```yaml
---
name: skill-name              # Invoked as /skill-name
description: What it does      # Shown in skill listings
disable-model-invocation: true # Optional: forces tool-only execution
allowed-tools:                 # Optional: restrict which tools the skill can use
  - Bash
  - mcp__jira__jira_search_issues
---
```

Complex skills (like `knowledge-capture`, `meeting-intelligence`) also include:
- `examples/` — Worked examples for few-shot learning
- `reference/` — Templates and guides
- `evaluations/` — JSON test cases for quality validation

## How the Memory System Works

1. `CLAUDE.md` instructs Claude to read `memory/memory.md` at session start
2. During work, Claude writes new knowledge to the appropriate memory file
3. After changes, Claude commits and pushes to keep the repo in sync
4. The failure patterns file is auto-generated by `refresh_failure_patterns.py` from MLflow trace tags
5. When asked to "reorganize memory", Claude deduplicates, merges, and re-indexes

## Attribution

Built with [Claude Code](https://docs.anthropic.com/en/docs/claude-code) by Anthropic.
