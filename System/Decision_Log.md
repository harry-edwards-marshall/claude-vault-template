# Decision Log

Tracks key product and strategic decisions with their rationale, options considered, reversal cost, and linked artefacts. Populated by:
- `/daily-review` Step 7.5 (the original entry point)
- `/save-insight --type=decision` (capture in-session when "we decided X" surfaces)

Run a quarterly scan to audit which assumptions proved wrong and what patterns emerge.

**Schema:**
- `Options Considered` — what alternatives were on the table (informs why this was a real decision, not a default).
- `Reversal Cost` — `low` / `medium` / `high`. High-cost decisions deserve more scrutiny on revisit.
- `Linked Artefacts` — PRD/Confluence/Jira/Loom URLs as **URL-as-link-text** per CLAUDE.md conventions.
- `Validation Date` is the **revisit-by** date. `session-start.sh` surfaces decisions whose revisit-by is in the past.
- `Outcome` is filled in on revisit.

**Archive policy:** `/improve` moves rows older than 90 days (with a non-empty Outcome) into `## Archive`. Active table stays lean.

| Date | Context | Decision | Options Considered | Rationale | Assumption | Reversal Cost | Validation Date | Linked Artefacts | Outcome |
|------|---------|----------|--------------------|-----------|------------|---------------|-----------------|------------------|---------|
| 2026-01-15 | Q1 planning | Ship feature A before feature B | A first / B first / defer both | Feature A unblocks three downstream workflows; B is nice-to-have | Users adopt A within 30 days | medium | 2026-03-01 | — | — |

---

## Archive
