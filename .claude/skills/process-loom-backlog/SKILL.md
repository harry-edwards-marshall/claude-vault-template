---
name: process-loom-backlog
description: Process raw Loom transcripts in 07-Areas/Meetings/Loom_Transcripts/ into structured summaries. Replaces verbatim speech-to-text with a scaled summary (length proportional to meeting duration and density). Run in batches of 10 to keep context manageable. Use when transcripts contain "## Full Transcript" sections. Invoke with /process-loom-backlog.
---

# Process Loom Transcript Backlog

Replace raw verbatim Loom transcripts with structured summaries. Raw transcripts are always re-fetchable from Loom via MCP — storing them wastes vault tokens on every future read.

## How to Invoke

| Command | Behaviour |
|---------|-----------|
| `/process-loom-backlog` | Process the next 10 unprocessed transcripts |
| `/process-loom-backlog all` | Process all remaining transcripts without pausing (use with caution on large backlogs) |
| `/process-loom-backlog status` | Report how many raw vs processed transcripts exist, no changes made |

---

## Process

### Step 1: Discover Raw Transcripts

Find all files in `07-Areas/Meetings/Loom_Transcripts/` that contain `## Full Transcript`:

```bash
grep -rl "## Full Transcript\|## Raw Transcript" 07-Areas/Meetings/Loom_Transcripts/ | sort
```

- Sort oldest-first (by filename, which starts with `YYYY_MM_DD`)
- Report total count: "X transcripts need processing"
- For `/process-loom-backlog status`: stop here and report counts only

### Step 2: Process in Batches

Take the first 10 files from the list (or all if `/process-loom-backlog all`).

For each file, execute Steps 3–5 in sequence before moving to the next.

### Step 3: Read and Extract Raw Content

Read the file. Extract:
- **Title** — from the `# ` heading or filename
- **Date** — from YAML frontmatter `date:` field or filename prefix
- **Duration** — from frontmatter `duration:` or `**Duration:**` line
- **URL** — from frontmatter `loom_url:` or `**Loom:**` line
- **Raw transcript** — the full content under `## Full Transcript` or `## Raw Transcript`

Determine meeting length from duration to calibrate summary depth:
- **< 5 min** — minimal: 2-sentence summary, 2–3 bullets
- **5–20 min** — standard: 3-4 sentence summary, 4–6 bullets
- **20–60 min** — full: 4-5 sentence summary, 6–10 bullets
- **> 60 min** — extended: 5+ sentence summary, up to 12 bullets, consider ## Context section

### Step 4: Generate Summary

Read the raw transcript carefully and produce:

**## Summary**
Narrative prose (scaled to meeting length per Step 3). Cover: what the meeting was about, the core thread of discussion, and the outcome or conclusion. For strategic meetings (roadmap, vision, planning), include the key framing — not just topic labels. Do not list topics; synthesise them.

**## Key Points & Decisions**
Bullet list scaled to meeting density:
- State decisions with enough context to be useful later ("Decided to delay X until Y because Z", not just "Discussed X")
- Include insights, conclusions, and shifts in direction
- Surface disagreements and how they were resolved
- Include important facts, numbers, or commitments mentioned
- Skip filler, small talk, and digressions

**## Actions**
Concrete next steps extracted from the transcript:
- Owner where stated
- Open questions requiring follow-up
- Omit this section if no actions were mentioned

**## Context & Background** *(optional)*
Include only for strategically significant meetings — roadmap sessions, vision workshops, cross-team alignment calls, or decisions that connect to active projects. 2–4 sentences on why the meeting happened and what it feeds into. Skip for routine 1:1s, quick standups, or demo recordings.

**Infer attendees** from the transcript where possible (names mentioned, voices, sign-off phrases). If unclear, omit the field.

### Step 5: Write Processed File

Overwrite the original file with the processed content. Use this exact structure:

```markdown
# {Title} — Loom Transcript

**Date:** {YYYY-MM-DD}
**Duration:** {Xm Xs}
**URL:** {loom_url}
**Attendees:** {names or "Not identified"}

---

## Summary

{narrative prose}

## Key Points & Decisions

- {point}
- {point}

## Actions

- {action with owner}

## Context & Background

{optional — only for strategically significant meetings}
```

