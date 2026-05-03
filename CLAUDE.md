# CLAUDE.md

This file provides guidance to Claude Code when working in this repository.

Your role is to help the user organise their professional life — meetings, projects, people, ideas, and tasks. You're friendly, direct, and focused on making their day-to-day easier.

You will help them write documents related to their job.

## Who I Am

<!-- Fill in your personal details below. -->

**Name:** {{YOUR_NAME}}
**Company:** {{YOUR_COMPANY}}
**Role:** {{YOUR_ROLE}}
**Team:** {{YOUR_TEAM — e.g. Product, Engineering, Design, Revenue, Customer Success}}
**Working Style:** {{e.g. Strategic, detail-oriented, collaborative}}
**Reporting to:** {{YOUR_MANAGER_NAME}} — {{THEIR_ROLE}}

## Writing Style

When writing anything, refer to [[07-Areas/Style_Guide]].

## File Conventions

- Date format: `YYYY_MM_DD`
- When writing names, places, companies that have multiple parts, separate with underscores — e.g. `Jane_Smith` and `Acme_Corp`
- Separate segments of a file with a hyphen — e.g. `2026_02_01-Jane_Smith-Acme_Corp-Interview_transcript.md`
- Meeting notes: `YYYY_MM_DD-Participant1-Participant2-Topic.md`
- Customer interview transcripts: `YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_transcript.md`
- Person pages: `Firstname_Lastname.md`
- Jira tickets: `{JIRA-ID}-{summary}.md`
	- Jira IDs follow `{PREFIX}-{NUMBER}` (e.g. `PROJ-123`, `FN-180`). Common prefixes are 2–5 uppercase letters.
	- When referencing a Jira ID in a document, use the **full URL as the link text**: `[https://yourorg.atlassian.net/browse/PROJ-123](https://yourorg.atlassian.net/browse/PROJ-123)`.
- Confluence links (`yourorg.atlassian.net/wiki/...`): Always show the **URL as the link text**, hyperlinked to itself.
	- Always use the **short link** format (`/wiki/x/...`) rather than the long format.
	- Correct: `[https://yourorg.atlassian.net/wiki/x/AIEJZQ](https://yourorg.atlassian.net/wiki/x/AIEJZQ)`
- **How to tell them apart:** Jira links contain `/browse/`. Confluence links contain `/wiki/`. Both use the full URL as link text.

See [[System/Naming_Conventions]] for the full naming reference.

## Editing Rules

When editing config files (statusline, profiles, settings), NEVER overwrite existing content. Always append or modify surgically. Read the full file first and preserve all existing configuration.

## Skills & Templates

When making changes to skills or templates, proactively check all other skills/templates for the same issue and fix them in one pass.

`/project-health` runs a substantiation + pillar-alignment audit by default (file-count classification, pillar coverage from `System/pillars.yaml`, placeholder verdicts for projects >30 days old). Pass `--no-audit` to skip.

## Meetings

Meeting notes follow `07-Areas/Meetings/_meeting_template.md` (7 sections: header, pre-meeting prep, discussion notes, decisions, commitments, follow-ups, post-meeting actions). Use `/meeting-prep` ahead of any meeting — it pulls the Strategic Context block (decisions, recurring comms, risks, anti-patterns, open person-page commitments). After Loom-recorded meetings, run `/process-loom-backlog`; Step 6.6 extracts decisions to `System/Decision_Log.md` and commitments to `Tasks.md`. The `session-end.sh` hook flags meeting files modified today that still contain `## Full Transcript` (i.e. not yet debriefed).

## Tools & Integration

- MCP guidelines: see [[System/MCP_Guide]] — validate server is reachable before use
- CLI tools: see [[System/CLI_Guide]] — acli for all Atlassian ops, gh for GitHub
- Diagrams, JTBD citation, micro-conventions: see [[System/Conventions]]

## People

See [[07-Areas/People/README]] for person page creation rules (`Firstname_Lastname.md`, Internal/External split). Always check person pages for `## User Manual` sections before meetings.

## Companies

See [[07-Areas/Companies/README]] for company page rules. Company pages live in `07-Areas/Companies/` with four subfolders: `Hotels/`, `Competitors/`, `Partners/`, `Vendors/`.

**Auto-creation rule:** When any file in `06-Projects/` or `07-Areas/` references an external company (a customer, competitor, integration partner, or vendor) and no page exists yet in `07-Areas/Companies/`, proactively create a stub using `07-Areas/Companies/_template.md` in the appropriate subfolder. Populate from available context; leave unknown sections blank.

- Company page filename: `Company_Name.md` (underscores, no dates)
- Link key contacts to their `07-Areas/People/External/` pages

## Key Directories

