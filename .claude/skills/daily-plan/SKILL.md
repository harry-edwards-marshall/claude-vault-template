---
name: daily-plan
description: Generate context-aware daily plan with calendar, tasks, priorities, meeting prep, project pulse, and Todoist→Tasks.md sync. Replaces the need to run /meeting-prep and /project-health separately on most days.
---

## Purpose

Generate your daily plan with full context awareness. Automatically gathers information from your calendar, tasks, meetings, relationships, and weekly progress to create a focused plan with genuine situational awareness.

## Usage

- `/daily-plan` — Create today's daily plan
- `/daily-plan tomorrow` — Plan for tomorrow (evening planning)
- `/daily-plan --setup` — Re-run integration setup

---

## SPEED — Critical Execution Rules

**Target: sub-1-minute execution.** Every round of tool calls costs ~5-10 seconds. Minimise rounds.

1. **Maximise parallelism.** Fire as many independent tool/MCP calls as possible in the SAME message. Never call tools sequentially when they don't depend on each other.
2. **Three rounds maximum** for the entire skill:
   - **Round 1** (parallel): ALL MCP calls + ALL file reads (calendar, week progress, commitments, tasks, Todoist, yesterday's review, existing person pages via glob)
   - **Round 2** (parallel): Any person page reads found in Round 1
   - **Round 3**: Write the plan file + usage log
3. **Do NOT call these MCP tools** — they are too slow and their value can be synthesised:
   - ~~`get_meeting_context`~~ — Synthesise from calendar data + person pages
   - ~~`suggest_task_scheduling`~~ — Synthesise from calendar free blocks + task list
   - ~~`analyze_calendar_capacity`~~ — Calculate day type from calendar events directly (count meetings, sum hours, identify gaps)
4. **Person references**: Only READ existing person pages found via glob. Do NOT create new pages or call Glean during this skill. Note missing pages in the output for later.
6. **Skip reading `System/user-profile.yaml`** — the session context already provides demo_mode=false, journaling=false, calendar=true, todoist=true. Only read it if these values are unknown.
7. **Skip reading `03-Week_Priorities/Week_Priorities.md`** — `get_week_progress()` already returns this data.

---

## Step 0: Quick Checks (No Extra Rounds)

Using knowledge already in context (from CLAUDE.md and session context):
- **Demo mode**: false (known from session context) — proceed normally
- **Journaling**: false (known) — skip journal check
- **Monday gate**: Check if today is Monday. If so and week isn't planned, offer `/week-plan` first.

---

## Step 1: Mega-Parallel Context Gather

Fire ALL of these in a SINGLE parallel tool call batch:

**MCP calls (all parallel):**
- `calendar_get_events_with_attendees` — today's meetings with attendees
- `get_week_progress()` — weekly priority status
- `get_commitments_due(date_range="today")` — commitments due
- `list_tasks` — vault tasks (P0, P1, active)
- Todoist `get_tasks_list(limit=1)` — health check (fails fast if unavailable)
- `get_work_summary` — quarterly goals context

**File reads (all parallel with MCP calls):**
- Yesterday's review: `04-Daily_Priorities/YYYY_MM_DD-Daily_Priorities.md` (yesterday's date)
- Person pages glob: `07-Areas/People/Internal/*.md` and `07-Areas/People/External/*.md`
- Project glob: `06-Projects/**/*.md` — used to calculate last-modified dates for Project Pulse

**Failure handling:**
- **Calendar is required.** If it fails, stop and prompt user.
- **Todoist is optional.** If it fails, note "Todoist unavailable" and continue.

---

## Step 2: Dependent Calls (Only If Needed)

Based on Round 1 results, fire these in parallel:

- **Todoist tasks** (if health check succeeded): `get_tasks_by_filter(query="today | overdue", limit=50)`
- **Person page reads**: For each meeting attendee, read their person page if it exists (found in Round 1 glob). Read all needed pages in parallel.

---

## Step 3: Synthesise & Write

Using all gathered data, synthesise the plan and write it in a single round.

### Calendar Capacity (Synthesised — No MCP Call)

