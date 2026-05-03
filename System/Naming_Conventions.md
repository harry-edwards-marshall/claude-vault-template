# File Naming Conventions

## Format Rules

- Date format: `YYYY_MM_DD`
- Multi-word names, places, companies: separate with underscores — `First_Last`, `The_Grand_Hotel`
- Separate file segments with hyphens — `2026_02_01-Bob_Smith-The_Grand_Hotel-Interview_transcript.md`

## File Types

- Meeting notes: `YYYY_MM_DD-Participant1-Participant2-Topic.md`
- Customer Interview transcripts: `YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_transcript.md`
- Person pages: `Firstname_Lastname.md`
- Company pages: `Company_Name.md`
- JPD and Jira pages: `{jira_ID}-{summary}.md`

## Jira & Confluence Link Rules

**Jira IDs** follow the pattern `{PREFIX}-{NUMBER}` (e.g. `PROJ-123`, `FN-180`). Any `{2–5 uppercase letters}-{number}` pointing to your Atlassian instance is a Jira ID.

When referencing a Jira ID, use the **full URL as the link text**:
`[https://yourorg.atlassian.net/browse/PROJ-123](https://yourorg.atlassian.net/browse/PROJ-123)` — do **not** use the Jira ID as link text.

**Confluence links** (`yourorg.atlassian.net/wiki/...`): Always show the **URL as the link text**, hyperlinked to itself. Use **short link** format (`/wiki/x/...`) not long format.
- Correct: `[https://yourorg.atlassian.net/wiki/x/AIEJZQ](https://yourorg.atlassian.net/wiki/x/AIEJZQ)`

**How to tell apart:** Jira links contain `/browse/`. Confluence links contain `/wiki/`. Both use full URL as link text.
