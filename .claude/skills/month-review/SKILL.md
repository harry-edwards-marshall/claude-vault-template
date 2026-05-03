---
name: month-review
description: Monthly synthesis and mid-quarter course-correction. Reads the last 4 weekly reviews plus current quarterly goals and pillars, and produces a traffic-light per pillar, goals at risk, one "stop doing" recommendation, and a drafted course-correction memo to your manager. Run on the first Monday of each calendar month (or when /daily-plan suggests it). Output is a draft — you edit and decide what to share.
---

## Purpose

Close the gap between weekly tactics and quarterly strategy. Once a month, synthesise what's actually moving, what's stuck, and what should change — in enough time to course-correct mid-quarter instead of confronting drift at quarter close.

This skill writes a draft review to `02-Monthly_Priorities/YYYY_MM-Monthly_Review.md`. It does **not** send, publish, or commit anything outside the vault. You review, edit, and choose whether to share with your manager or the wider team.

## Usage

- `/month-review` — review the calendar month that just ended (default). On e.g. April 28th this reviews April; on May 3rd this still reviews April (we want the completed month).
- `/month-review April 2026` — review a specific past month.
- `/month-review --current` — mid-month checkpoint on the current month-in-progress.

---

## Step 0: Preconditions

1. Verify `01-Quarter_Goals/YYYY_QX-Quarter_Goals.md` exists for the current quarter. If not, stop and recommend `/quarter-plan`.
2. Verify `System/pillars.yaml` exists. If not, the synthesis can still run but will skip pillar traffic-lights.
3. Calculate the target month (default = previous complete calendar month).
4. Compute the ISO week numbers that fall within the target month — these are the weekly reviews to ingest.

---

## Step 1: Context Gathering (parallel)

**Weekly reviews (file reads, parallel):**
- `03-Week_Priorities/YYYY_WXX-Weekly_Review.md` for each ISO week in the month. Skip if a review file doesn't exist for a given week.
- `03-Week_Priorities/YYYY_WXX-Week_Priorities.md` for the same weeks — captures what was planned vs. what happened.

**Quarterly context (file reads, parallel):**
- `01-Quarter_Goals/YYYY_QX-Quarter_Goals.md` — current quarter goals, milestones, progress.
- `System/pillars.yaml` — current strategic pillars (for traffic-light output).
- `System/Decision_Log.md` (if populated by B1) — decisions logged during the month.
- `System/PRD_Assumptions.md` (if populated by B2) — assumptions that came due during the month.

**MCP calls (parallel):**
- `get_quarterly_goals()` — structured quarterly-goal status.
- `get_work_summary()` — rollup of goals→weeks→tasks.
- `list_tasks()` — current task backlog (for closure-rate calculation).

**Execution signal (parallel):**
- `System/WIP_Breaches.md` (if present) — count breach days in the month; indicates focus pressure.
- `06-Projects/**/*.md` — last-modified dates per project; compute a per-pillar pulse.
- `System/Session_Learnings/*.md` — any files with a date inside the target month. Use to detect recurring friction.

---

## Step 2: Synthesis

Synthesise locally (no further MCP calls needed).

### 2.1 Pillar Traffic Lights

For each pillar in `System/pillars.yaml`, assign 🟢 / 🟡 / 🔴 based on:

- **🟢 On track** — ≥1 weekly priority hit in every week of the month AND no goal behind schedule for that pillar.
- **🟡 Slipping** — some weekly priorities missed OR ≥1 goal trailing milestone schedule but recoverable.
- **🔴 At risk** — pillar-aligned goal stalled (no activity ≥14 days) OR weekly priorities systematically unmet.

Cite evidence per pillar (file paths to weekly reviews, specific goal milestones).

### 2.2 Goals At Risk

For every quarter goal tagged 🔴 or 🟡, produce:
- Named blocker (person / decision / dependency)
- Days since last progress (from project file mtimes)
- Proposed unblock (suggest-only; you decide)

### 2.3 One Stop-Doing Recommendation

From task backlog, weekly reviews, and `WIP_Breaches.md`:
- Identify **one** activity/workstream that is consuming time without moving a pillar goal.
- Name it explicitly. Provide evidence (hours spent, tasks logged, meetings held).
- Recommend stop/delegate/defer — you pick.

Avoid soft suggestions. Pick one thing. If nothing qualifies, say so plainly — do not invent stop-doings.

### 2.4 Drafted Course-Correction Memo to {{YOUR_MANAGER}}

Only write this section if ≥1 pillar is 🔴 or ≥2 are 🟡.

Draft a short memo (≤250 words) for your manager that:
- States the mid-quarter status in one sentence.
- Names the single biggest risk.
- Proposes a concrete ask (decision needed / scope change / resource shift).

Follow `07-Areas/Style_Guide.md` (very_direct, no throat-clearing). Always stamp with `**DRAFT — not sent.**` at the top. Never infer that the memo has been or should be sent.

### 2.5 Decisions & Assumptions Surfaced

Pull from `System/Decision_Log.md` and `System/PRD_Assumptions.md`:
- Decisions whose `revisit-by` is in the target month → "these bets are due for review".
- Assumptions whose validation date has passed → "this was assumed; is it still true?"

This ties the monthly loop into the memory layer from Phase B.

