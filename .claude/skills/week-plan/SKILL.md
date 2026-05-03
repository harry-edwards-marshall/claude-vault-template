---
name: week-plan
description: Set weekly priorities and plan the week ahead with intelligent suggestions based on goals, calendar shape, task effort, and strategic context from Master Index. Replaces the need to run /strategic-overview separately each week.
---

## Purpose

Set priorities and plan the week ahead. Now with **intelligent priority suggestions** based on quarterly goals, calendar capacity, and task effort classification.

## Usage

- `/week-plan` — Plan current week (or next week if run on Friday/weekend)
- `/week-plan next` — Explicitly plan next week
- `/week-plan current` — Force planning current week

---

## When to Use

**Best times:**
- **Monday morning** - Before diving into daily work
- **Friday evening** - Set up next week while context is fresh
- **Sunday evening** - Weekend planning session

---

## Step 0: Demo Mode Check

Check `System/user-profile.yaml` for `demo_mode`. If true, use demo paths.

---

## Step 1: Determine Target Week

Calculate target week (current or next) based on day of week and user parameter.

**Date logic:** Calculate Monday and Friday of the target week from the current date directly (ISO: `date -v+Mon +%Y-%m-%d` or equivalent). The local Todoist MCP uses a personal API key — no user-info step needed.

---

## Step 1.5: MCP Availability Check

**Before gathering context**, check Todoist and Calendar MCPs early:

1. Call Todoist `get_tasks_list(limit=1)` and Calendar `calendar_get_events_with_attendees`.
2. **Calendar is required.** If Calendar fails, stop the skill and prompt the user to reauthenticate.
3. **Todoist is optional.** If Todoist fails (auth error, connection error, timeout):
   - Set a `todoist_available = false` flag for the rest of the skill.
   - Note briefly: "Todoist unavailable — skipping Todoist sections."
   - **Continue with the rest of the skill.**
   - Omit or mark as "Todoist unavailable" any sections that depend on Todoist data.
4. Proceed to Step 2 when Calendar responds successfully (regardless of Todoist status).

---

## Step 2: Context Gathering (ENHANCED)

Gather comprehensive context to inform **intelligent priority suggestions**.

### 2.0 Strategic Context (parallel with 2.1)

Read these files in parallel with the Last Week's Review check:

- `06-Projects/00_Strategic_Overview/Master.md`
- `06-Projects/00_Strategic_Overview/Quarterly_Strategic_Themes.md` (if exists)

Extract and surface as "Strategic Context" section in the output:
- **Vision**: 1-sentence current state of your strategy
- **Top risks or blockers** this quarter (up to 3)
- **Cross-project dependencies** that could affect this week's priorities
- **Any strategic context** from Quarterly Themes that shapes what matters this week

This replaces the need to run `/strategic-overview` every Monday. Use `/strategic-overview` for a deeper ad-hoc dive.

### 2.1 Last Week's Review

Check for `09-Archives/03-Week_Priorities/[last-week-YYYY_WXX]-Weekly_Review.md` (or `03-Week_Priorities/[last-week-YYYY_WXX]-Weekly_Review.md` if still live):
- "Next Week" section → Suggested priorities
- "Carried Over" section → Unfinished tasks
- "Blocked Items" → Things that need resolution
- "Learnings" → Insights to apply

### 2.2 Quarterly Goals Status

```
Use: get_quarterly_goals()
Use: get_goal_status(goal_id) for each goal
```

For each goal, get:
- Current progress (concrete: "2 of 5 milestones complete")
- Linked priorities count
- Weeks since last activity
- Stall warnings

**Identify goals needing attention:**
- Goals with no linked priorities (orphaned)
- Goals with no activity in 2+ weeks (stalled)
- Goals behind expected pace

### 2.3 Open Tasks and Projects

```
Use: list_tasks(include_done=False)
```

**Todoist:** Use Todoist filter syntax with the calculated Monday date:
```
Use: get_tasks_by_filter(query="due before: <next-Monday YYYY-MM-DD> | overdue", limit=100)
```
**Pagination:** If `next_cursor` is present, repeat with `cursor=<next_cursor>` until all tasks are fetched.

Get all open tasks (vault + Todoist) and:
- Classify by effort (deep_work / medium / quick)
- Group by pillar alignment
- Identify P0/P1 items (Todoist p1→P0, p2→P1)
- Find tasks that could advance stalled goals
- **Surface Todoist tasks** in "Tasks by Priority" with source labels
- **Factor Todoist P1/P2** into Intelligent Priority Suggestions (e.g. "You have 3 high-priority Todoist items due Thursday")
- Use `get_projects_list` optionally for project context when suggesting priorities

### 2.4 Calendar Shape Analysis (NEW)

```
Use: analyze_calendar_capacity(days_ahead=7, events=[...from calendar MCP...])
```

Understand the **shape of the week**:

