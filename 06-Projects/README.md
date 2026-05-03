# Projects

Time-bound strategic initiatives. Each project lives in a numbered folder.

## Structure

```
05-Projects/
├── 00_Strategic_Overview/   → Master.md — vision, priorities, dependencies
├── 01_Project_Alpha/        → Master.md + working files
├── 02_Project_Beta/         → Master.md + working files
└── ...
```

## Each Project Contains

- **`Master.md`** — What? Why? Done when? Next?
- Working files, sub-folders for phases or workstreams

## Creating a New Project

Run `/new-project` — Claude will prompt for a name, create the folder, and populate the Master.md template.

## Archiving a Project

Run `/archive-project` — Claude will prompt for outcome and learnings, then move the folder to `08-Archives/`.

## Status Icons

| Icon | Meaning |
|------|---------|
| 🟢 | On track |
| 🟡 | In progress / needs attention |
| 🔴 | Blocked / at risk |
| ✅ | Complete |
| ⏸️ | Paused |
