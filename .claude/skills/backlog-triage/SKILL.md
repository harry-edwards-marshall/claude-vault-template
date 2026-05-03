---
name: backlog-triage
description: Walk overdue tasks oldest-first to make kill/promote/keep calls. Reads Tasks.md P3 backlog plus Todoist overdue items, applies decisions in both systems. Use when the backlog needs clearing or feels neglected.
---

## Purpose

Backlogs accumulate items that aren't being triaged. The longer a task sits, the more it fades — but it still occupies mental tax. This skill forces a kill/promote/keep call on overdue items so the backlog reflects what's actually still valid.

Use weekly (recommended Monday) or whenever P3 feels like a cemetery.

## Usage

- `/backlog-triage` — walk all P3 items overdue >60 days, oldest first
- `/backlog-triage --threshold 30` — items overdue >30 days (more aggressive)
- `/backlog-triage --limit 5` — only the oldest 5 items per run
- `/backlog-triage --priority P2` — triage P2 instead of P3 (defaults to P3)

`$THRESHOLD`: Optional integer days. Default 60.
`$LIMIT`: Optional integer. Default unbounded.
`$PRIORITY`: Optional. "P2" | "P3". Default P3.

---

## Step 1: Gather Overdue Items

**Todoist (source of truth):**
1. Call `mcp__todoist__user-info` for current userId.
2. Call `mcp__todoist__find-tasks(filter="overdue", limit=100, responsibleUser=<userId>)`. Paginate via `cursor` if `hasMore`.
3. For each task, calculate `days_overdue = today - dueDate`.

**Vault (display layer):**
1. Read `05-Tasks/Tasks.md`, extract the section matching `$PRIORITY` (default `## P3 — Backlog`).
2. Match each line by content to a Todoist task ID where possible. Record the line number for later edits.

**Filter:**
- Drop items with `days_overdue < $THRESHOLD`.
- Sort by `days_overdue` descending (oldest first).
- Apply `$LIMIT` if set.

If nothing remains: report `Backlog is clean — no items over $THRESHOLD days overdue.` and exit.

---

## Step 2: Walk Each Item

For each item, present in **at most 6 lines**:

```
Item N/M — Xd overdue
{task content}
Source: Todoist <id> | Vault Tasks.md:<line>
Description: {first 80 chars of description, link if URL}
Pillar match: {pillar name from System/pillars.yaml if content matches} | none
Recommendation: {KILL | PROMOTE | KEEP} — {one-line reason}
```

**Recommendation heuristics** (apply in order, first match wins):
1. Description points to an existing Confluence page or Jira ticket → KILL (work has a home elsewhere).
2. Item duplicates content of an active project Master.md → KILL.
3. Item matches an active strategic pillar AND is <30d in the backlog → PROMOTE to P2.
4. Item is a research stub ("Look at...", "Investigate...", "Could we...") with no clear deliverable AND >90d old → KILL.
5. Personal tasks (paint, buy, fix at home, etc.) → KEEP +30d (don't kill personal items unilaterally).
6. Otherwise → KEEP +30d.

Wait for verdict via `AskUserQuestion` with three options: **Kill**, **Promote**, **Keep**.

---

## Step 3: Apply Verdict

**KILL:**
- Todoist: `mcp__todoist__complete-tasks(taskIds=[id])`
- Vault: edit `05-Tasks/Tasks.md`, remove the matched line
- Track: increment `killed` counter, capture (content, reason) for Step 5

**PROMOTE:**
- Sub-question: which priority? P0 / P1 / P2.
- Sub-question: due date? today / this week / next week / specific YYYY-MM-DD.
- Todoist:
  - `mcp__todoist__update-tasks(taskIds=[id], priority="p1"|"p2"|"p3")` (Todoist uses p1=highest, so P0→p1, P1→p2, P2→p3)
  - `mcp__todoist__reschedule-tasks(taskIds=[id], dueDate="YYYY-MM-DD")`
- Vault: edit `Tasks.md` to move the line into the new priority section, refresh the source label and overdue note
- Track: increment `promoted` counter

**KEEP:**
- Sub-question: reset due in 7d / 14d / 30d / specific YYYY-MM-DD.
- Todoist: `mcp__todoist__reschedule-tasks(taskIds=[id], dueDate="YYYY-MM-DD")`
- Vault: edit `Tasks.md`, update the trailing `overdue YYYY-MM-DD, Nd` note
- Track: increment `kept` counter

After each verdict show one line: `✅ {verdict} — {action taken}` then continue to next item.

**Bail-out:** If user says "stop", "done", "later", or similar at any prompt, jump to Step 4 with current counters.

---

## Step 4: Summary Report

```
# Backlog Triage — YYYY-MM-DD

Started: N items in $PRIORITY (>$THRESHOLD days overdue)
Killed: K
Promoted: P (to P0/P1/P2)
Kept: R
Skipped: S
Net $PRIORITY reduction: starting → ending count

Time saved: estimated K × 5 min mental tax
```

Append to `System/usage_log.md` with the same metrics.

---

## Step 5: Pattern Detection (Optional)

If 3+ killed items share a reason category (e.g. "Confluence page already exists", "research stub with no deliverable", "duplicates project work"), surface as a candidate Stop_Doing.md entry:

```
📚 Pattern detected: {N} items killed because {reason category}.
Suggested Stop_Doing.md entry: "Avoid creating Todoist tasks that just say 'go look at X' — capture the actual deliverable or skip the task."
Add to Stop_Doing.md? (yes / no)
```

If yes and `System/Stop_Doing.md` exists, append. If file doesn't exist yet, defer (Stop_Doing.md is Phase 2 work).

---

## Failure Handling

- **Todoist unavailable**: continue with vault-only triage. Mark Todoist actions as "[deferred — Todoist offline]" in summary; user can re-sync later.
- **Vault edit conflicts**: if a Tasks.md line moved between read and edit (mid-session change), re-read and ask user to confirm before applying.
- **Item present in vault but no Todoist match**: treat as Vault-only; skip Todoist actions.

---

## MCP Dependencies

| Integration | Server | Tools |
|-------------|--------|-------|
| Todoist | todoist | `user-info`, `find-tasks`, `complete-tasks`, `update-tasks`, `reschedule-tasks` |
| Vault | filesystem | Read/Edit `05-Tasks/Tasks.md` |
| Strategy | filesystem | Read `System/pillars.yaml` for pillar matching |

## Track Usage (Silent)

After completion, update `System/usage_log.md` with the run metrics.
