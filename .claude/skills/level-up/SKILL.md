---
name: level-up
description: Progressive feature discovery — analyses skill usage patterns and suggests underused capabilities with concrete reasons.
---

## Purpose

You have 40+ skills but likely use 5-8 regularly. This skill reads usage data and current context to surface capabilities you're missing out on.

---

## Step 1: Read Usage Data

Read `System/usage_log.md` and count skill usage frequency.

Parse each line for the format: `YYYY-MM-DD | skill_name | context`

Build a frequency table:
```
daily-plan: 15 uses
meeting-prep: 8 uses
triage: 2 uses
xray: 0 uses
...
```

---

## Step 2: Identify Underused Skills

List all available skills (from `.claude/skills/` directories).

Categorise:
- **Never used:** 0 entries in usage log
- **Rarely used:** 1-3 entries total
- **Regular:** 4+ entries

Focus on never-used and rarely-used skills.

---

## Step 3: Cross-Reference with Context

Read current context to make relevant suggestions:

1. **Calendar:** Check tomorrow's meetings via `gcal_list_events`
   - If meetings exist and `/meeting-prep` is rarely used → suggest it

2. **Tasks:** Read `04-Tasks/Tasks.md`
   - If task count is high and `/triage` is rarely used → suggest it

3. **Projects:** Check `05-Projects/` activity
   - If projects exist and `/project-health` is rarely used → suggest it

4. **Week position:** Check day of week
   - If Friday and `/week-review` hasn't been used this week → suggest it
   - If Monday and `/week-plan` hasn't been used → suggest it

5. **Quarter position:** Check month
   - If near quarter end and `/quarter-review` is unused → suggest it

6. **Inbox:** Check `00-Inbox/` file count
   - If items accumulating and `/triage` is unused → suggest it

---

## Step 4: Present Suggestions

Show 2-3 contextually relevant suggestions:

```
# 🎯 Level Up — Skill Discovery

## Your Usage Pattern

You've used **8 of 40** available skills.

**Most used:** daily-plan (15), meeting-prep (8), daily-review (6)
**Never tried:** xray, improve, health-check, save-insight, strategic-overview, ...

## Suggested Skills to Try

### 1. `/meeting-prep` → You have 3 meetings tomorrow
You've only used this twice, but tomorrow is packed. It pulls attendee context,
related topics, and open action items so you walk in prepared.

**Try:** Run `/meeting-prep` before your first meeting tomorrow.

### 2. `/xray` → Your inbox has 7 items older than 2 weeks
This scans your vault for structural issues — stale inbox, broken links,
orphaned files. Good for a monthly cleanup.

**Try:** Run `/xray` now to see what needs attention.

### 3. `/strategic-overview` → Haven't checked strategy context in 3 weeks
Surfaces vision, priorities, risks, and dependencies from your Master Index.
Useful before planning sessions or stakeholder updates.

**Try:** Run `/strategic-overview rms` before your next planning session.
```

---

## Step 5: Track Discovery

If the user tries a suggested skill, it'll naturally appear in the usage log next time.

---

## Track Usage (Silent)

Update `System/usage_log.md`.
