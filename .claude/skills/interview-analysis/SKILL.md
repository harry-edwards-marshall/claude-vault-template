---
name: interview-analysis
description: Analyse a single customer interview transcript to extract structured JTBD items, insights, evidence clips, and follow-up questions. Supports single transcript, selection from un-analysed list, or batch processing of all un-analysed transcripts. Use when the user wants to analyse customer interviews, extract JTBD, or says "interview-analysis".
---

# Interview Analysis

Analyse customer interview transcripts to extract structured Jobs To Be Done, insights, evidence clips, and follow-up questions. Adapted from the PRDEZ methodology — extract only what is explicitly stated or strongly implied.

## How to Invoke

| Command | Behaviour |
|---------|-----------|
| `/interview-analysis` | List un-analysed transcripts, prompt user to pick one |
| `/interview-analysis <filename>` | Analyse a specific transcript |
| `/interview-analysis --batch` | Process all un-analysed transcripts sequentially |

---

## Process

### Step 1: Locate Transcript

**If filename given:**
- Find the file in `07-Resources/Research/Interviews/Customer_Interviews/`
- If not found, check if the user gave a partial name and glob for matches

**If no filename given (and not `--batch`):**
- Glob for `*.txt` and `*.vtt` files in `07-Resources/Research/Interviews/Customer_Interviews/`
- Glob for `*-Interview_analysis.md` files in `07-Resources/Research/Interviews/Interview_Analyses/`
- Compare: a transcript is "analysed" if an analysis file exists whose name matches the transcript's date-person-company prefix
- Present the un-analysed transcripts as a numbered list
- Ask the user to pick one (or say `--batch` to process all)

**If `--batch`:**
- Identify all un-analysed transcripts as above
- Process each sequentially (see Batch Mode section at the end)

### Step 2: Read Transcript and Extract Metadata

Read the full `.txt` or `.vtt` file.

**For `.vtt` files:** Strip WebVTT timestamp formatting (lines matching `HH:MM:SS.mmm --> HH:MM:SS.mmm` and the `WEBVTT` header) to get clean dialogue text.

**Extract metadata from the filename and file content:**
- **Date:** From filename prefix (format: `YYYYMMDD`)
- **Person name:** From filename (between date and company)
- **Company name:** From filename (between person name and `interview_transcript`)
- **If filename lacks sufficient metadata** (e.g. missing name or company), read the first ~30 lines of the file to extract participants, date, company, and topic from the header

**From file content, identify:**
- Participants and their roles
- Duration (if mentioned)
- Platform (if mentioned — e.g. Teams, Zoom)
- Who is the interviewer vs interviewee (you and your colleagues are interviewers)

### Step 3: Analyse Transcript

Analyse the transcript directly. Follow this core instruction:

> **Extract only what is explicitly stated or strongly implied. Do not infer items that lack direct evidence in the transcript. Every JTBD item and insight must trace back to a specific quote or passage.**

#### 3a: Summary Sections

Write the following summary sections based on transcript content:

- **Context:** Brief description of the interviewee, their role, and what they use your product for. Include relevant details about their setup, team, and market context if mentioned.
- **Key Pain Points:** Bulleted list of frustrations, problems, or unmet needs expressed. Each should be specific and traceable.
- **Current Workflow & Tools:** How they currently handle the problem domain. What tools they use alongside or instead of yours. Manual processes, spreadsheets, other tools mentioned.
- **Metrics & Definitions Mentioned:** Any KPIs, metrics, or definitions they reference (ADR, RevPAR, occupancy, pick-up, etc.) and how they define or use them.
- **Feature Requests & Desired Outcomes:** Specific features or capabilities they asked for or described wanting.
- **Competitive Mentions:** Any other RMS tools, PMS systems, channel managers, or competitors mentioned by name. Include context of why they were mentioned.
- **Constraints & Trade-offs:** Limitations they face — budget, staffing, technical, market conditions, brand constraints.
- **Sentiment & Satisfaction:** Overall satisfaction with your product. What they love, what frustrates them, likelihood to continue/recommend.

#### 3b: Jobs To Be Done (max 8 per call)

