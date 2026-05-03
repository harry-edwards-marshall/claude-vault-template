---
name: new-project
description: Create a new project in 05-Projects. Prompts for name and details, creates numbered folder and Master.md, adds to Strategic Overview index.
user-invocable: true
---

# New Project

Create a new project in 05-Projects with the standard structure.

## Usage

```
/new-project [project name]
```

If no name provided, prompt the user.

## Process

### Step 1: Get Project Details

1. **Project name** — From arguments or prompt. Use underscores for multi-word names (e.g. `Data_Quality_Improvement`).
2. **Subfolders** (optional) — Ask if they want specific subfolders. If not, skip.

### Step 2: Determine Next Number

- Scan `05-Projects/` for the highest numbered folder (pattern `NN_*`)
- Current highest is 07 (07_Feedback_and_Assessment_Loop). Next = 08.
- Use the next available number.

### Step 3: Create Folder Structure

1. Create `05-Projects/[NN]_[Project_Name]/`
2. Create `Master.md` in the project root using this template (replace `[Project Name]` with the actual name):

```markdown
# [Project Name]

## 0. Executive Summary

[1-2 sentence answer to: What are we building? Why?]

## 1. Problem Statement

[What problem does this solve?]

## 2. Strategic Importance

[Why does this matter for the broader strategy?]

## 3. Success Metrics

- [Metric 1]
- [Metric 2]
- [Metric 3]

## 4. Current Status

[Where are we now? What's done?]

## 5. Top 3 Risks

1. [Risk 1]
2. [Risk 2]
3. [Risk 3]

## 6. Next 30-Day Priorities

- [ ] [Priority 1]
- [ ] [Priority 2]
- [ ] [Priority 3]

---

**Subfolders:** [Add wikilinks to subfolders as needed]
```
4. If subfolders requested, create each with a README.md containing: `# [Folder Name]\n\n---\n\n*Add content.*`

### Step 4: Update Strategic Overview

- Add a row to the projects table in `05-Projects/README.md`
  - Format: `| NN | [[NN_Project_Name/Master\|NN_Project_Name]] | [one-line description] |`

### Step 5: Confirm

Output:
- Project created at: `05-Projects/[NN]_[Project_Name]/`
- Master.md seeded from template
- Added to 05-Projects/README.md
- Next: Fill in Master.md sections; add subfolder content as needed

## File Naming

- Folders: `NN_Project_Name` with underscores (e.g. `08_Data_Quality_Improvement`)
- No special characters; use underscores for spaces