| Day | Type | Largest Block | Best For |
|-----|------|---------------|----------|
| Mon | Stacked (7 meetings) | 45 min | Quick tasks only |
| Tue | Moderate (4 meetings) | 90 min | Medium tasks |
| Wed | **Open** (2 meetings) | **3 hours** | **Deep work day** ✨ |
| Thu | Stacked (6 meetings) | 30 min | Quick tasks only |
| Fri | Moderate (3 meetings) | 2 hours | Medium tasks, wrap-up |

**Week capacity summary:**
- Deep work opportunities: {{count}} days with 2+ hour blocks
- Total deep work hours available: ~{{X}} hours
- Stacked days to avoid scheduling deep work: {{list}}

### 2.5 Task-to-Time Matching (NEW)

```
Use: classify_task_effort(title) for key tasks
Use: suggest_task_scheduling(include_all_tasks=True, calendar_events=[...])
```

Get intelligent matching:
- Which tasks need deep work time?
- Which can fit in gaps?
- Are there enough slots for all deep work?

**Capacity check:**

> "You have 5 deep work tasks totaling ~12 hours.
> You have 2 open days with ~6 hours of deep work capacity.
> 
> ⚠️ **Capacity gap:** Consider deferring 2 deep work items or protecting more time."

### 2.6 Commitments and Follow-ups

```
Use: get_commitments_due(date_range="this_week")
```

Surface things you've committed to that are due this week.

### 2.8 Person References

**Before writing the output**, collect all person names (Key Meetings attendees, commitment references). For each:
1. Check `07-Areas/People/Internal/` and `07-Areas/People/External/` for `Firstname_Lastname.md`.
2. If found, surface context in meeting and commitment sections.
3. If not found: use Glean MCP; create page per CLAUDE.md. Search for "user manual" or "working with me" + name when creating/updating.

---

## Step 3: Intelligent Priority Suggestions (NEW)

**Don't just ask "What are your Top 3?" — Suggest priorities based on analysis.**

### 3.1 Generate Suggestions

Based on the gathered context, generate 4-5 suggested priorities:

**Goal-driven suggestions:**
- "Goal X has no activity in 3 weeks. Suggested priority: {{specific work that advances it}}"
- "Goal Y is at 2 of 5 milestones with 6 weeks left. Suggested priority: Complete milestone 3"

**Commitment-driven suggestions:**
- "You committed to {{X}} with {{person}} — due this week"

**Todoist-driven suggestions:**
- "You have {{N}} high-priority Todoist items due {{day}} — consider as priority"

**Carried-over suggestions:**
- "{{Priority}} carried over from last week — still important?"

**Calendar-aware suggestions:**
- "You have a deep work day Wednesday — good time for {{specific deep work task}}"
- "Friday is light — good for {{wrap-up task}}"

### 3.2 Present Suggestions

> "Based on your goals, tasks, and calendar shape, here's what I suggest for this week:
> 
> **Suggested priorities:**
> 
> 1. **Complete pricing proposal** — Goal 1 (Launch v2.0) needs this to hit milestone 3. You have deep work time Wednesday.
> 
> 2. **Customer interview batch** — Goal 2 (Improve NPS) has no activity in 3 weeks. You could do 2-3 calls on Tue/Thu between meetings.
> 
> 3. **Follow up on Acme contract** — Committed to Sarah by Friday. Meeting Thursday, prep needed.
> 
> 4. **Review team roadmap** — Carried over from last week. Still a priority?
> 
> **Calendar fit:**
> - Priority 1 → Wednesday (3-hour block)
> - Priority 2 → Tue/Thu (between meetings)
> - Priority 3 → Friday (follow-up after Thursday meeting)
> 
> **Does this feel right?** Adjust as needed."

### 3.3 Interactive Refinement

Wait for user to confirm, adjust, or provide different priorities. For each priority confirmed:

```
Use: create_weekly_priority(
  title="...",
  pillar="...",
  quarterly_goal_id="..." or "operational",
  success_criteria="...",
  week_date="YYYY-MM-DD"
)
```

---

## Step 4: Skills Gap Check (if Career system enabled)

If `07-Areas/Career/` exists, check for stale skills that could be developed this week.

---

## Step 5: PKM Improvement Check (Optional)

Check `System/Improvement_Backlog.md` for high-priority improvement ideas worth tackling this week.

---

## Step 6: Generate Week Priorities File

Archive existing `*-Week_Priorities.md` files in `03-Week_Priorities/` to `09-Archives/03-Week_Priorities/` — pure mv, no rename. (Only archives plan files; `*-Weekly_Review.md` files are left untouched.) Create the new week's file as `03-Week_Priorities/YYYY_WXX-Week_Priorities.md` (e.g. `2026_W16-Week_Priorities.md` for week 16 of 2026).

Create updated `03-Week_Priorities/YYYY_WXX-Week_Priorities.md`:

