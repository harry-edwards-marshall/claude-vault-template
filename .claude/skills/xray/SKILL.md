---
name: xray
description: Vault analysis — finds orphaned files, dead wikilinks, stale inbox items, projects with no tasks, and unreferenced person pages.
---

## Purpose

Lint the vault for structural entropy. Surfaces problems that silently accumulate — orphaned files, dead links, stale inbox, disconnected projects and people.

---

## Scan 1: Root-Level Orphans

Find files at the repository root that don't belong to the PARA structure:

```bash
find . -maxdepth 1 -type f -name "*.md" ! -name "CLAUDE.md" ! -name "README.md" 2>/dev/null
```

**Flag:** Any `.md` file at root that isn't `CLAUDE.md` or `README.md` → suggest moving to appropriate PARA folder.

---

## Scan 2: Stale Inbox Items

Find files in `00-Inbox/` older than 14 days:

```bash
find 00-Inbox/ -type f -name "*.md" -mtime +14 2>/dev/null
```

**Flag:** Each file with age in days → suggest triage (move to project, archive, or delete).

---

## Scan 3: Unreferenced Person Pages

For each person page in `06-Areas/People/Internal/` and `06-Areas/People/External/`:

1. Extract the person's name from the filename (e.g., `John_Doe.md` → "John Doe", "John_Doe")
2. Search all meeting notes (`06-Areas/Meetings/`, `00-Inbox/Meetings/`) and project files for references
3. Also check for `[[wikilink]]` references across the vault

```bash
# For each person file, search for references
grep -rl "John_Doe\|John Doe" --include="*.md" 06-Areas/Meetings/ 05-Projects/ 00-Inbox/ 2>/dev/null
```

**Flag:** Person pages with zero references outside their own file → "Consider archiving or enriching"

**Skip:** Don't flag people in `README.md` files or template files.

---

## Scan 4: Projects Without Tasks

For each project folder in `05-Projects/`:

1. Get the project name
2. Search `04-Tasks/Tasks.md` for any task referencing that project
3. Check if the project's own files have unchecked items (`- [ ]`)

**Flag:** Projects with no tasks in `Tasks.md` AND no unchecked items in project files → "Project may be stale or complete — consider archiving"

---

## Scan 5: Broken Wikilinks

Scan all `.md` files for `[[wikilinks]]`:

```bash
grep -roh '\[\[[^]]*\]\]' --include="*.md" . 2>/dev/null | sort -u
```

For each unique wikilink:
1. Extract the target (e.g., `[[Some Page]]` → `Some_Page.md`)
2. Search for a matching file anywhere in the vault
3. If no match found → flag as broken

**Flag:** Each broken wikilink with the file it appears in.

---

## Scan 6: Empty Key Sections

Check these files for template-only content (headings with no real content beneath):

- `01-Quarter_Goals/Quarter_Goals.md`
- `02-Week_Priorities/Week_Priorities.md`
- `04-Tasks/Tasks.md`

**Detection:** A section is "empty" if the content between two headings contains only:
- Whitespace
- Template placeholders like `[...]`, `TBD`, `TODO`
- Empty list items (`- `)

**Flag:** Each empty section with the file and heading name.

---

## Output Format

```markdown
# 🔍 Vault X-Ray — YYYY-MM-DD

## Summary

| Scan | Issues | Severity |
|------|--------|----------|
| Root orphans | X files | 🟡 |
| Stale inbox | X items (oldest: Y days) | 🟡/🔴 |
| Unreferenced people | X pages | 🟡 |
| Projects without tasks | X projects | 🟡 |
| Broken wikilinks | X links | 🔴 |
| Empty sections | X sections | 🟡 |

**Total issues: X** | **Vault health: [Good/Fair/Needs Attention]**

---

## 📁 Root-Level Orphans

| File | Suggested Location |
|------|--------------------|
| `notes.md` | `00-Inbox/` or `07-Resources/` |

---

## 📥 Stale Inbox Items

| File | Age (days) | Suggestion |
|------|------------|------------|
| `random-note.md` | 21 | Triage: move or archive |

---

## 👤 Unreferenced Person Pages

| Person | Location | Last Modified |
|--------|----------|---------------|
| John Doe | Internal/ | 2026-01-15 |

---

## 📂 Projects Without Tasks

| Project | Last Modified | Suggestion |
|---------|---------------|------------|
| Old Project | 2025-12-01 | Archive? |

---

## 🔗 Broken Wikilinks

| Link | Found In |
|------|----------|
| `[[Missing Page]]` | `06-Areas/Meetings/2026_03_01-Standup.md` |

---

## 📝 Empty Sections

| File | Section |
|------|---------|
| `Quarter_Goals.md` | ## Q1 Metrics |
```

**Severity logic:**
- 🟢 Good = 0-3 total issues
- 🟡 Fair = 4-10 issues
- 🔴 Needs Attention = 10+ issues or any broken wikilinks > 5

---

## Follow-Up Actions

After presenting results, offer:
1. "Want me to fix the broken wikilinks?" (create stub pages or correct spelling)
2. "Want me to triage the stale inbox items now?" (run `/triage`)
3. "Want me to archive the stale projects?"

---

## Track Usage (Silent)

Update `System/usage_log.md`.