For each JTBD item, extract:
- **Title:** Short descriptive name
- **When:** The situation or trigger
- **I want to:** The motivation or action
- **So I can:** The desired outcome
- **Evidence:** Verbatim quote from the transcript (in quotation marks)
- **Confidence:** High (explicitly stated), Medium (strongly implied from context), or Low (loosely implied)
- **Applies to:** Personas or roles this applies to (e.g. Revenue Manager, GM, Front Desk)

**JTBD quality rules:**
- Each JTBD must have a direct evidence quote
- Prefer fewer high-confidence items over many low-confidence ones
- Focus on jobs related to revenue management, pricing, operations, and reporting
- Maximum 8 items — prioritise by strength of evidence

#### 3c: Insights (max 10 per call)

For each insight, extract:
- **Title:** Short descriptive name
- **Insight:** One sentence capturing the finding
- **Evidence:** Verbatim quote from the transcript
- **Confidence:** High / Medium / Low (same criteria as JTBD)
- **Theme:** One of: `Finance & Invoicing` | `Revenue & Pricing` | `Operations` | `Reporting & Self-serve` | `Data Quality & Definitions` | `Integrations & Data Sources` | `Uncategorised`
- **Applies to:** Personas or roles
- **Implication:** What this means for the product (one sentence)

**Insight quality rules:**
- Each insight must have a direct evidence quote
- An insight is a finding, not a feature request — it reveals how users think, what they value, or where they struggle
- Maximum 10 items — prioritise by product relevance

#### 3d: Evidence Clips

Select the top 10-15 most product-relevant direct quotes from the transcript. Each clip should be:
- A verbatim quote (in quotation marks)
- Attributed to the speaker
- Accompanied by a one-line context note

Prioritise quotes that reveal pain points, workarounds, decision-making processes, or unmet needs.

#### 3e: Follow-up Questions

Generate 5-8 recommended questions for the next conversation with this person. Questions should:
- Dig deeper into high-value JTBD items or insights
- Clarify areas where confidence was Medium or Low
- Explore topics that were touched on but not fully discussed
- Be specific to this person's context (not generic)

### Step 4: Write Analysis File

Save to: `07-Resources/Research/Interviews/Interview_Analyses/YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_analysis.md`

Use this exact structure:

```markdown
# Interview Analysis: [Person] — [Company]

**Date:** YYYY-MM-DD
**Interviewee:** [Name] ([Role])
**Company:** [Company] ([Property count] properties)
**Interviewer(s):** [Names]
**Duration:** [Duration]
**Source:** [[07-Resources/Research/Interviews/Customer_Interviews/original_filename]]

---

## Summary

### Context
[Brief description]

### Key Pain Points
- [Pain point 1]
- [Pain point 2]

### Current Workflow & Tools
[Description]

### Metrics & Definitions Mentioned
- [Metric/definition and how they use it]

### Feature Requests & Desired Outcomes
- [Request 1]
- [Request 2]

### Competitive Mentions
- [Competitor/tool and context]

### Constraints & Trade-offs
- [Constraint 1]

### Sentiment & Satisfaction
[Overall assessment]

---

## Jobs To Be Done

### JTBD-001: [Title]
- **When:** [situation/trigger]
- **I want to:** [motivation/action]
- **So I can:** [desired outcome]
- **Evidence:** "[verbatim quote]"
- **Confidence:** High / Medium / Low
- **Applies to:** [personas/roles]

### JTBD-002: [Title]
[Same structure — up to JTBD-008]

---

## Insights

### INS-001: [Title]
- **Insight:** [one sentence]
- **Evidence:** "[verbatim quote]"
- **Confidence:** High / Medium / Low
- **Theme:** [Theme category]
- **Applies to:** [personas/roles]
- **Implication:** [product implication]

### INS-002: [Title]
[Same structure — up to INS-010]

---

## Evidence Clips

1. "[Quote]" — *[Speaker]* | [Context note]
2. "[Quote]" — *[Speaker]* | [Context note]
[Up to 15 clips]

---

## Follow-up Questions

1. [Question]
2. [Question]
[5-8 questions]
```

### Step 5: Update Person Page

Check if `06-Areas/People/External/Firstname_Lastname.md` exists.