From the calendar events, calculate directly:
- Count meetings and total hours
- Identify free blocks (gaps between meetings)
- Classify day: **stacked** (5+ meetings or 4+ hours), **moderate** (3-4 meetings), **open** (0-2 meetings)
- Recommend work types for free blocks

### Meeting Intelligence (Synthesised — No MCP Call)

For each meeting, combine:
- Calendar data (time, title, attendees)
- Person page context (role, relationship, outstanding items)
- Any matching vault tasks or commitments with attendees

### Task Scheduling (Synthesised — No MCP Call)

Match tasks to free blocks based on:
- Task effort (deep work = 2h+, medium = 30-60min, quick = <30min)
- Available free blocks from calendar analysis
- Weekly priority alignment

### Focus Recommendation

Generate 3 recommended focus items based on:
- P0 tasks (highest weight) — from both vault and Todoist
- Weekly priority alignment (especially lagging priorities!)
- Meeting prep needs
- Commitments due

### Meeting Intelligence (Enhanced — from meeting-prep)

For each meeting today, combine calendar data with person page context:
- **Person context**: role, team, how they like to work (from `## User Manual` or `## How to Work With Me` section if present), last interaction, any open items/commitments
- **Prep signal**: flag if the meeting has a related weekly priority or open commitment
- **Tone calibration**: note communication style for key stakeholders (check their person page for `## User Manual` section)

This surfaces the same context as `/meeting-prep` inline in the plan. For deep strategic meetings or interviews, run `/meeting-prep` separately for a full prep doc.

### Project Pulse (from project-health)

From the Round 1 project glob results, calculate the most recent file modification date per project in `06-Projects/`:
- **🟢 Active** — file modified in last 7 days
- **⚠️ Quiet** — no file modified in 7–14 days
- **🔴 Stalled** — no file modified in 14+ days

Include as a compact table in the output. For stalled projects, surface in "Heads Up". Use `/project-health` for a deeper scan with blockers and next-step analysis.

### Todoist → Tasks.md Sync

After fetching Todoist tasks in Step 2, write a synthesised task list to `05-Tasks/Tasks.md`. Do this in parallel with writing the plan file.

**Merge logic:**
- **P0**: Todoist p1 tasks + vault P0 tasks, sorted by due date
- **P1**: Todoist p2 tasks + vault P1 tasks
- **P2**: Remaining Todoist tasks (p3/p4) + vault P2 tasks
- **P3**: Vault P3 tasks only
- Deduplicate by title (case-insensitive match)
- Label each task with source: `[Todoist]` or `[Vault]`
- If Todoist unavailable, write vault tasks only with note `*(Todoist unavailable — showing vault tasks only)*`

**Format for `05-Tasks/Tasks.md`:**
```markdown
# Tasks

*Last synced: YYYY-MM-DD from /daily-plan*
*(Todoist: available/unavailable)*

## P0 — Must Do
- [ ] Task title [Todoist] — due DATE
- [ ] Task title [Vault]

## P1 — Should Do
- [ ] Task title [Todoist]

## P2 — If Time
- [ ] Task title [Vault]

## P3 — Backlog
- [ ] Task title [Vault]
```

### Archive Old Daily Plans (before writing)

Before writing today's plan, move any existing `.md` files in `04-Daily_Priorities/` that are NOT today's filename to `09-Archives/04-Daily_Priorities/` (pure mv, no rename):

```bash
mkdir -p 09-Archives/04-Daily_Priorities
today_file="04-Daily_Priorities/YYYY_MM_DD-Daily_Priorities.md"
for f in 04-Daily_Priorities/*-Daily_Priorities.md; do
  [[ "$f" != "$today_file" ]] && mv "$f" 09-Archives/04-Daily_Priorities/
done
```

Replace `YYYY_MM_DD` with today's actual date. Run this before the write step.

### Write Output

Create `04-Daily_Priorities/YYYY_MM_DD-Daily_Priorities.md`, update `System/usage_log.md`, and write `05-Tasks/Tasks.md` — all three writes in parallel.

---

