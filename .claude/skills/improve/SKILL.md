---
name: improve
description: Surface system friction from session learnings, manage the improvement backlog, and optionally implement top-ranked items.
---

## Purpose

Capture what the *system itself* should improve. Scans session learnings for friction points, manages a prioritised backlog, and can implement fixes directly.

---

## Step 1: Scan Recent Session Learnings

Read all files in `System/Session_Learnings/` from the last 14 days:

```bash
find System/Session_Learnings/ -name "*.md" -mtime -14 2>/dev/null
```

For each file, look for system-related friction:
- MCP failures or slowness
- Skill gaps or missing features
- Hook false positives or performance issues
- Vault structure problems
- Workflow bottlenecks
- Things the user had to repeat or correct

**Classify each finding:**
- **Category:** mcp | skill | hook | vault | workflow | other
- **Impact estimate:** 1-100 based on frequency × severity
  - High frequency + blocks work = 80-100
  - Medium frequency + causes friction = 40-79
  - Low frequency + minor annoyance = 1-39

---

## Step 2: Read Existing Backlog

Read `System/Improvement_Backlog.md` and check for:
- Duplicates of newly found items
- Items already marked as done
- Items that may no longer be relevant

---

## Step 3: Present Findings

Show the user:

```
# 🔧 System Improvement Scan

## New Friction Points Found

| # | Issue | Category | Impact | Source |
|---|-------|----------|--------|--------|
| 1 | Todoist MCP times out during daily-plan | mcp | 75 | 2026-03-10, 2026-03-12 |
| 2 | person-context-injector fires on inbox files | hook | 60 | 2026-03-11 |
| 3 | No way to know when long skills complete | workflow | 55 | 2026-03-09 |

## Existing Backlog (X items)

| # | Item | Impact | Status |
|---|------|--------|--------|
| 1 | [Existing item] | 80 | planned |

## Suggested Actions

1. **Add items 1-3 to backlog?**
2. **Any items to remove or reprioritise?**
3. **Want to implement the top-ranked item now?**
```

---

## Step 4: Update Backlog

Based on user input:
- Add new items to `System/Improvement_Backlog.md`
- Update status of existing items
- Re-sort by impact score (highest first)

---

## Step 5: Implement (Optional)

If the user chooses to implement an item:
1. Read the relevant files (skill, hook, config)
2. Propose the change
3. Get user confirmation
4. Make the edit
5. Mark the backlog item as `done`

---

## Track Usage (Silent)

Update `System/usage_log.md`.
