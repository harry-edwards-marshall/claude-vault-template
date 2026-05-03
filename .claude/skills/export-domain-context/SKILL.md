---
name: export-domain-context
description: Export core domain knowledge into a flat folder for upload to Claude Projects or sharing with teammates. Includes strategic context, key documents, and synthesised research. Use when you want to bootstrap a Claude Project with your existing vault knowledge.
user-invocable: true
---

# Export Domain Context

Flatten and export your key domain knowledge into a single folder — ready to upload to Claude Projects or share as a knowledge bundle.

## Usage

```
/export-domain-context
/export-domain-context --area <area-name>
```

- No argument: exports strategic overview + all active project context
- `--area`: exports a specific area (e.g. `--area Product` exports `06-Areas/Product/`)

## What Gets Exported

By default:

| Source | What's included |
|--------|----------------|
| `05-Projects/00_Strategic_Overview/` | All files |
| `01-Quarter_Goals/Quarter_Goals.md` | Current quarter goals |
| `02-Week_Priorities/Week_Priorities.md` | Current week focus |
| `System/pillars.yaml` | Strategic pillars |
| `06-Areas/<specified-area>/` | Area-specific docs (if `--area` used) |

## Process

### Step 1: Determine Scope

Ask the user what they want to export if not specified. Options:
- Full strategic context (default)
- Specific project folder
- Specific area folder
- Custom selection

### Step 2: Copy and Flatten

Copy all selected files into `07-Resources/Claude_Project_Export/`:
- Remove nested folder structure (flatten to one level)
- Prefix filenames with their source folder for context: `Strategic_Overview-Master.md`
- Skip binary files, images, and `.DS_Store`

### Step 3: Generate Index

Create `07-Resources/Claude_Project_Export/00_INDEX.md`:

```markdown
# Context Export — [Date]

## What's in this folder

| File | Source | Description |
|------|--------|-------------|
| ... | ... | ... |

## How to use

Upload all files in this folder to a Claude Project as knowledge.
Then ask Claude questions about your domain with full context.
```

### Step 4: Report

Tell the user:
- How many files were exported
- The total size
- Path to the export folder
- Suggested next step (upload to Claude Projects)

## Output Location

`07-Resources/Claude_Project_Export/` — gitignored by default, so it won't be committed.

## When to Use

- Setting up a new Claude Project for a specific domain or project
- Sharing context with a teammate who's using Claude
- Creating a snapshot before a major strategic shift
- Preparing for a quarterly review or stakeholder presentation
