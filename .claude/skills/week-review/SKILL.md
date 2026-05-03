---
name: week-review
description: Review week's progress with concrete accomplishments (not fake percentages), pattern detection, and goal tracking.
---

## Purpose

Create a synthesis of the week reviewing activity, progress, and what was accomplished. **Uses concrete metrics, not vague percentages.**

---

## MCP Availability Check

**Before analysis**, check Todoist and Calendar MCPs early:

1. Call Todoist `get_tasks_list(limit=1)` and Calendar `calendar_get_events_with_attendees`.
2. **Calendar is required.** If Calendar fails, stop the skill and prompt the user to reauthenticate.
3. **Todoist is optional.** If Todoist fails (auth error, connection error, timeout):
   - Set a `todoist_available = false` flag for the rest of the skill.
   - Note briefly: "Todoist unavailable — skipping Todoist sections."
   - **Continue with the rest of the skill.**
   - Omit or mark as "Todoist unavailable" any sections that depend on Todoist data.
4. Proceed to Data Sources when Calendar responds successfully (regardless of Todoist status).

---

## Data Sources

### 1. Task Progress
- `05-Tasks/Tasks.md` — Task completion status
- `03-Week_Priorities/Week_Priorities.md` — Weekly priorities

### 2. Project Activity
- `06-Projects/**/*.md` — Modified this week

### 3. Meetings & People
- `00-Inbox/Meetings/*.md` — Meeting notes from this week
- `People/**/*.md` — Person pages updated

### 4. Learnings
- `08-Resources/Learnings/**/*.md` — Explicit learnings
- `System/Session_Learnings/*.md` — Auto-captured session learnings

### 5. Daily Reviews
- `04-Daily_Priorities/*-Daily_Review.md` — Current week's review (still live)
- `09-Archives/04-Daily_Priorities/*-Daily_Review.md` — Archived reviews from earlier in the week

### 6. Journals (If Enabled)
- `00-Inbox/Journals/YYYY/MM-Month/` — Morning/evening journals

---

## Analysis Process

### 1. Weekly Priority Completion (Concrete, Not Percentages)

**Don't say:** "Goal X went from 40% to 55%"
**Do say:** "You completed 2 of 3 weekly priorities"

```
Use: get_week_progress()
```

For each weekly priority:
- **Complete:** ✅ What was the deliverable? When did you finish?
- **In Progress:** 🔄 What specifically got done? What's left?
- **Not Started:** ❌ Why? Should it carry forward?

**Surface concrete accomplishments:**

> "**This week's priorities:**
> 
> 1. ✅ **Ship pricing page** — Complete (pushed to prod Wednesday)
>    - Deliverable: New pricing page live at /pricing
>    - Tasks completed: 5 of 5
> 
> 2. 🔄 **Write Q1 strategy doc** — 60% complete
>    - Done: Outline, competitive analysis, recommendations
>    - Remaining: Executive summary, financial projections
>    - 2 tasks left
> 
> 3. ❌ **Customer interviews** — Not started
>    - Reason: Calendar was too stacked
>    - Recommendation: Carry to next week with protected time"

### 2. Task Completion Stats (Concrete Numbers)

**Date logic:** Calculate Monday (week start) and Sunday (week end) from the current date directly.

**Todoist:** Use ISO 8601 date-times calculated from the week's Monday/Sunday:
```
Use: get_completed_tasks(since="<Monday>T00:00:00Z", until="<Sunday>T23:59:59Z")
```

**Combine stats:** Show "Vault: X completed | Todoist: Y completed | Total: X+Y".

Scan `05-Tasks/Tasks.md` for completion timestamps from this week:
- Count tasks completed (look for `✅ YYYY-MM-DD` in date range)
- Count tasks added mid-week
- Count tasks carried over

**Surface:**

> "**Tasks this week:**
> - Vault completed: 10 tasks
> - Todoist completed: 4 tasks
> - **Total completed:** 14 tasks
> - Added mid-week: 6 tasks (scope creep?)
> - Carried over: 3 tasks
> 
> **Completion rate:** 82% (14 of 17 planned)"

### 3. Quarterly Goals Progress (Concrete Milestones)

**Don't use fake percentages.** Use milestone counts and specific accomplishments.

```
Use: get_quarterly_goals()
Use: get_goal_status(goal_id) for each goal
```

For each goal:
- Milestones completed this week
- Total milestones done vs. total
- Weeks since last milestone
- Specific accomplishments that moved the goal

> "**Quarterly Goals Progress:**
> 
> | Goal | Milestones | This Week | Status |
> |------|------------|-----------|--------|
> | Launch v2.0 | 3 of 5 | +1 (Pricing page shipped) | On track |
> | Improve NPS | 1 of 4 | No change | ⚠️ Stalled (3 weeks) |
> | Team Capacity | 2 of 3 | No change | On track |
> 
> **Goal 1** advanced because you completed Priority 1.
> **Goal 2** needs attention — no linked work completed this week."

