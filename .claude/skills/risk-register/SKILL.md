---
name: risk-register
description: Capture, review, and close strategic execution risks. Surfaces risks with near-term trigger dates or stale reviews. Three modes — review (default), add, close.
---

## Purpose

Active monitoring of execution risks across the strategic pillars. Untracked risks compound into surprises. This skill keeps the register accurate, prompts review when entries go stale, and surfaces risks with near-term trigger dates before they become crises.

Tracker: `System/Risk_Register.md`. Read it for schema and surface logic.

## Usage

- `/risk-register` — review mode (default). List risks where `Trigger Date <= today + 30` OR `Last Reviewed > 14 days ago`.
- `/risk-register add` — capture a new risk via guided prompts.
- `/risk-register close <id>` — mark a risk closed or realised with outcome note.

`$MODE`: Optional. "review" (default) | "add" | "close <id>".

---

## Step 1: Review Mode (default)

Read `System/Risk_Register.md` Active table. For each `open` risk, calculate:
- `days_to_trigger = trigger_date - today` (skip if blank)
- `days_since_review = today - last_reviewed`

**Surface in two buckets:**

**Triggers in next 30 days:**
```
🔴 R-{id} · {pillar} · {description}
   Trigger: {date} ({N}d away) · Owner: {owner}
   L/I: {L}/{I} · Mitigation: {first 80 chars of mitigation}
```

**Stale reviews (>14 days):**
```
🟡 R-{id} · last reviewed {N}d ago · {description}
```

For each surfaced risk, ask one question via `AskUserQuestion`:
- **Update mitigation** — change Mitigation column inline
- **Mark reviewed** — bump Last Reviewed to today, no other changes
- **Close** — invoke `close` flow on this id
- **Skip** — leave as-is

If no risks need review, output: `Risk register is current — no triggers within 30 days, no stale reviews.`

---

## Step 2: Add Mode

Prompt for each field in order via `AskUserQuestion` where multi-choice fits, plain prompts otherwise:

1. **Description** (free text) — one sentence, what could happen
2. **Pillar** — pick from `System/pillars.yaml` or `cross-cutting`
3. **Trigger Date** — `YYYY-MM-DD` or "ongoing"
4. **Owner** — name; if it matches an `07-Areas/People/Internal/` page, use the wikilink
5. **Likelihood** — L / M / H
6. **Impact** — L / M / H
7. **Mitigation** — free text, one sentence

Generate next `R-NNN` id (highest existing + 1). Append row to Active table with `Last Reviewed = today`, `Status = open`.

If the new risk is M/H likelihood × H impact, suggest adding to project Master.md Key Risks section as well.

---

## Step 3: Close Mode

Argument: risk id (e.g. `R-002`).

Prompt: closed or realised?
- **Closed** = mitigated, no longer active. Capture one-line outcome.
- **Realised** = the risk happened. Capture one-line outcome and what we did about it.

Update the row:
- `Status` → `closed` or `realised`
- `Mitigation` → original + `; OUTCOME (YYYY-MM-DD): <outcome>`
- `Last Reviewed` → today

Move row to Archive section within the same edit. The 30-day rule from the tracker README is for hand-curation only — this skill moves it immediately for tidiness.

---

## Step 4: Verification (after any change)

Read back the updated table and show one line per affected risk:
```
✅ R-001 — Last Reviewed bumped to 2026-05-01
✅ R-002 — Mitigation updated
✅ R-003 — Closed (mitigated). Moved to Archive.
```

---

## Failure Handling

- **Pillars file missing**: warn and accept any pillar string. Add follow-up note to surface the missing file.
- **Risk id not found in close mode**: list current open ids and prompt again.
- **Markdown table parse error**: fall back to manual Edit. Don't half-write the file.

---

## Reuse

- Schema and surface logic mirror `System/Capacity_Windows.md` and `System/High_Stakes_Accounts.md`. The same awk pattern in `session-start.sh` works for filtering.
- `/save-insight` already uses an append-row-to-table pattern; reuse the same approach for `add` mode.

## Track Usage (Silent)

Update `System/usage_log.md` with the run mode (review/add/close) and counts.