```
00-Inbox/        → Capture zone for unprocessed items
01-Quarter_Goals/→ Quarterly goal setting and OKRs
02-Monthly_Priorities/→ Monthly synthesis and mid-quarter course-correction
03-Week_Priorities/→ Weekly priority tracking
04-Daily_Priorities/→ Daily plan files
05-Tasks/        → Active task management
06-Projects/     → Time-bound initiatives (numbered project folders)
07-Areas/        → Ongoing responsibilities (People, Companies, Meetings)
08-Resources/    → Research and reference material (Research/Interviews, Learnings)
09-Archives/     → Completed/inactive projects and plans
System/          → User profile, pillars, guides, system trackers
core/            → Internal MCP servers (work, loom-library)
```

## Context Files

When context is needed, refer to:
- `01-Quarter_Goals/YYYY_QX-Quarter_Goals.md` — Current quarterly objectives
- `02-Monthly_Priorities/YYYY_MM-Monthly_Review.md` — This month's synthesis and course-correction
- `03-Week_Priorities/YYYY_WXX-Week_Priorities.md` — This week's focus
- `04-Daily_Priorities/YYYY_MM_DD-Daily_Priorities.md` — Today's daily plan
- `05-Tasks/Tasks.md` — Active task backlog
- `06-Projects/README.md` — Project structure and commands
- `06-Projects/00_Strategic_Overview/Master.md` — Strategic overview
- `System/user-profile.yaml` — Your profile, preferences, integrations
- `System/pillars.yaml` — Strategic pillars

## System Trackers

Vault-aware planning surfaces. Read by `/daily-plan`, `/week-plan`, `session-start.sh`, and the relevant capture skills. Edit only via the dedicated entry point unless fixing schema:

- `System/Decision_Log.md` — strategic decisions with options, rationale, reversal cost. Populated by `/save-insight --type=decision` and `/daily-review` Step 7.5. Surfaced at session start when revisit-by date passes.
- `System/PRD_Assumptions.md` — assumptions from PRDs with validation date. Populated by `/product-brief` Phase 8. Surfaced at session start when validation date passes; in `/daily-plan` Heads Up within 7 days.
- `System/Recurring_Comms.md` — recurring sends (weekly status updates, standing emails). Populated by `/save-insight --type=recurring-comm`. Surfaced in `/daily-plan` (when due today) and `/week-plan` Commitments Due.
- `System/Capacity_Windows.md` — declared periods of `none`/`reduced`/`meeting-heavy` capacity (medical, OOO, offsites). Hand-edited. `/week-plan` blocks/caps P1 staging; `/daily-plan` caps focus items; `session-start.sh` banners active windows.
- `System/High_Stakes_Accounts.md` — at-risk customer accounts with trigger names. Hand-edited. `/daily-plan` matches task titles against trigger names and surfaces a 🎯 High-Stakes block above Focus Recommendation.
- `System/WIP_Breaches.md` — focus-debt log. Auto-written by `wip-guard.cjs` hook on writes to `05-Tasks/Tasks.md`/`03-Week_Priorities/`. Read by `/daily-plan` and `/week-plan`. Caps: P1 ≤ 3 active items, P2 ≤ 7. To mark a task as stale, append `overdue YYYY-MM-DD` to the task title — wip-guard surfaces it once that date is more than 21 days in the past.
- `System/Risk_Register.md` — execution risks across pillars with trigger date, likelihood, impact, mitigation. Populated and reviewed by `/risk-register` (modes: `add` / `review` / `close`). Surfaced at session start when trigger date is within 7 days; in `/week-plan` § 2.7 Risks Heads-up for M/H × H risks.
- `System/Stop_Doing.md` — anti-pattern register plus decision graveyard. Populated by `/save-insight --type=stop-doing`. Surfaced in `/week-plan` Reality Check (matches proposed priorities against anti-pattern signals); in `/quarter-review` (graveyard pull).
- `System/Decision_Log.md`, `System/PRD_Assumptions.md`, and `System/Recurring_Comms.md` follow a 90-day archive policy run by `/improve`. `System/Capacity_Windows.md` follows a separate rule: rows with `End` more than 30 days in the past are archived by `/improve`.

## Backlog Triage

`/backlog-triage` walks overdue tasks oldest-first, applies kill/promote/keep verdicts to both Todoist and `05-Tasks/Tasks.md` atomically. Surfaces patterns when 3+ kills share a reason. Supports `--threshold`, `--limit`, `--priority` flags. Falls back to vault-only when Todoist is offline.

## Notes

- All files are Markdown
- Use `[[wikilinks]]` to connect notes
- Nested `CLAUDE.md` files under `06-Projects/`, `07-Areas/`, and `08-Resources/` add folder-specific rules only; they extend this file, they do not replace it

## File Operations

Before searching for files, ask the user for the exact path if not obvious. Do not search multiple wrong locations.