### 4. Daily Completion Rate Trend (NEW)

If daily reviews exist, calculate completion trends:

> "**Daily plan completion this week:**
> 
> | Day | Planned | Done | Rate |
> |-----|---------|------|------|
> | Mon | 3 | 2 | 67% |
> | Tue | 3 | 3 | 100% |
> | Wed | 3 | 2 | 67% |
> | Thu | 3 | 1 | 33% |
> | Fri | 3 | 2 | 67% |
> 
> **Week average:** 67%
> **Pattern:** Thursday was rough (too many meetings?)"

### 4.5 Person References

**Before writing output**, collect all person names from "New Contacts", "Meetings Held", "Action Items from Meetings". For each:
1. Check `07-Areas/People/Internal/` and `07-Areas/People/External/` for `Firstname_Lastname.md`.
2. If found, surface context in the report.
3. If not found (e.g. new contact): use Glean MCP; create page in appropriate folder per CLAUDE.md. Surface context and create pages for new contacts.

### 5. Meeting Analysis

Review meeting notes from the week:
- Meetings held
- Key decisions
- Action items created
- Follow-ups that might have slipped

### 6.5 Commitment Health Analysis (NEW)

If ScreenPipe and Commitment Detection are available, show aggregate stats:

```
Use: get_commitment_stats(
    start_date="YYYY-MM-DD",  # Monday of this week
    end_date="YYYY-MM-DD"     # Today
)
```

**Surface to user:**

> "📊 **Commitment Health This Week**
>
> **Detected across apps:** 12 potential commitments
> **Already had tasks:** 7 (58%)
> **Created from prompts:** 3
> **Dismissed as handled:** 2
>
> **Apps with most uncaptured asks:**
> 1. Slack - 5 items
> 2. Email - 4 items
> 3. Notion - 3 items
>
> **People who asked most of you:**
> 1. Sarah Chen - 4 asks
> 2. Product team - 3 asks
>
> 💡 *Consider: Check Slack more frequently for asks, or run `/commitment-scan` mid-week*"

**If no commitment data:**
Skip this section silently (user may not have ScreenPipe or commitment detection enabled).

### 7. Learning Compilation & Pattern Detection

Review `System/Session_Learnings/` files from this week:

```bash
# Find this week's session learnings
find System/Session_Learnings/ -name "*.md" -newermt "$(date -v-monday +%Y-%m-%d) 00:00:00" 2>/dev/null
```

Read each file and extract:
1. **Topics/themes** mentioned in each session
2. **Mistakes or corrections** logged
3. **Preferences** expressed
4. **System friction** noted

**Pattern Detection — Cross-Session Synthesis:**

Compare extracted themes across all sessions this week:
- **Recurring issues:** Same topic appears in 2+ session files? → Propose adding to `08-Resources/Learnings/Mistake_Patterns.md`
- **Consistent preferences:** Same workflow preference mentioned 2+ times? → Propose adding to `08-Resources/Learnings/Working_Preferences.md`
- **System friction:** MCP failures, hook issues, skill gaps mentioned? → Note for `/improve` backlog

**Read existing patterns first** to avoid duplicates:
- Read `08-Resources/Learnings/Mistake_Patterns.md`
- Read `08-Resources/Learnings/Working_Preferences.md`

If a new finding matches an existing pattern, propose incrementing its occurrence count rather than creating a duplicate.

**Learnings Health Metric:**

> "**📚 Learnings Health:**
> - Session learnings captured this week: X files
> - Patterns detected (2+ sessions): Y themes
> - Elevated to pattern files: Z (proposed)
>
> **Recurring Issues:**
> - Calendar overload (mentioned 3 times) — Consider blocking focus time
>
> **Workflow Preferences:**
> - Prefer morning for deep work (mentioned 2 times)
>
> Should I add these to your pattern files?"

---

## Output Format

### Archive Previous Review (Before Writing)

Before writing this week's review, archive any existing review file from `03-Week_Priorities/`:

```bash
mkdir -p 09-Archives/03-Week_Priorities
for f in 03-Week_Priorities/*-Weekly_Review.md; do
  [[ -f "$f" ]] && mv "$f" 09-Archives/03-Week_Priorities/
done
```

This only touches `*-Weekly_Review.md` files — plan files (`*-Week_Priorities.md`) are left untouched.

### Write Review

**Filename:** `YYYY_WXX-Weekly_Review.md` using ISO week number (e.g. `2026_W15-Weekly_Review.md`).
Calculate with: `date +%Y_W%V`

Create `03-Week_Priorities/YYYY_WXX-Weekly_Review.md`:

