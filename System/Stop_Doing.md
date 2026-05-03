# Stop Doing

Strategic anti-patterns and de-scoped decisions. The point: surface what NOT to do during planning, before it slips back in. Read by `/week-plan` (reality-check), `/quarter-review` (graveyard pull), and `/backlog-triage` (when 3+ kills share a reason).

This file complements `08-Resources/Learnings/Mistake_Patterns.md`:
- **Mistake_Patterns.md** = behavioural patterns about how you work (e.g. "offsite weeks kill async").
- **Stop_Doing.md** = strategic patterns about what NOT to build/commit (anti-patterns) and what was explicitly de-scoped (graveyard).

Some patterns belong in both. When that happens, the entry in Stop_Doing.md should reference the Mistake_Patterns.md entry by name.

**Surface logic:**
- `/week-plan` Reality Check (Step 2.7b): match proposed priorities against active anti-patterns by keyword. Flag matches before priority lock.
- `/quarter-review`: pull Decision Graveyard rows from this quarter and surface "What we declined and why".
- `/backlog-triage` Step 5: when 3+ kills share a reason, append a candidate anti-pattern row.

**Curation rule:**
- ≤8 active anti-patterns at any time. If more, the list has lost discriminating power; merge or close.
- Graveyard entries persist until the next quarter review; archive after that.
- Update `Last Triggered` on anti-patterns whenever the pattern resurfaces. If `Last Triggered` is >180 days ago AND no other signal, move to Resolved.

---

## 1. Anti-Patterns

| Pattern | Why it fails | Signal to watch for | Alternative behaviour | First Seen | Last Triggered |
|---------|--------------|---------------------|------------------------|------------|----------------|
| Capturing "Look at X" / "Investigate Y" tasks without a clear deliverable | Research stubs accumulate, age out, and silently drop. Nothing ships from them. | Task title starts with "Look at", "Investigate", "Could we", or ends with "?" — and has no linked artefact. | Convert to a 30-min calendar block with a named output, or skip entirely. If genuinely useful, raise as a discovery ticket. | — | — |
| Treating async capacity during offsite weeks as normal | Offsites compress bandwidth to near-zero; tasks that look quick on paper don't get done; context-switching cost is too high. | Any P1/P2 with a due date during a `none` or `reduced` capacity window. | Move deep-work to first half of outbound travel day. Treat async capacity during offsites as zero in planning. | — | — |

---

## 2. Decision Graveyard — De-scoped This Quarter

| De-scoped Item | Date | Rationale | Pillar | Re-evaluate Trigger |
|----------------|------|-----------|--------|---------------------|

---

## Archive
