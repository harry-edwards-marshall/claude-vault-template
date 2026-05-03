# Claude OS

A personal knowledge and productivity operating system built on Claude Code. PARA-based organisation, custom MCP servers, and AI-powered workflows — all in Markdown, all in one place.

---

## What This Is

Claude OS turns your vault into an active thinking partner, not a passive note store. Claude Code can read, write, and reason across your whole knowledge base — helping you plan weeks, synthesise research, track projects, and write documents.

Everything is Markdown. Everything links together.

---

## Quick Start

See [`SETUP.md`](./SETUP.md) for step-by-step onboarding. The short version:

1. Clone this repo and open the folder in Claude Code
2. Fill in `CLAUDE.md` with your details (`{{YOUR_NAME}}`, `{{YOUR_COMPANY}}`, etc.)
3. Fill in `System/user-profile.yaml` and `System/pillars.yaml`
4. Connect your MCPs in `.mcp.json`
5. Run `/health-check` to verify everything is working

---

## How to Use It

Open the vault in Claude Code (desktop app or CLI), then use slash commands:

```
/daily-plan          → Generate today's plan from calendar + tasks + priorities
/week-plan           → Set weekly priorities
/week-review         → Review the week's progress and capture learnings
/daily-review        → End-of-day review with learning capture
/strategic-overview  → Surface your strategic context
/meeting-prep        → Prepare for an upcoming meeting
/project-health      → Scan all projects for status and blockers
/interview-analysis  → Analyse a customer interview transcript
/product-brief       → Extract a product idea and generate a PRD
/new-project         → Create a new project with hub and Master.md
/journal             → Write a journal entry (morning or evening)
/health-check        → Audit MCPs, hooks, and vault files
/xray                → Find orphaned files, dead links, stale inbox items
/cleanup             → Vault hygiene — route inbox items, fix filenames
/improve             → Surface system friction and improvement ideas
```

---

## Folder Structure

```
00-Inbox/            → Capture zone for unprocessed items
01-Quarter_Goals/    → Quarterly objectives and OKRs
02-Week_Priorities/  → This week's focus areas
03-Daily_Priorities/ → Daily plan files (YYYY_MM_DD.md)
04-Tasks/            → Active task backlog (Tasks.md)
05-Projects/         → Strategic work, organised into numbered hubs
06-Areas/            → Ongoing responsibilities (People, domain areas…)
07-Resources/        → Research, interviews, reference material
08-Archives/         → Completed projects and old plans
System/              → User profile, pillars, metrics, session learnings
core/                → Internal MCP servers
.claude/             → Skills, hooks, agents, MCP configs
```

### Projects (`05-Projects/`)

Each project is a numbered folder under `05-Projects/`. Example structure:

| # | Project | Purpose |
|---|---------|---------|
| 00 | Strategic Overview | High-level vision and strategy |
| 01 | Project Alpha | First strategic initiative |
| 02 | Project Beta | Second strategic initiative |

Each project has a `Master.md` answering: What? Why? Done when? Next?

> Start with `/new-project` to create your first project.

---

## Integrations

### External MCPs (connected services)

Configure these in `.mcp.json`. Connect whichever apply to your stack:

| Service | What it does |
|---------|-------------|
| **Atlassian (Jira + Confluence)** | Read/write tickets, pages, search |
| **Todoist** | Task and project management |
| **Slack** | Read channels, send messages, search |
| **GitHub** | PRs, issues, actions |
| **Calendar (Apple)** | Events, capacity analysis, attendee lookup |

### Internal MCP Servers (`core/mcp/`)

These run locally and power the planning workflows:

| Server | Purpose |
|--------|---------|
| `calendar_server.py` | Apple Calendar via EventKit — events, capacity, attendees |
| `work_server.py` | Goals, weekly priorities, tasks, pillar alignment, focus suggestions |

---

## Hooks (`.claude/hooks/`)

Hooks are shell scripts that run automatically at Claude Code lifecycle events:

| Hook | When it fires | What it does |
|------|--------------|-------------|
| `session-start.sh` | Session opens | Injects strategic context (pillars, goals, week priorities) |
| `session-end.sh` | Session ends | Logs session close time |
| `context-injector.cjs` | Session opens | Loads relevant context when needed |
| `ensure-mcp-user-scope.cjs` | PreToolUse | Validates MCP scope settings |

> Hooks only work in Claude Code desktop/CLI — not in Cursor or the web app.

---

## Agents (`.claude/agents/`)

Specialist AI agents for specific domains. Claude delegates to these for focused tasks:

- `product-manager.md` — Product strategy, PRDs, roadmaps
- `research-analyst.md` — Research synthesis, report creation
- `competitive-analyst.md` — Competitor intelligence, SWOT analysis
- `business-analyst.md` — Requirements, process mapping
- `ui-designer.md` — Interface design and UX
- `market-researcher.md` — Market sizing, segmentation, trends
- `customer-success-manager.md` — Account health, retention
- `legal-advisor.md` — Contracts, compliance, IP
- `product-feedback-synthesizer.md` — Customer feedback synthesis
- `project-management-experiment-tracker.md` — A/B tests, experiment tracking

---

## Skills

30+ active skills covering planning, review, research, and document creation. Role-specific skills (sales, engineering, design, finance, etc.) live in `.claude/skills/_available/` — activate them by moving the folder into `.claude/skills/`.

---

## File Conventions

- **Date format:** `YYYY_MM_DD`
- **Multi-word names:** Separated by underscores (`Jane_Smith`, `Acme_Corp`)
- **File segments:** Separated by hyphens (`2026_04_09-Jane-Topic.md`)
- **Meeting notes:** `YYYY_MM_DD-Participant1-Participant2-Topic.md`
- **Interview transcripts:** `YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_transcript.md`
- **Person pages:** `Firstname_Lastname.md` in `06-Areas/People/`

---

## Context Files

The files Claude reads most often to understand current state:

| File | Purpose |
|------|---------|
| `01-Quarter_Goals/Quarter_Goals.md` | Current quarterly objectives |
| `02-Week_Priorities/Week_Priorities.md` | This week's focus |
| `03-Daily_Priorities/YYYY_MM_DD.md` | Today's plan |
| `04-Tasks/Tasks.md` | Active task backlog |
| `05-Projects/00_Strategic_Overview/Master.md` | Strategic overview |
| `System/user-profile.yaml` | Your profile, preferences, integrations |
| `System/pillars.yaml` | Strategic pillars |

---

## Strategic Pillars

Define your pillars in `System/pillars.yaml`. These are the 3–5 themes that all work maps to. Claude uses them to align suggestions, daily plans, and project health checks.

Example:
1. **Ship the product** — Get v1 to market
2. **Customer trust** — Quality and reliability
3. **Team capability** — Hiring and enablement

---

## Maintenance

```
/health-check    → Full audit of MCPs, hooks, skills, vault files
/vault-audit     → Validate skill references, MCP configs, settings
/xray            → Find orphaned files, dead wikilinks, stale items
/cleanup         → Route inbox items, fix filenames, archive old plans
/improve         → Surface friction and prioritise improvements
```
