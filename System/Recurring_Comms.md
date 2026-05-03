# Recurring Comms Registry

Tracks comms you send on a recurring cadence (weekly OKR updates, status reports, standing emails). Populated by `/save-insight --type=recurring-comm`. Surfaced by `/daily-plan` (when due today) and `/week-plan` (when due this week).

The point: prevent the "I send this every week and the link/payload isn't in the vault" friction.

**Schema:**
- `Recipient` — person or distribution. Link to `07-Areas/People/...` page where one exists.
- `Cadence` — `weekly:Mon`, `weekly:Fri`, `biweekly:Tue`, `monthly:1st`, `monthly:last-Fri`, etc.
- `Payload` — what's actually sent (links, doc, status update). Use URL-as-link-text per CLAUDE.md.
- `Owner` — who drafts it.
- `Last Sent` — `YYYY-MM-DD` of most recent send. Updated when sent.
- `Notes` — context, dependencies, escalation if missed.

**Surface logic:**
- `/daily-plan` Heads Up: if `Cadence` matches today's day-of-week and `Last Sent` is missing or older than the cadence period.
- `/week-plan` Strategic Context: list all comms due this week so they get scheduled into Tasks.md.

**Archive policy:** When a comm is paused or ended, move the row to `## Archive` with an end-date note. Don't delete — historic cadence is useful pattern data.

| Recipient | Cadence | Payload | Owner | Last Sent | Notes |
|-----------|---------|---------|-------|-----------|-------|
| [[Manager_Name]] | weekly:Fri | OKR status update — link to shared doc | You | — | Send before 4pm; include 3 key wins + 1 blocker |

---

## Archive
