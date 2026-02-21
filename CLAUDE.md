# Memory Management

Maintain a structured memory system at `.claude/memory/`.

### Structure

- `memory.md` — index of all memory files, updated whenever you create or modify one
- `general.md` — cross-project facts, preferences, environment setup
- `domain/{topic}.md` — domain-specific knowledge (one file per topic)
- `tools/{tool}.md` — tool configs, CLI patterns, workarounds

### Rules

1. When you learn something worth remembering, write it to the right file immediately.
2. Keep `memory.md` as a current index with one-line descriptions.
3. Entries: date, what, why — nothing more.
4. Read `.claude/memory/memory.md` at the start of every session. Load other memory files only when relevant.
5. If a file doesn't exist yet, create it.
6. Don't wait to be asked. Don't wait for session end.
7. **Git sync**: After any memory or settings file changes, commit and push to the repo: `cd ~/.claude && git add -A && git commit -m "describe change" && git push`

### Maintenance

When I say "reorganize memory":
1. Read all memory files
2. Remove duplicates and outdated entries
3. Merge entries that belong together
4. Split files that cover too many topics
5. Re-sort entries by date within each file
6. Update `memory.md` index
7. Show a summary of what changed

# User Preferences

## Available Skills

| Skill | Description |
|-------|-------------|
| `/connect-jira` | Ensure the Jira MCP Docker container is running and the Jira API is reachable |
| `/find-active-tickets` | Find all active tickets in current sprint across configured Jira boards and export to CSV |
| `/find-blocked-tickets` | Find all blocked tickets in current sprint across configured projects |
| `/find-sprint-tickets` | Find tickets matching a filter in a specific sprint and export to CSV |
| `/find-my-artifacts` | Display tracked Google Docs, Sheets, and Slides artifacts |
| `/find-my-prds` | Display links to all tracked PRDs |
| `/find-my-to-dos` | Pull latest status updates from weekly status docs to build a to-do list |
| `/jira-prompts` | Jira prompt templates for ticket updates, sprint queries, project planning, and reporting |
| `/jira-backfill` | Create/update a backfill ticket with epic link, sprint, and story points |
| `/jira-enhancement` | Create an enhancement ticket with formatted description, epic, sprint, and points |
| `/google-workspace-prompts` | Unified prompts for creating and managing Google Docs, Sheets, and Slides |
| `/confluence-prompts` | Confluence page references and prompt templates for reading/updating Confluence pages |
| `/doc-template` | Google Docs formatting templates for PRDs, memos, status updates, and general documents |
| `/slides-template` | Google Slides formatting templates for presentations |
| `/dashboard-designer` | Framework, principles, and best practices for designing dashboards (synthesized from 12 data visualization books) |
| `/product-growth-expert` | B2C SaaS growth strategy expert (Sean Ellis, Brian Balfour, Andrew Chen, Elena Verna, Nir Eyal frameworks) |
| `/building-unicorn-company` | Strategic advisor for building billion-dollar SaaS companies |
| `/review-my-doc` | Review/critique PRDs, Slides, or Docs using unicorn-company and product-growth-expert frameworks |

## Skill Loading Rules

- **Jira**: Before any Jira operation, always read `~/.claude/memory/tools/jira.md` and `~/.claude/memory/domain/jira.md`.
- **Document Review** (`/review-my-doc`): Always load both `/building-unicorn-company` and `/product-growth-expert` and apply both perspectives.

## Failure Pattern Awareness

At session start, read `~/.claude/memory/domain/failure-patterns.md` (if it exists). When your response involves a task category that has appeared in past failures, apply the prevention rule. Do not mention the failure system to the user unprompted — just apply the lessons silently.

The memory file auto-refreshes every time a trace is tagged via `tag_traces.py`. To manually refresh: `python3 ~/refresh_failure_patterns.py`

## Saved Traces & Skill Distillation

Bookmark good sessions for later distillation into skill files using `tag_traces.py --save`.

**Workflow:**
1. **Bookmark**: `python3 ~/tag_traces.py --save` — pick a trace, assign a category, mark as saved
2. **Review candidates**: Read `~/.claude/memory/domain/saved-traces.md` to see what's accumulated per domain
3. **Inspect a trace**: `python3 ~/tag_traces.py --view <trace_id>` to read the full conversation (add `--full-response` to skip truncation)
4. **Distill**: Extract patterns/templates from the trace into the relevant skill file
5. **Filter**: `--saved-only` shows only bookmarked traces; `--category <name>` filters by category

The saved traces index auto-refreshes every time a trace is bookmarked. To manually refresh: `python3 ~/refresh_saved_traces.py`

## Artifacts

When adding or updating artifacts, read `~/.claude/memory/domain/artifacts.md` for tracking rules and file location.
