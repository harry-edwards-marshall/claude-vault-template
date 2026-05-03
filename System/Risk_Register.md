# Risk Register

Active monitoring of execution risks across the strategic pillars. Read by `session-start.sh`, `/week-plan`, and `/risk-register`. The point: surface risks with near-term trigger dates so they don't go invisible until they become crises.

**Schema:**
- `Risk ID` — `R-NNN` unique reference (R-001, R-002, ...).
- `Pillar` — pillar ID from `System/pillars.yaml` or `cross-cutting`.
- `Description` — one sentence: what could happen.
- `Trigger Date` — `YYYY-MM-DD` when this risk becomes critical or its window closes. Empty if ongoing-no-deadline.
- `Owner` — `[[wikilink]]` to `07-Areas/People/Internal/...` page or short name.
- `Likelihood` — `L` / `M` / `H`.
- `Impact` — `L` / `M` / `H`.
- `Mitigation` — one sentence: what we're doing about it.
- `Last Reviewed` — `YYYY-MM-DD`. Updated on review.
- `Status` — `open` / `closed` / `realised`. Closed = mitigated, no longer active. Realised = the risk happened; capture outcome in Mitigation column or move to Archive.

**Surface logic:**
- `session-start.sh`: banner any `open` risk where `Trigger Date <= today + 7` (always, including slim mode).
- `/week-plan`: Risks heads-up section listing all `open` risks scoring M/H likelihood AND H impact, plus any with Trigger Date in the target week.
- `/daily-plan`: silent — too noisy for daily.

**Curation rule:**
- Review weekly (run `/risk-register review` every Monday).
- ≤10 open risks at any time. If more, the register has lost discriminating power; consolidate or close.
- When a risk realises, capture the outcome inline and move the row to Archive within 30 days.

| Risk ID | Pillar | Description | Trigger Date | Owner | Likelihood | Impact | Mitigation | Last Reviewed | Status |
|---------|--------|-------------|--------------|-------|------------|--------|------------|---------------|--------|
| R-001 | ship_the_product | Key integration dependency may not be ready before launch | 2026-07-01 | [[You]] | M | H | Weekly check-in with dependency owner; prepare fallback scope | 2026-05-01 | open |

---

## Archive
