# High-Stakes Accounts Index

Customer accounts whose follow-ups warrant elevation in `/daily-plan` Focus Recommendation. Tasks mentioning these account names — or person names linked from these company pages — get surfaced above the standard P1 list with the dollar/strategic context inline.

The point: stop high-value account tasks from defer-stacking under standard priorities.

**Schema:**
- `Account` — link to `07-Areas/Companies/Hotels/...` page.
- `Stakes` — short framing of why high-stakes (e.g. "$2M ARR pipeline", "reference customer at risk", "competitive switch threat").
- `Primary Contact` — link to `07-Areas/People/External/...` page.
- `Trigger Names` — additional names/keywords `/daily-plan` should match in `05-Tasks/Tasks.md` to elevate.
- `Window` — `YYYY-MM-DD` deadline for current opportunity, if time-bound. Empty if ongoing.
- `Last Touch` — `YYYY-MM-DD` of last meaningful contact. Updated on review.

**Surface logic:**
- `/daily-plan` Step 3: scan vault `05-Tasks/Tasks.md` task titles. If any task title contains an `Account` name OR a `Trigger Name`, prepend a `🎯 High-Stakes` block above standard Focus Recommendation, listing matched tasks with stakes context inline.
- `/week-plan` Step 2.6: surface Window deadlines falling within the target week as commitment-class items.

**Curation rule:** ≤5 active accounts at any time. Stakes-framing should make it obvious why the line is held. When stakes resolve (deal won, deal lost, churn averted), archive the row.

---

## Active

| Account | Stakes | Primary Contact | Trigger Names | Window | Last Touch |
|---------|--------|-----------------|---------------|--------|------------|
| [[Acme_Hotel_Group]] | $500K ARR at risk — evaluating competitor switch | [[Jane_Smith]] | Jane, Acme, hotel group | 2026-07-01 | 2026-05-10 |

---

## Archive