## Output Template

Create `04-Daily_Priorities/YYYY_MM_DD-Daily_Priorities.md`:

```markdown
---
date: YYYY-MM-DD
type: daily-plan
integrations_used: [calendar, todoist, tasks, people, work-intelligence]
todoist: {{available/unavailable}}
---

# Daily Plan — {{Day}}, {{DD}} {{Month}} {{YYYY}}

## TL;DR
- {{1-2 sentence summary including week progress}}
- {{X}} meetings today, day is {{stacked/moderate/open}}
- {{Key focus area based on week priorities}}

---

## 📊 Week Progress — Day {{X}} of 5

| Priority | Status | Reality |
|----------|--------|---------|
| {{Priority 1}} | {{status emoji}} | {{What actually happened}} |
| {{Priority 2}} | {{status emoji}} | {{What actually happened}} |
| {{Priority 3}} | {{status emoji}} | {{What actually happened}} |

**The real gap:** {{What needs attention based on lagging priorities}}

---

## 📅 Today's Shape

**Day type:** {{stacked/moderate/open}} ({{X}} meetings, {{Y}} hours)

**Free blocks:**
- {{Time range}} ({{duration}}) — {{Recommended use}}

**Best for:** {{Quick tasks only / Medium tasks / Deep work opportunity}}

---

## 🎯 Today's Focus

**If I only do three things today:**

1. [ ] {{Focus item 1}} *(supports Week Priority #X)*
2. [ ] {{Focus item 2}} *(supports Week Priority #Y)*
3. [ ] {{Focus item 3}}

---

## 📍 Meetings

### {{Time}} — {{Meeting Title}}

**With:** {{Names}} — {{role/relationship from People pages}}
**Duration:** {{duration}}
**Context:** {{What this meeting is about, from calendar + person context}}

**Outstanding with {{name}}:**
- {{Task/commitment from vault or commitments}}

**Prep:** {{What to review/prepare}}

---

## 📋 Task Scheduling

| Task | Effort | Suggested Slot | Source |
|------|--------|----------------|--------|
| {{Task}} | Deep work | {{Time block}} | Vault/Todoist |
| {{Task}} | Medium | {{Time block}} | Vault/Todoist |
| {{Task}} | Quick | Between meetings | Vault/Todoist |

---

## 🏗️ Project Pulse

| Project | Last Activity | Status |
|---------|--------------|--------|
| {{Project name}} | {{X days ago}} | 🟢/⚠️/🔴 |

*(🟢 active <7d · ⚠️ quiet 7–14d · 🔴 stalled 14d+) — run `/project-health` for full blocker analysis*

---

## ⚠️ Heads Up

- {{Warning about lagging weekly priority}}
- {{Commitment due today}}
- {{Back-to-back meetings}}
- {{Missing person pages to create later}}
- {{Other flags}}

---

## 🔄 Open Loops Carrying Forward

- [ ] {{Open loop from yesterday's review or previous plans}}

---

*Generated: {{YYYY-MM-DD}}*
*{{Todoist status note if unavailable}}*
*Week progress: {{X}}/{{Y}} priorities on track*
```

---

## MCP Failure Handling

**Calendar is required.** If Calendar fails, the skill stops and prompts the user to reauthenticate.

**Todoist is optional.** If Todoist fails, the skill continues gracefully — skip Todoist-dependent sections and note "Todoist unavailable" in the output.

## MCP Dependencies

| Integration | MCP Server | Tools Used |
|-------------|------------|------------|
| Calendar | calendar-mcp | `calendar_get_events_with_attendees` |
| Todoist | todoist | `get_tasks_list` (health check), `get_tasks_by_filter` |
| Work | work-mcp | `list_tasks`, `get_week_progress`, `get_commitments_due`, `get_work_summary` |
| People | 07-Areas/People (file glob + read) | Read existing pages only — no creation during plan |
| Projects | 06-Projects (file glob) | Used for Project Pulse — last-modified calculation per project |
| Tasks sync | 05-Tasks/Tasks.md (file write) | Merged Todoist + vault task list written after each run |