```markdown
# Week Priorities

**Week of:** [Monday YYYY-MM-DD]

---

## 🧭 Strategic Context

**Vision:** [1-sentence current state from Master Index]

**Key risks this quarter:**
- [Risk/blocker 1]
- [Risk/blocker 2]

**Cross-project dependencies:**
- [Dependency affecting this week, if any]

*Source: [[06-Projects/00_Strategic_Overview/Master]] · Use `/strategic-overview` for a deeper dive*

---

## 📊 Week Shape

| Day | Type | Deep Work? | Notes |
|-----|------|------------|-------|
| Mon | Stacked | ❌ | 7 meetings |
| Tue | Moderate | ⚠️ | 90 min block PM |
| Wed | **Open** | ✅ | **Deep work day** (3h morning) |
| Thu | Stacked | ❌ | 6 meetings |
| Fri | Moderate | ⚠️ | 2h block |

**Deep work capacity:** ~5 hours this week
**Best day for focus:** Wednesday

---

## 🎯 Quarterly Goals Context

| Goal | Progress | Status |
|------|----------|--------|
| Launch Product v2.0 | 3 of 5 milestones | On track |
| Improve Customer NPS | 1 of 4 milestones | ⚠️ Stalled (3 weeks) |
| Build Team Capacity | 2 of 3 milestones | On track |

**This week advances:** Goals #1 and #2

---

## 🎯 Top 3 This Week

1. **[Priority 1]** — **[Pillar]** ^week-YYYY-WXX-p1
   - Success criteria: [What done looks like]
   - Quarterly goal: [Q1 Goal #X]
   - **Scheduled:** [Day/time block]
   - Effort: [deep_work / medium / quick]
   
2. **[Priority 2]** — **[Pillar]** ^week-YYYY-WXX-p2
   - Success criteria: [What done looks like]
   - Quarterly goal: [Q1 Goal #X]
   - **Scheduled:** [Day/time block]
   - Effort: [deep_work / medium / quick]
   
3. **[Priority 3]** — **[Pillar]** ^week-YYYY-WXX-p3
   - Success criteria: [What done looks like]
   - Quarterly goal: [Q1 Goal #X] or Operational
   - **Scheduled:** [Day/time block]
   - Effort: [deep_work / medium / quick]

---

## ⚡ Commitments Due This Week

- [ ] [Commitment] — to [person] — due [day]
- [ ] [Commitment] — from [meeting] — due [day]

---

## 📋 Tasks by Priority

### Must Complete (P0)
- [ ] [Task] — Supports: Priority #X — **[Day]** [Todoist/Vault]

### Should Complete (P1)
- [ ] [Task] — Supports: Priority #X — **[Day]** [Todoist/Vault]

### If Time Permits (P2)
- [ ] [Task]

*Include Todoist tasks due this week with source labels.*

---

## 📅 Key Meetings

| Day | Time | Meeting | Prep Needed | Related Priority |
|-----|------|---------|-------------|------------------|
| Mon | [Time] | [Meeting] | [Prep] | Priority #X |
| Tue | [Time] | [Meeting] | [Prep] | — |

*Include People context (role, relationship) from 07-Areas/People for attendees.*

---

## 📊 Pillar Balance

| Pillar | This Week | Balance |
|--------|-----------|---------|
| [Pillar 1] | [Brief description] | 🟩 Good |
| [Pillar 2] | [Brief description] | 🟨 Light |
| [Pillar 3] | [Brief description] | 🟥 Neglected |

---

## 🔄 Carried Over

- [ ] [Task from last week] — [Why it carried over]

---

## 🏁 End of Week Review

*Fill in on Friday*

### Completed
- 

### Didn't Finish
- 

### Learnings
- 

### Next Week Focus
- 

---

*Generated: [Timestamp]*
*Command: /week-plan*
```

---

## Step 7: Track Usage (Silent)

Update `System/usage_log.md`.

---

## Step 8: Summary

After generating the file, provide a summary:

> "Week planned! Saved to `03-Week_Priorities/YYYY_WXX-Week_Priorities.md`
> 
> **Your Top 3 this week:**
> 1. [Priority 1] — Scheduled for [Day]
> 2. [Priority 2] — Scheduled for [Day]
> 3. [Priority 3] — Scheduled for [Day]
> 
> **Week shape:** 2 stacked days, 1 deep work day (Wednesday)
> 
> **Goals advancing:** #1 and #2
> 
> **Heads up:** 
> - [Capacity warning if applicable]
> - [Stalled goal reminder]
> 
> Ready to run `/daily-plan` for Monday?"

---

## MCP Failure Handling

**Calendar is required.** If Calendar fails, the skill stops and prompts the user to reauthenticate.

**Todoist is optional.** If Todoist fails, the skill continues gracefully — skip Todoist-dependent sections and note "Todoist unavailable" in the output.

---

## MCP Dependencies (Updated)

| Integration | MCP Server | Tools Used |
|-------------|------------|------------|
| Calendar | calendar-mcp | `calendar_get_events_with_attendees` |
| Todoist | todoist | `get_tasks_list` (health check), `get_tasks_by_filter`, optionally `get_projects_list`; paginate with `next_cursor` if present |
| Work | work-mcp | `list_tasks`, `get_quarterly_goals`, `get_goal_status`, `create_weekly_priority`, `analyze_calendar_capacity`, `classify_task_effort`, `suggest_task_scheduling`, `get_commitments_due` |
| People / Glean | 07-Areas/People, Glean MCP | Person lookup/create for Key Meetings and commitments per CLAUDE.md |
