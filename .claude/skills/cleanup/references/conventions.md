# Filename & Link Conventions Quick Reference

Source of truth: `CLAUDE.md` → `## File Conventions`

## Filenames

| Element | Rule | Example |
|---------|------|---------|
| Dates | `YYYY_MM_DD` | `2026_03_26` |
| Multi-word proper nouns | Underscore-separated | `Jane_Smith`, `The_Hollywood_Hotel` |
| Segment separator | Hyphen between logical parts | `2026_03_26-Bob_Smith-Topic.md` |
| Meeting notes | `YYYY_MM_DD-Participant1-Participant2-Topic.md` | `2026_03_26-Jane_Smith-Alex_Jones-Design_review.md` |
| Interview transcripts | `YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_transcript.md` | `2026_02_01-Jane_Doe-Marriott-Interview_transcript.md` |
| Person pages | `Firstname_Lastname.md` | `Tom_Horner.md` |
| Jira/JPD pages | `{JIRA_ID}-{summary}.md` | `PROJ-123-Pricing_engine.md` |

## Links in Markdown

### Confluence (`/wiki/` in URL)

- **Link text = the URL itself** (not a descriptive title).
- **Always use short format:** `https://yourorg.atlassian.net/wiki/x/{tinyui}`
- Correct: `[https://yourorg.atlassian.net/wiki/x/AIEJZQ](https://yourorg.atlassian.net/wiki/x/AIEJZQ)`
- Wrong: `[Page Title](https://yourorg.atlassian.net/wiki/x/AIEJZQ)` (descriptive text)
- Wrong: `[https://yourorg.atlassian.net/wiki/spaces/TEAM/pages/123456789](...)` (long URL)

### Jira (`/browse/` in URL)

- **Link text = issue key** (not the full URL).
- Correct: `[PROJ-123](https://yourorg.atlassian.net/browse/PROJ-123)`
- Wrong: `[https://yourorg.atlassian.net/browse/PROJ-123](https://yourorg.atlassian.net/browse/PROJ-123)` (URL as text)

### How to tell them apart

- `/wiki/` in URL → Confluence → URL as link text
- `/browse/` in URL → Jira → issue key as link text
