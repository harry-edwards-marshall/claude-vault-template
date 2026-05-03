# Capacity Windows

Declares periods of reduced or zero working capacity (medical, holidays, offsites, deep work blocks). Read by `/week-plan`, `/daily-plan`, and `session-start.sh` so planning skills don't quietly stage P1s into windows where they can't realistically land.

The point: stop the "offsite weeks kill async tasks" pattern from being silent.

**Schema:**
- `Start` / `End` — `YYYY-MM-DD` (inclusive both ends). Single-day windows have Start = End.
- `Capacity` — `none` (out of office) / `reduced` (~30–50% normal — meetings, light comms only) / `meeting-heavy` (no deep work realistic).
- `Reason` — short label. `medical:procedure`, `medical:recovery`, `offsite`, `holiday`, `travel`, `family`.
- `Notes` — context. What can/can't be committed during this window. Who covers what.

**Surface logic:**
- `session-start.sh`: if today falls inside a window, prepend a banner to session context.
- `/week-plan`: if any day in the target week falls inside a `none` or `reduced` window, refuse to stage new P1s for those days unless explicitly overridden. Show the window in the calendar shape table.
- `/daily-plan`: if today is in a window, cap "If I only do three things today" at 1 (for `reduced`) or zero (for `none`), and surface the window context in Heads Up.

**Edit discipline:** When dates shift, update in place. Don't keep stale windows — past windows get archived after 30 days.

---

## Active

| Start | End | Capacity | Reason | Notes |
|-------|-----|----------|--------|-------|
| 2026-06-15 | 2026-06-19 | none | offsite | Company offsite. No async capacity. Move P1s to week prior. |

---

## Archive
