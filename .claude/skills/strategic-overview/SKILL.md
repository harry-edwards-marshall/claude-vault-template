---
name: strategic-overview
description: Surface strategic context from your Master Index. Outputs vision, priorities, risks, and dependencies across your active projects.
user-invocable: true
---

# Strategic Overview

Surface strategic context from the Master Index for quick clarity.

## Usage

```
/strategic-overview
```

## Process

### Step 1: Read Master Index

Read `06-Projects/00_Strategic_Overview/Master.md` (and any other Master files present in that folder).

### Step 2: Optionally Read Quarterly Themes

If `06-Projects/00_Strategic_Overview/Quarterly_Strategic_Themes.md` exists, read it for additional context.

### Step 3: Output Structured Summary

```markdown
## Strategic Overview

### Vision
[Executive summary and vision from Master]

### Current Quarter Priorities
- [Priority 1]
- [Priority 2]
- ...

### Key Risks
- [Risk 1]
- [Risk 2]
- ...

### Cross-Project Dependencies
[Table or bullets from Master]

### Status Dashboard
[Table from Master with project links]

### Quarterly Themes
[If applicable]
```

### Step 4: Add Wikilinks

Ensure project names in the output link to their Master.md files so the user can click through.

## When to Use

- Start of day or week for strategic grounding
- Before stakeholder meetings
- When feeling disconnected from the big picture
- QBR or performance review prep
