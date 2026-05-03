---
name: identity-snapshot
description: Generate a living behavioural profile by analysing vault data — goals, priorities, tasks, session learnings, mistake patterns. Observational, not self-reported. Timestamped so the profile evolves over time.
model: sonnet
---

<!-- model: sonnet -->

## Purpose

Generate a timestamped `System/identity-model.md` that describes actual behavioural patterns derived from vault data — not what you say about yourself, but what the data shows. Purely observational. Integrates well after `/week-review`.

---

## Data Sources (Read All)

1. `System/Session_Learnings/` — last 10 files (patterns in what comes up repeatedly)
2. `07-Resources/Learnings/Mistake_Patterns.md` — active mistake patterns
3. `07-Resources/Learnings/Working_Preferences.md` — stated preferences
4. `02-Week_Priorities/` — last 4 week files (glob, sort by name descending)
5. `01-Quarter_Goals/` — current quarter goals
6. `04-Tasks/Tasks.md` — task backlog (what keeps getting carried over?)
7. `06-Areas/Career/` — any IC5/growth files if present

Do not ask the user to describe themselves. Derive everything from the data.

---

## Output

Write to `System/identity-model.md`. If the file exists, append a new dated snapshot below the previous ones — do not overwrite.

```markdown
---
snapshot: [YYYY-MM-DD]
source_files: [count of files analysed]
---

# Identity Snapshot — [Date]

## Working Patterns

*How you actually spend time and energy, based on priorities and session learnings.*

- [Pattern 1 — with evidence: "3 of 4 recent week plans show..."]
- [Pattern 2]
- [Pattern 3]

## Decision Tendencies

*How you make decisions under pressure, ambiguity, or constraint.*

- [Tendency 1 — with evidence]
- [Tendency 2]

## Quality Preferences

*What "done well" looks like to you, based on what earns positive notes and what earns mistake entries.*

- [Preference 1]
- [Preference 2]

## Growth Areas

*Where the data shows friction, repeated mistakes, or carried-over tasks.*

- [Area 1 — pattern observed across N sessions]
- [Area 2]

## Notable Shift Since Last Snapshot

*If a previous snapshot exists, what has changed?*

- [Difference or "First snapshot — no prior comparison"]
```

---

## Tone

- Observational, not judgemental
- Specific: cite evidence ("appears in 4 of 7 session learnings")
- Honest about gaps — this is for self-awareness, not performance review
- Keep each bullet to 1–2 sentences

---

## After Writing

Report to the user: 
- What files were analysed
- The top 2–3 most interesting observations
- Offer to open the file or discuss any section in depth
