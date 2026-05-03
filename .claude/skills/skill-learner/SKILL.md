---
name: skill-learner
description: Detects corrections made to skill outputs by reading session learning files and git diffs — never raw transcripts. Logs deltas to System/Skill_Feedback/ and proposes SKILL.md updates when a pattern appears 3+ times.
---

## Purpose

The compound learning loop. When you edit a skill's output — add a section it missed, reframe a JTBD, restructure a PRD — that correction is otherwise invisible. Run weekly to surface patterns and propose skill updates. *The skill gets better from your judgment.*

## Usage

- `/skill-learner` — Analyse the last 7 days and update feedback logs
- `/skill-learner --dry-run` — Report findings without writing to feedback logs

---

## Step 1: Find Skill Invocations (from session learnings, not transcripts)

Read all files in `System/Session_Learnings/` from the last 7 days:

```bash
find System/Session_Learnings/ -name "*.md" -mtime -7 2>/dev/null | sort
```

Each file written by the enhanced session-end hook contains a **"Skills used:"** line. Extract skill names and dates from these lines.

Example: `**Skills used:** `/daily-review`, `/product-brief`` → skills `daily-review` and `product-brief` were invoked on that date.

**Do not open transcript .jsonl files.** All needed signal is in the session learning files.

If no session learning files have "Skills used:" lines (pre-hook sessions), report: "No skill invocations found in session learnings for the last 7 days. The enhanced session-end hook captures these going forward."

---

## Step 2: Detect Edits via Git (not transcript parsing)

For each skill invoked on date X, check git history for edits made to that skill's known output locations on the same date or the following day:

```bash
# Files modified by user (not by skill Write calls) after initial creation
git log --since="7 days ago" --until="today" --diff-filter=M --name-only --format="%ad %s" --date=short -- <output-glob>
```

**Known output locations per skill:**

| Skill | Output glob |
|-------|-------------|
| daily-review | `04-Daily_Priorities/*-Daily_Review.md` |
| daily-plan | `04-Daily_Priorities/*-Daily_Priorities.md` |
| interview-analysis | `08-Resources/Research/Interviews/Interview_Analyses/*.md` |
| product-brief | `06-Projects/*/PRD.md` |
| process-loom-backlog | `07-Areas/Meetings/Loom_Transcripts/*.md` |

For each file that shows up as Modified in git log AND was created within the same session window (created and modified on the same day):

```bash
# Get what was added vs. removed
git diff HEAD~1 -- <file>
```

Interpret the diff: lines starting with `+` were added by the user, lines starting with `-` were removed.

---

## Step 3: Log Deltas

For each meaningful edit found (not trivial whitespace changes), append to `System/Skill_Feedback/{skill-name}/learner.md`:

```markdown
## YYYY-MM-DD

**File:** `path/to/output/file.md`
**Added:** [what was added — section names, content types]
**Removed/changed:** [what was removed or rewritten]
**Pattern guess:** [same gap as a previous entry? note it]
```

Create `System/Skill_Feedback/{skill-name}/` directory if it doesn't exist. Skip skills with no edits.

---

## Step 4: Pattern Detection

For each skill that has a `learner.md` file, read it and count entries that address the same gap. Look for recurring additions (same section name, same type of content) appearing **3 or more times**.

---

## Step 5: Surface Proposals

For each pattern (3+ occurrences):

```
📚 Skill Learner — Pattern Detected

/{skill-name}: You consistently add [description] after this skill runs.

Instances:
- [Date 1]: [file] — [brief]
- [Date 2]: [file] — [brief]
- [Date 3]: [file] — [brief]

Proposed SKILL.md update: [specific instruction]

Update the skill? (yes / no / show diff first)
```

---

## Step 6: Apply Updates (With Approval)

If approved: read the SKILL.md, show the exact diff, get confirmation, make the edit, mark the learner.md entry with `**Status:** Incorporated YYYY-MM-DD`.

---

## Step 7: Summary Report

```
# Skill Learner Report — Week of YYYY-MM-DD

Session learning files read: X  (avg ~2KB each)
Skill invocations found: Y
Output files checked via git: Z
Corrections logged: N

New patterns (3+): [list or "none yet"]
Skills updated: [list or "none"]
```

---

## Track Usage (Silent)

Update `System/usage_log.md`.
