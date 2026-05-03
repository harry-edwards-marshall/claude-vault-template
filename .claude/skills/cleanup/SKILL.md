---
name: cleanup
description: Vault hygiene — audit filenames against CLAUDE.md conventions, route inbox items to PARA destinations, file away misplaced files, normalise Confluence links (long→short, URL-as-link-text), and produce a consolidated Cleanup report. Use when the user says "cleanup", "tidy up", "fix filenames", "fix links", or wants a hygiene pass on recently created files.
---

Consolidates filename checks, inbox routing, Confluence link fixes, and new-file filing into a single skill. Default invocation produces a full **Cleanup report**; granular modes are available for targeted runs.

## Usage

- `/cleanup` — Full Cleanup report (default)
- `/cleanup naming` — Filename convention audit only
- `/cleanup inbox` — Inbox → PARA routing only
- `/cleanup file` — File away misplaced / recently created files only
- `/cleanup links` — Confluence link normalization only

## Arguments

$MODE: Optional. `naming` | `inbox` | `file` | `links` | `report` | `all`. Default: `report`.

`report` and `all` are synonyms — both run the full Cleanup report.

---

## Demo Mode Check

Before executing, check if demo mode is active:

1. Read `System/user-profile.yaml` and check `demo_mode`
2. **If `demo_mode: true`:**
   - Display: "Demo Mode Active — Using sample data"
   - Use `System/Demo/` paths instead of root paths
   - Write any output to `System/Demo/` subdirectories
3. **If `demo_mode: false`:** Use normal vault paths

---

## Step 0: Load Strategic Context

Read these files to understand current priorities (needed for inbox routing and filing confidence):

1. `03-Week_Priorities/Week_Priorities.md` — this week's focus
2. `01-Quarter_Goals/Quarter_Goals.md` — current quarter's goals
3. Scan `06-Projects/` for active project names and paths
4. Scan `07-Areas/People/Internal/` and `07-Areas/People/External/` for person pages
5. Read `System/pillars.yaml` for pillar keywords

This context informs routing suggestions — entries matching current priorities get higher confidence.

---

## Step 1: Filename Convention Audit (mode: `naming`)

### Scope

- If the user provides a file list, check those files.
- Otherwise scan: `00-Inbox/`, repo root `.md` files (excluding `CLAUDE.md`, `README.md`), and optionally recently modified files (user can specify a time window, e.g. "this week").

### Checks (from CLAUDE.md `## File Conventions`)

| Rule | Pattern | Example |
|------|---------|---------|
| Date segments | `YYYY_MM_DD` (underscores, not hyphens) | `2026_03_26` |
| Multi-word proper nouns | Underscores between words | `Jane_Smith` |
| Segment separators | Hyphens between logical segments | `2026_03_26-Bob_Smith-Topic.md` |
| Meeting notes | `YYYY_MM_DD-Participant1-Participant2-Topic.md` | |
| Interview transcripts | `YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_transcript.md` | |
| Person pages | `Firstname_Lastname.md` | `Tom_Horner.md` |
| Jira/JPD pages | `{JIRA_ID}-{summary}.md` | `PROJ-123-Pricing_engine.md` |

### Output

Table of violations:

```
| Current name | Suggested name | Reason | Risk |
```

**Risk column:** Flag when a rename could break `[[wikilinks]]` — grep for `[[Old_Name]]` across the vault and list affected files.

### Safety

- Never rename without explicit user confirmation.
- Present the full plan, wait for approval, then execute renames with `mv`.

---

## Step 2: Inbox → PARA Destination (mode: `inbox`)

Route files in `00-Inbox/` to their correct PARA folder.

### Process

