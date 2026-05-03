---
name: ritual-intelligence
description: Surface and track recurring patterns across sessions, meetings, and work activity. Two modes — scan (default) and review. Populates System/Ritual_Intelligence.md.
user-invocable: true
---

# Ritual Intelligence

Identify recurring patterns in how you work — skills used on rhythm, topics that resurface, meeting patterns, communication cadences. Turns noise into named rituals that can be optimised or protected.

## Usage

```
/ritual-intelligence          — scan vault for candidate patterns
/ritual-intelligence review   — review candidates, promote or dismiss
/ritual-intelligence export   — print active rituals summary
```

---

## Mode: Scan (default)

### Step 1: Read existing state

Read `System/Ritual_Intelligence.md` to understand what's already active or candidated. Don't re-surface patterns already in the Active table.

### Step 2: Scan signal sources

Run all scans in parallel:

**A. Skill cadence** — read `System/usage_log.md`
- Extract skill invocations with dates
- Surface skills invoked 4+ times in the last 30 days
- Flag if a skill appears on a consistent day-of-week (e.g. `/week-plan` every Monday)

**B. Topic themes** — read `System/Session_Learnings/` (last 30 days)
- Scan all `.md` files in the directory
- Extract "Topics covered" lines and substantial subjects
- Surface topics that appear in 3+ separate session files

**C. Meeting patterns** — glob `07-Areas/Meetings/*.md` (last 60 days, by modification date)
- Extract attendee names from meeting notes
- Surface people who appear in 3+ meetings
- Note recurring meeting types (standup, 1:1, review, planning)

**D. Communication rhythm** — read `System/Recurring_Comms.md`
- Already-known rhythms are not candidates — use these as context to avoid duplication

**E. Commitment patterns** — read `System/Session_Learnings/` (last 30 days)
- Look for recurring "Signals to review" or follow-up patterns
- Surface commitment types that appear 3+ times (e.g. "update manager on X", "follow up on Jira tickets")

### Step 3: Deduplicate against existing

Filter out any patterns already present in `System/Ritual_Intelligence.md` (Active or Candidate tables).

### Step 4: Present candidates

Group by type. For each candidate:

```
**[Pattern name]** — [Type]
Observed: [N times] | First: [date] | Last: [date]
Signal: [where it came from — usage_log, session learnings, meeting notes]
Promote to Active Ritual? (y / n / snooze)
```

If fewer than 3 candidates found, say so and suggest running again after 2 more weeks.

### Step 5: Write to tracker

For each promoted candidate:
1. Move from Candidate table to Active Rituals table in `System/Ritual_Intelligence.md`
2. For each dismissed candidate, remove from file entirely
3. For new candidates not yet in the file, add to Candidate table

Confirm: "Updated Ritual_Intelligence.md — X active, Y candidates."

---

## Mode: Review (`/ritual-intelligence review`)

### Step 1: Read `System/Ritual_Intelligence.md`

Load both the Active and Candidate tables.

### Step 2: Present active rituals for health check

For each active ritual, ask:
- "Still accurate? Any changes to frequency or nature?"
- Option to update Notes, archive if no longer relevant

### Step 3: Present candidates for promotion decision

For each candidate:
- Show pattern + count + last seen
- Ask: Promote / Dismiss / Snooze (revisit in 14 days)

### Step 4: Write updates

Apply all decisions to `System/Ritual_Intelligence.md`. Archive dismissed patterns with reason.

---

## Mode: Export (`/ritual-intelligence export`)

Print a clean summary of active rituals:

```markdown
## Active Rituals — [date]

**Skill Cadence**
- [skill]: [frequency] — [notes]

**Meeting Patterns**
- [pattern]: [frequency] — [notes]

**Topic Themes**
- [theme]: [frequency] — [notes]

**Communication Rhythms**
- [rhythm]: [cadence] — [notes]
```

---

## When to Run

- After 2+ weeks of active vault use to seed initial candidates
- Monthly as part of `/month-review` to validate patterns still hold
- When `/improve` surfaces that a ritual has gone stale

## Track Usage

Update `System/usage_log.md` silently: `ritual-intelligence:[mode]`.