```markdown
# Weekly Review — Week of [Date]

## TL;DR

- **Weekly priorities:** [X] of 3 complete
- **Tasks:** [X] completed / [Y] planned — [Z]% completion
- **Meetings:** [N] total
- **Key wins:** [1-2 bullets]
- **Carried over:** [1-2 items]

---

## 🎯 Weekly Priorities

### 1. [Priority 1] — ✅ Complete

**Deliverable:** [What was shipped/finished]
**Completed:** [Day]
**Tasks:** 5 of 5

### 2. [Priority 2] — 🔄 In Progress (60%)

**Done this week:**
- [Specific accomplishment]
- [Specific accomplishment]

**Remaining:**
- [Specific task]
- [Specific task]

### 3. [Priority 3] — ❌ Not Started

**Why:** [Reason]
**Recommendation:** [Carry forward / Deprioritize / Defer]

---

## 📊 Task Completion

| Metric | Count |
|--------|-------|
| Vault completed | X |
| Todoist completed | Y |
| **Total completed** | **X+Y** |
| Tasks added mid-week | 6 |
| Tasks carried over | 3 |
| **Completion rate** | **82%** |

**Observation:** [Any patterns — e.g., lots of scope creep]

---

## 🎯 Quarterly Goals

| Goal | Milestones | This Week | Status |
|------|------------|-----------|--------|
| [Goal 1] | X of Y | +Z | [Status] |
| [Goal 2] | X of Y | — | [Status] |
| [Goal 3] | X of Y | +Z | [Status] |

**Goals advancing:** [Which ones moved]
**Goals stalled:** [Which ones need attention]

---

## 📊 Daily Completion Trend

| Day | Planned | Done | Rate |
|-----|---------|------|------|
| Mon | 3 | 2 | 67% |
| Tue | 3 | 3 | 100% |
| Wed | 3 | 2 | 67% |
| Thu | 3 | 1 | 33% |
| Fri | 3 | 2 | 67% |

**Week average:** [X]%
**Observation:** [Pattern noticed]

---

## 📅 Meetings & People

### Meetings Held

| Date | Topic | Key Outcome |
|------|-------|-------------|
| [Day] | [Topic] | [Decision/insight] |

### New Contacts
- [Name] at [Company] — [context]

### Action Items from Meetings
- [ ] [Action] — for [who] — due [when]

---

## 💡 Learnings

### Session Learnings (Auto-Captured)
- [Learning 1]
- [Learning 2]

### Patterns Identified
- **Recurring issue:** [Issue] (appeared X times)
- **Preference noted:** [Preference]

### Actionable Improvements
- [ ] [Specific improvement to make]

---

## 📊 Pillar Balance

| Pillar | Tasks Done | Focus |
|--------|------------|-------|
| [Pillar 1] | X tasks | Heavy |
| [Pillar 2] | X tasks | Light |
| [Pillar 3] | X tasks | None |

**Observation:** [Balance assessment]

---

## ➡️ Next Week

### Suggested Priorities

Based on this week's progress:

1. **[Priority]** — [Why: carries over / goal needs attention / commitment]
2. **[Priority]** — [Why]
3. **[Priority]** — [Why]

### Blocked Items Needing Resolution

| Item | Blocked Since | What Would Unblock It |
|------|---------------|-----------------------|
| [Item] | [Date] | [Action needed] |

---

## 🏆 Career Evidence (If Career System Enabled)

**Significant accomplishments worth capturing:**

- [Accomplishment] — demonstrates [skill]
- [Accomplishment] — shows [impact]

> "Want to save any of these as career evidence?"

---

*Generated: [timestamp]*
*Weekly completion: X of 3 priorities*
*Task completion: X%*
```

---

## Follow-up Actions

After synthesis:
1. Update Tasks.md with new priorities
2. Archive completed items
3. Update project pages with status changes
4. Offer to run `/week-plan` for next week

---

## MCP Failure Handling

**Calendar is required.** If Calendar fails, the skill stops and prompts the user to reauthenticate.

**Todoist is optional.** If Todoist fails, the skill continues gracefully — skip Todoist-dependent sections and note "Todoist unavailable" in the output.

---

## MCP Dependencies

| Integration | MCP Server | Tools Used |
|-------------|------------|------------|
| Calendar | calendar-mcp | `calendar_get_events_with_attendees` |
| Todoist | todoist | `get_tasks_list` (health check), `get_completed_tasks` (ISO 8601 `since`/`until`) |
| Work | work-mcp | `list_tasks`, `get_week_progress`, `get_quarterly_goals`, `get_goal_status` |
| People / Glean | 07-Areas/People, Glean MCP | Person lookup/create for New Contacts, Meetings Held, Action Items per CLAUDE.md |