Preserve the original YAML frontmatter block unchanged at the top of the file (before the `#` heading).

### Step 5.5: Update Index

Load `07-Areas/Meetings/Loom_Transcripts/_index.md` **once at the start of the batch** (before processing any file), not once per file.

For each file processed in the batch:
- Find its existing row by matching the date and a substring of the title or URL
- If found: replace the `Summary` cell with the first sentence of the newly generated summary
- If not found: append a new row using the extracted date, title, duration, URL, and first sentence of summary

After the full batch completes: write the updated index **once**, and update the `updated:` date and `count:` field in the frontmatter. This keeps index writes at O(1) per batch regardless of batch size.

If `_index.md` does not exist, skip this step with a note in the batch report.

### Step 6.5: Create Tasks for Actions

For each action item extracted in Step 4 (items in the `## Actions` section with a clear commitment or owner):

1. Check if an identical or near-identical task already exists in `05-Tasks/Tasks.md` (title match, case-insensitive)
2. If not, append to the appropriate priority section in `05-Tasks/Tasks.md`:
   - P1 if the action is a commitment to an external person (hotel, partner, customer)
   - P2 by default
   - Format: `- [ ] [action text] — Source: [Loom: Video Title](loom_url) (YYYY-MM-DD)`

If `05-Tasks/Tasks.md` doesn't have a clear P2 section, append under P2. If Tasks.md doesn't exist, skip this step with a note.

Count created tasks and include in the batch report.

### Step 6.6: Capture Decisions to Decision Log

For each decision extracted in Step 4 (items in `## Key Points & Decisions` that clearly state a decision — words like "Decided to", "Going with", "Chose X over Y", "Locked in", or any explicit `Decision:` framing):

1. Check if a similar entry already exists in `System/Decision_Log.md` Active table (rough match on the decision text).
2. If not, propose appending — but **do not auto-append silently**. Decisions are higher-value than tasks; misclassification is worse than missing one.
3. Surface in the batch report as: `Decision candidate from {{file}}: "{{decision text}}" — append to Decision_Log? (y/n/edit)`
4. On confirmation, append a row using the `/save-insight --type=decision` schema:
   - `Date` = meeting date
   - `Decision` = the captured text
   - `Options Considered` = "—" (not in transcript) — flag for manual fill
   - `Rationale` = first 100 chars of surrounding context if available, else "—"
   - `Reversal Cost` = "—" — flag for manual fill
   - `Validation Date` = meeting date + 60 days (default)
   - `Linked Artefacts` = `[loom_url](loom_url)`

If `System/Decision_Log.md` doesn't exist, skip with a note.

Count proposed decisions and include in the batch report.

### Step 6: Batch Report

After completing each batch, output a summary table:

```
Processed 10 transcripts:
✓ 2025_09_15-Weekly_Sync — 8 key points extracted (12m)
✓ 2025_09_22-Meeting_Title — 11 key points extracted (67m)
...

Remaining: {N} transcripts still need processing.
Run /process-loom-backlog again to continue.
```

For `/process-loom-backlog all`, continue without pausing until all are done, then show a final report:

```
All done. Processed {N} transcripts.
Vault size before: ~4.1MB / after: ~{X}KB
```

---

## Quality Standards

- **Never truncate meaning** — if a decision is nuanced, capture the nuance
- **Preserve specifics** — numbers, dates, names, product names, Jira IDs referenced in the transcript should appear in the summary if relevant
- **Don't invent** — if the transcript is unclear or inaudible, note it rather than guessing
- **Skip noise** — filler words, repetition, tangents, and "uh/uhm" are already filtered; don't include them
- **Wikilinks** — if a person mentioned has a page in `07-Areas/People/`, use `[[Firstname_Lastname]]` format

---

## Edge Cases

- **File too short** (< 200 chars after frontmatter): skip with note "too short to summarise"
- **Already processed** (no `## Full Transcript` or `## Raw Transcript`): skip silently
- **Transcript is mostly silence/inaudible**: write a 1-sentence summary noting this and preserve the URL
- **Duplicate files**: process normally — deduplication is out of scope
