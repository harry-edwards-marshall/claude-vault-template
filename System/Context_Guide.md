# Context Guide — 3-Tier System

How this vault manages Claude's context window for maximum efficiency.

---

## The Three Tiers

### Tier 1 — Always Loaded (root CLAUDE.md)

Loaded automatically on every session. Kept under ~600 tokens.

Contains: identity, file conventions, editing rules, key directories, pointers to context files and System/ guides.

**Rule:** If something is only needed for specific tasks (MCP details, CLI commands, diagram guidelines), it belongs in a System/ reference file, not here.

### Tier 2 — Loaded When Relevant (folder CLAUDE.md files)

Each major folder has a CLAUDE.md that loads automatically when Claude reads files in that folder.

| Folder | CLAUDE.md covers |
|--------|-----------------|
| `06-Projects/` | Active projects list, Master.md structure, key commands |
| `07-Areas/` | Sub-areas overview, People conventions |
| `08-Resources/` | Sub-areas, large file warning, reading strategy |
| `08-Resources/Research/Interviews/` | Tiered reading protocol, JTBD file guide |

**Rule:** Folder CLAUDE.md files should be 200-300 tokens each — navigation guide, not documentation.

### Tier 3 — Loaded On Demand (actual content)

Full files loaded only when the task specifically requires them.

**Index-first pattern:**
- Interview research → `INTERVIEW_INDEX.md` first → specific analysis file → transcript only if needed
- JTBD reference → `JTBD_REFERENCE.md` first → `JTBD_Synthesis.md` only for deep evidence
- Strategic context → `Master.md` in `06-Projects/00_Strategic_Overview/` → individual project Master.md

---

## Session Hook Modes

The session-start hook injects context on every session. Control verbosity with flag files:

| Mode | Flag | Output | Tokens |
|------|------|--------|--------|
| **Default** | (none) | Pillars + Q goals + Week top-3 + Urgent tasks + Preference/mistake headers + Recent session files | ~300 |
| **Slim** | `touch .claude/slim` | Pillars + Week top-3 only | ~150 |
| **Verbose** | `touch .claude/verbose` | Full coaching context + deep work capacity | ~800 |

Remove a flag: `rm .claude/slim` or `rm .claude/verbose`

**When to use slim:** Long research or writing sessions where you want maximum thinking room.
**When to use verbose:** Start of week, planning sessions, when coaching context is actively relevant.

---

## /compact vs /clear

| Command | When to use | What it preserves |
|---------|-------------|-------------------|
| `/compact` | Mid-task, context filling up, need continuity | Summary of current file/task focus |
| `/clear` | Between distinct tasks, clean slate needed | Nothing — full reset |

**After `/compact` in a research session:** Re-read the relevant folder CLAUDE.md to reestablish context for the area you're working in.

**Rule of thumb:** `/compact` when you need continuity; `/clear` when switching domains.

---

## Agent Delegation Pattern

For tasks requiring reading 5+ large files, use the Agent tool to spawn a subagent:

1. Subagent reads the heavy context (e.g. 10 interview analyses)
2. Subagent returns a focused summary (~500 tokens)
3. Main context never loads the raw data (~30,000+ tokens)

**Trigger:** Any task requiring more than 3 large files in sequence. Particularly:
- `/jtbd-synthesis` — reads multiple analysis files
- `/competitor-refresh` — already uses parallel agents
- Cross-customer research spanning 5+ customers

---

## System Reference Files

| File | Contains |
|------|----------|
| `System/MCP_Guide.md` | Full MCP platform and internal server reference |
| `System/CLI_Guide.md` | Full acli and gh CLI command reference |
| `System/Conventions.md` | Diagram guidelines, VS Code rules, JTBD citation convention |
| `System/Context_Guide.md` | This file — the 3-tier system explained |
