---
name: archive-project
description: Archive a completed project to 08-Archives. Prompts for outcome and learnings, moves folder, updates Master Index.
user-invocable: true
---

# Archive Project

Move a completed project from 05-Projects to 08-Archives.

## Usage

```
/archive-project [project name or path]
```

If no argument, prompt the user for the project to archive.

## Process

### Step 1: Identify Project

1. Get project name or path from arguments or prompt
2. Resolve to full path: `05-Projects/[NN]_[Project]/` — scan `05-Projects/` for a folder matching the name
3. Verify the folder exists and contains Master.md or meaningful content

### Step 2: Gather Archive Details

Prompt for (or ask if not provided):
- **Completion date** — YYYY_MM_DD
- **Outcome summary** — 1-2 sentences on what was achieved
- **Key learnings** — Bullets or short paragraph

### Step 3: Add Completion Note

Create or prepend to the project's Master.md:

```markdown
---
**Archived:** YYYY_MM_DD
**Outcome:** [Summary]
**Learnings:** [Key takeaways]
---
```

### Step 4: Move to 08-Archives

- **Source:** `05-Projects/[Hub]/[Project]/`
- **Destination:** `08-Archives/Projects/[Project]/`
- Ensure `08-Archives/Projects/` exists (create if not)
- Move the entire project folder, preserving structure

### Step 5: Update Project List

- Remove the project's row from the projects table in `05-Projects/README.md`

### Step 6: Confirm

Output:
- Project archived to: `08-Archives/Projects/[Project]/`
- Completion note added
- Master Index updated (if applicable)
- Project no longer in 05-Projects

## Notes

- Projects go to `08-Archives/Projects/[Project]/`
- **Feedback cycles** and date-prefixed projects may use `08-Archives/YYYYMMDD - Project/` (e.g. `08-Archives/20260200 - Feedback`) — use that pattern if the user prefers
- Do not delete; move only
