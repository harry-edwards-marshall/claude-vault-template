---
name: industry-truths
description: Capture and review time-horizoned strategic beliefs about your industry. Three modes — add (default), review, export. Populates System/Industry_Truths.md.
user-invocable: true
---

# Industry Truths

Capture market-level strategic assumptions about how your industry will evolve. Different from `PRD_Assumptions.md` (product-level feature assumptions) — these are broader market bets with a time horizon that inform roadmap positioning, competitive strategy, and investor/leadership narratives.

**Examples of Industry Truths:**
- "AI-driven pricing will be table stakes for mid-market hotels by 2027"
- "OTA commission pressure will drive direct booking investment among independents through 2026"
- "Fragmented PMS market will consolidate around 3–4 platforms by 2028"
- "Revenue managers will shift from manual override to exception-based workflows by Q4 2026"

## Usage

```
/industry-truths          — capture a new truth
/industry-truths review   — review active truths against recent evidence
/industry-truths export   — print all active truths (for context or strategy docs)
```

---

## Mode: Add (default)

### Step 1: Elicit the truth

Ask (or extract from conversation context):

1. **What's the belief?** State it as a prediction: "[X] will happen by [time horizon]." Push for specificity — vague beliefs age poorly.
2. **Category** — `Market` / `Technology` / `Regulation` / `Competitive` / `Customer`
3. **Confidence** — `high` (strong evidence, multiple signals) / `medium` (directional signal, some noise) / `low` (early hunch, single data point)
4. **Time Horizon** — year or quarter when this is expected to be true (e.g. `2027` or `Q3 2026`)
5. **Source** — where this came from: conference, customer signal, analyst report, competitor move, internal data, peer conversation
6. **Any contradicting signals?** Optional — if you're aware of evidence against this, capture it in Notes.

### Step 2: Check for duplicates

Read `System/Industry_Truths.md`. If a similar truth already exists, ask whether to update the existing row or add as a distinct variant.

### Step 3: Confirm before writing

Read back the truth in one sentence with its category, confidence, and time horizon. Wait for confirmation.

### Step 4: Append to tracker

Append a new row to the Active table in `System/Industry_Truths.md`. Set `Last Validated` to `—` (will be filled on first review). Set Status to `active`.

### Step 5: Confirm

Show the appended row. If the truth is relevant to an active project, suggest a cross-link to the project's Master.md.

### Step 6: Track usage

Update `System/usage_log.md` silently: `industry-truths:add`.

---

## Mode: Review (`/industry-truths review`)

Run when new market signals arrive — after a competitor move, industry conference, customer conversation, or quarterly planning cycle.

### Step 1: Read `System/Industry_Truths.md`

Load all active truths.

### Step 2: For each active truth, ask

- "Has anything happened that strengthens or weakens this belief?"
- Options: **Validate** (evidence supports it) / **Weaken** (contradicting signal) / **Disprove** (evidence against) / **Expire** (time horizon passed, call it) / **No change**

### Step 3: Update statuses

- `validated` — evidence confirms it; update `Last Validated` date; add evidence note
- `disproved` — contradicting evidence; update status and add note; truth stays visible for 90 days then archives
- `expired` — time horizon passed without resolution; update status; archives via `/improve`
- `active` — no change; update `Last Validated` date

### Step 4: Surface implications

For truths that changed status, note:
- What does this mean for your product strategy or roadmap?
- Should any PRD Assumptions be revisited? (cross-reference `System/PRD_Assumptions.md`)
- Should any active projects be affected?

### Step 5: Track usage

Update `System/usage_log.md` silently: `industry-truths:review`.

---

## Mode: Export (`/industry-truths export`)

Print all active truths as clean markdown, grouped by Category. Useful for pasting into strategy documents, stakeholder presentations, or quarterly reviews.

```markdown
## Industry Truths — [date]

### Market
- [Truth] _(Confidence: high | Horizon: 2027)_

### Technology
- [Truth] _(Confidence: medium | Horizon: Q4 2026)_

[etc.]
```

---

## When to Run Add Mode

Proactively offer `/industry-truths` when the user says things like:
- "I think by [year], X will be standard"
- "The market is moving towards X"
- "Competitors are all doing X now"
- "Hotels are starting to expect X"
- "I read/heard that X will happen"
- "Everyone at [conference] was talking about X"

## Track Usage

Update `System/usage_log.md` silently: `industry-truths:[mode]`.