---

## Step 2.5: Archive Old Monthly Files

Before writing, archive any `.md` files in `02-Monthly_Priorities/` older than last month. Last month's review and current/next month's files are left in place:

```bash
this_month=$(date '+%Y_%m')
last_month=$(date -v-1m '+%Y_%m')
next_month=$(date -v+1m '+%Y_%m')
mkdir -p 09-Archives/02-Monthly_Priorities
for f in 02-Monthly_Priorities/*.md; do
  [[ ! -f "$f" ]] && continue
  fname=$(basename "$f")
  [[ "$fname" == "README.md" ]] && continue
  file_month="${fname:0:7}"
  if [[ "$file_month" == "$this_month" || "$file_month" == "$next_month" ]]; then
    continue
  elif [[ "$file_month" == "$last_month" && "$fname" == *"Review"* ]]; then
    continue  # keep last month's review only
  else
    mv "$f" 09-Archives/02-Monthly_Priorities/
  fi
done
```

---

## Step 3: Write Output

Write to `02-Monthly_Priorities/YYYY_MM-Monthly_Review.md`.

File naming: zero-padded month (e.g. `2026_04-Monthly_Review.md`).

If a review for the target month already exists, **do not overwrite**. Append a `## Re-run on YYYY-MM-DD` section at the bottom with the new synthesis, and leave the original intact (you may have edited it).

---

## Output Template

```markdown
# Monthly Review — {{Month YYYY}}

*Generated: {{YYYY-MM-DD}} · Weeks covered: W{{start}}–W{{end}} · Target quarter: {{Q# YYYY}}*

## TL;DR

{{2–3 sentences — the headline for your manager.}}

---

## 🚦 Pillar Traffic Lights

| Pillar | Status | Evidence |
|---|---|---|
| Ship the Product | 🟢 | W16 shipped X; W18 milestone 2 hit on time (`03-Week_Priorities/2026_W18-Weekly_Review.md`) |
| Customer Trust | 🟡 | No movement W17; dependency on partner team unresolved |
| Team Capability | 🟢 | 3 of 4 planned deliverables shipped |
| Strategic Clarity | 🔴 | OKR update 3 weeks overdue; stakeholder still blocked on pricing collateral |

---

## 🎯 Goals at Risk

### {{Goal title}} — 🔴
- **Blocker:** {{who / what}}
- **Last progress:** {{N}} days ago
- **Proposed unblock:** {{suggestion}} — you to decide

### {{Goal title}} — 🟡
- {{...}}

---

## ✋ Stop-Doing Recommendation

**{{Name the one thing}}.** Evidence: {{hours/meetings/tasks}}. Proposed action: {{stop / delegate / defer to Qx}}.

*(If nothing qualified: "No stop-doing identified this month. Backlog is aligned to pillars; capacity is the constraint.")*

---

## 🗓️ Decisions & Assumptions Due

### Decisions to revisit
- {{Decision row from Decision_Log.md, with link to artefact}}

### Assumptions to validate
- {{Assumption row from PRD_Assumptions.md, with link to PRD}}

---

## 📮 Course-Correction Memo (DRAFT — not sent)

*Only rendered if ≥1 🔴 or ≥2 🟡 above.*

> **To:** {{YOUR_MANAGER}}
> **Subject:** {{Quarter}} mid-point status and ask
>
> {{Draft body — ≤250 words, direct.}}

---

## 🔍 Signals from the month

- WIP breach days: {{N}} of {{month days}} (see `System/WIP_Breaches.md`)
- Recurring friction (from Session_Learnings): {{1–3 bullets}}
- Customer voice pulse: {{JTBD movement if any — see `08-Resources/Research/`}}
- Competitive moves: {{from most recent `/competitor-refresh` output if within month}}

---

## Inputs cited

- Weekly reviews: `03-Week_Priorities/2026_W{{XX}}-Weekly_Review.md` (list each)
- Quarter goals: `01-Quarter_Goals/{{YYYY}}_{{Qx}}-Quarter_Goals.md`
- Pillars: `System/pillars.yaml`
- Decision log: `System/Decision_Log.md`
- PRD assumptions: `System/PRD_Assumptions.md`
- WIP breaches: `System/WIP_Breaches.md`
```

---

## Cadence and reminders

- Not an auto-run. `/daily-plan` on the first Monday of each calendar month should include a one-line Heads Up: *"Monthly review is due — run `/month-review`."*
- Takes ~3–5 minutes of model work + ~10 minutes of edit time. Budget accordingly; do not produce a 2000-word essay.
- Output is markdown only. This skill never sends Slack/email/calendar invites. Only you do, after reading.

## MCP Dependencies

- **Required (file reads):** weekly review files, quarter goals file, `System/pillars.yaml`.
- **Optional:** `work` MCP (`get_quarterly_goals`, `get_work_summary`, `list_tasks`). If unavailable, fall back to file reads only.

## Related skills

- `/week-review` — feeds this skill. Run weekly reviews before running `/month-review`.
- `/quarter-review` — end-of-quarter retrospective. `/month-review` is the mid-cycle cousin.
- `/strategic-overview` — use if pillar context feels thin.
- `/identity-snapshot` — monthly behavioural observation; complements this skill's work-output focus.