**If it exists:**
- Read the file
- Look for a `## Research Context` section
- If the section exists, update it with the new analysis data (append if there are multiple interviews)
- If the section does not exist, add it before the last section of the file

**If it does not exist:**
- Create the person page at `06-Areas/People/External/Firstname_Lastname.md` following External conventions:

```markdown
# [Firstname] [Lastname]

**Role:** [Role if known]
**Company:** [Company]
**Relationship:** Customer — interviewed for product research

## Key Topics
- Product usage and workflow
- [Other topics from interview]

## Research Context

**Interviews:** 1
**Latest:** YYYY-MM-DD
**Analysis:** [[07-Resources/Research/Interviews/Interview_Analyses/YYYY_MM_DD-Firstname_Lastname-Company_Name-Interview_analysis]]

### Top JTBD
- [Top 2-3 JTBD items from analysis, one line each]

### Key Insights
- [Top 2-3 insights from analysis, one line each]

## Meeting History
- [[07-Resources/Research/Interviews/Customer_Interviews/original_transcript_filename]]

## Action Items
-

## Notes
-
```

**Multiple interviews:** If the person already has a Research Context section from a prior analysis, update the interview count, latest date, add a wikilink to the new analysis, and append any new top JTBD/insights that weren't captured before.

### Step 6: Confirm and Offer Next Steps

Output a summary to the user:

```
Analysis complete for [Person] — [Company] (YYYY-MM-DD)

- [N] JTBD items extracted
- [N] insights extracted
- [N] evidence clips captured
- [N] follow-up questions generated
- Person page: [created / updated] at 06-Areas/People/External/Firstname_Lastname.md

Next steps:
- Analyse another transcript → tell me which one
- Process all remaining → `/interview-analysis --batch`
- Generate cross-customer synthesis → `/jtbd-synthesis`
```

---

## Batch Mode

When invoked with `--batch`:

1. Identify all un-analysed transcripts (same logic as Step 1)
2. Show the list and total count: "Found N un-analysed transcripts. Processing..."
3. For each transcript, run Steps 2-5
4. After each, show brief progress: `[N/M] Completed: [Person] — [Company] ([X] JTBD, [Y] insights)`
5. After all are complete, show final summary:
   ```
   Batch analysis complete: [M] transcripts processed

   Total extractions:
   - [N] JTBD items
   - [N] insights
   - [N] evidence clips
   - [N] person pages created/updated

   Ready to synthesise? → `/jtbd-synthesis`
   ```

---

## Key File Paths

| Purpose | Path |
|---------|------|
| Raw transcripts | `07-Resources/Research/Interviews/Customer_Interviews/` |
| Analysis output | `07-Resources/Research/Interviews/Interview_Analyses/` |
| Interview index | `07-Resources/Research/Interviews/INTERVIEW_INDEX.md` |
| JTBD quick reference | `07-Resources/Research/Interviews/JTBD_REFERENCE.md` |
| JTBD Synthesis | `07-Resources/Research/Interviews/JTBD_Synthesis.md` |
| Person pages | `06-Areas/People/External/` |
| Previous manual summary | `07-Resources/Research/Interviews/Customer_Interview_Analysis_-_Key_Themes_Summary.md` |

## Final Step — Update INTERVIEW_INDEX.md

After writing the analysis file, append one row to `INTERVIEW_INDEX.md`:

```
| YYYY-MM-DD | Firstname Lastname | Company | Role / Property Type | JTBD-001 title; JTBD-002 title | [[Interview_Analyses/filename_without_extension]] |
```

This keeps the index current so future research sessions can find relevant customers without reading all individual analysis files.

---

## Edge Cases

- **Very short transcript (<500 words):** Analyse what's there; note in the analysis that the transcript is short and findings may be limited.
- **Non-English transcript:** Analyse in the original language; write the analysis file in English. Note the original language.
- **Multiple interviewees in one call:** Extract JTBD and insights from all interviewees. Note which person said what in the evidence quotes. Create/update person pages for each interviewee.
- **Transcript with no clear RMS content:** Still analyse — the interviewee may discuss adjacent topics that are valuable. Note if your product was not a primary topic.
- **Filename doesn't match convention:** Parse what you can from the filename; fall back to reading the file header for metadata.