1. Apply naming fixes from Step 1 to inbox files first (suggest, don't auto-apply).
2. For each inbox file (excluding `README.md`):
   - Read content.
   - Match against strategic context from Step 0 (week priorities, quarter goals, project names, person names, pillar keywords).
   - Suggest a destination with confidence:

```
File: [filename]
Strategic match: [Week Priority / Q Goal / Project / Person / none]
Destination: [exact path]
Confidence: [high / medium / low]
```

3. Sort suggestions: week priority matches first, then quarter goal matches, then entity matches, then generic routing.
4. **Require user approval** before moving any files. Use `mv`, not `cp`.

### Category fallback (when no entity match)

| Destination | Criteria |
|-------------|----------|
| `06-Projects/` | Has deadline, specific outcome, time-bound |
| `07-Areas/{specific}/` | Belongs to an ongoing area (Meetings, People, etc.) |
| `08-Resources/` | Reference material, research, learnings |
| `09-Archives/` | Old, completed, no longer active |
| Delete | No value, redundant, temporary |

### Delegation

For scattered unchecked `- [ ]` task extraction from notes, point the user to `/triage tasks` rather than reimplementing that logic.

---

## Step 3: File Away New / Misplaced Files (mode: `file`)

### Scope

- If the user provides a list of recently created file paths, validate those.
- Otherwise offer a **time-based scan**: files modified in the last N days in `00-Inbox/`, repo root, and common hot spots.

### Process

For each misplaced file:

1. **Check the filename** against Step 1 rules — suggest rename if needed.
2. **Suggest destination folder** using the same strategic context as Step 2.
3. Present combined rename + move as a single plan.

Wait for user confirmation before executing.

---

## Step 4: Confluence Link Normalization (mode: `links`)

### Scope

Same files as the active mode's scope. In `report` mode, scan all files touched by Steps 1–3 plus optionally a broader vault scan.

### Detect

Search for Markdown links matching `yourorg.atlassian.net/wiki/` that use the **long** form:
- `/wiki/spaces/.../pages/...`
- Any `yourorg.atlassian.net/wiki/` URL that is **not** in the short `/wiki/x/...` format

Also detect **Confluence links with descriptive link text** instead of URL-as-link-text:
- Wrong: `[Page Title](https://yourorg.atlassian.net/wiki/x/AIEJZQ)`
- Right: `[https://yourorg.atlassian.net/wiki/x/AIEJZQ](https://yourorg.atlassian.net/wiki/x/AIEJZQ)`

### Fix

1. **Long → short URL:** Extract the page ID from the long URL. Use the Atlassian MCP (`getConfluencePage` with the page ID) to retrieve the page and obtain the `tinyui` / short link. Replace the long URL with `https://yourorg.atlassian.net/wiki/x/{tinyui}`.
2. **Descriptive link text → URL-as-link-text:** Replace `[descriptive text](confluence_url)` with `[confluence_url](confluence_url)`.
3. If the short URL **cannot be resolved** (MCP unavailable, page deleted, etc.), **flag it** in the report with the long URL and a reminder to obtain the short link manually from Confluence (Share → Copy link). Do not invent `wiki/x/` slugs.

### Jira links — leave alone

Links containing `/browse/` are Jira links. These use **issue key as link text** (opposite convention). Do not modify them unless the link text is wrong (e.g. full URL instead of issue key).

### Output

```
| File | Current link | Fixed link | Issue |
```

Wait for user confirmation before applying fixes.

---

## Step 5: Cleanup Report (mode: `report` — default)

The default invocation. Runs all four steps and produces a consolidated report.

### Report structure

```
=== CLEANUP REPORT ===

--- NAMING ISSUES ---
[Table from Step 1, or "No naming issues found."]

--- INBOX ROUTING ---
[Suggestions from Step 2, or "Inbox is empty."]

--- MISPLACED FILES ---
[Suggestions from Step 3, or "No misplaced files found."]

--- CONFLUENCE LINKS ---
[Table from Step 4, or "All Confluence links are correctly formatted."]

--- NEXT STEPS ---
- Run `/xray` for broken wikilinks, stale inbox items (>14 days), unreferenced person pages, and projects without tasks.
- Run `/triage tasks` to extract scattered unchecked tasks from notes.
- If naming or routing patterns keep recurring, consider `/improve` to log the friction.

=== ACTIONS ===
[Numbered list of all proposed changes from above sections]

Proceed with all actions? [y/n] Or pick specific items by number.
```

### Confirmation

- Present the full report.
- Wait for user to approve all, select specific items, or decline.
- Execute approved changes, then show a summary of what was done.

---

## Notes

- Never auto-apply changes without confirmation.
- Use `mv` (not `cp`) when moving files.
- After any rename, flag files containing `[[Old_Name]]` wikilinks that may need updating.
- This skill reads CLAUDE.md `## File Conventions` as the source of truth for all naming and link rules. If conventions change there, this skill automatically picks up the new rules.
- For extensibility, user-specific routing hints can be added to `references/routing_notes.md` in this skill's folder. Read that file (if it exists) during Step 0 for additional routing context.

---

## Track Usage (Silent)

Update `System/usage_log.md` to mark cleanup as used.
