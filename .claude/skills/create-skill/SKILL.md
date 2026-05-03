---
name: create-skill
description: Create a new custom skill with proper structure and SKILL.md template.
---

# Create Custom Skill

Create your own skill with the proper folder structure.

## How It Works

When you create a skill with this command:
1. Creates the skill folder under `.claude/skills/`
2. Creates the proper SKILL.md structure
3. Sets up optional folders for scripts, references, and assets

## Process

### Step 1: Get Skill Details

Ask the user:

```
What should this skill do?

Give me:
1. A short name (e.g., "meeting-notes", "weekly-report")
2. What it should help you with (1-2 sentences)
```

### Step 2: Create the Skill

**Skill folder:** `.claude/skills/{name}/`

**Create SKILL.md:**

```markdown
---
name: {name}
description: {user's description}
---

# {Title Case Name}

{User's description expanded into a helpful intro}

## Process

### Step 1: [First Step]

[Instructions for what to do]

### Step 2: [Second Step]

[Instructions for what to do]

## Notes

- Edit `.claude/skills/{name}/SKILL.md` to modify
```

### Step 3: Confirm

```
✅ Created skill: /{name}

Your skill is ready to use. Run /{name} to try it.

**To edit:** Modify .claude/skills/{name}/SKILL.md
```

## Examples

**User:** "I want a skill for preparing board updates"

**Result:**
- Folder: `.claude/skills/board-update/`
- Invoke with: `/board-update`

**User:** "Create a skill called weekly-standup"

**Result:**
- Folder: `.claude/skills/weekly-standup/`
- Invoke with: `/weekly-standup`

## Tips

- Keep skill names short and descriptive
- Use hyphens, not spaces or underscores
- The skill can reference other files in its folder (scripts/, references/, assets/)
