---
name: jtbd-synthesis
description: Aggregate all interview analysis files into a cross-customer JTBD synthesis with ranked jobs, insights, themes, contradictions, and evidence gaps. Regenerates the full synthesis from all available analyses. Use when the user wants to synthesise interview findings, rank JTBD across customers, or says "jtbd-synthesis".
---

# JTBD Synthesis

Aggregate all per-interview analysis files into a single cross-customer synthesis. Ranks JTBD items and insights by frequency, clusters themes, detects contradictions, and identifies evidence gaps.

## How to Invoke

| Command | Behaviour |
|---------|-----------|
| `/jtbd-synthesis` | Regenerate full cross-customer synthesis from all analysis files |

---

## Process

### Step 1: Gather All Analysis Files

- Glob for `*-Interview_analysis.md` in `07-Resources/Research/Interviews/Interview_Analyses/`
- Read each file and extract:
  - Metadata: date, interviewee name, role, company, property count
  - All JTBD items (ID, title, when/want/so, evidence, confidence, applies-to)
  - All insights (ID, title, insight, evidence, confidence, theme, applies-to, implication)
- If no analysis files exist, stop and tell the user: "No analysis files found. Run `/interview-analysis` first."

### Step 2: Per-Customer Aggregation

Group all extracted items by customer (person + company).

**For customers with multiple interviews:**
- De-duplicate JTBD items by semantic similarity (same core job, different wording → merge into one, keep the clearest "when/want/so" and all evidence quotes)
- When merging, upgrade confidence: if the same job appears in multiple calls, confidence is at least Medium; if it appears with High confidence in any call, keep High
- Track frequency: how many separate calls mention this job
- Merge insights similarly: same finding across calls → one insight with multiple evidence quotes
- Note evolution: if a customer's stance changed across calls (e.g. satisfied in call 1, frustrated in call 2), flag this

### Step 3: Cross-Customer Synthesis

#### 3a: JTBD Ranking

Rank all unique JTBD items across all customers using this deterministic method:

1. **Primary sort:** Customer count (how many distinct customers expressed this job) — descending
2. **Secondary sort:** Call count (total calls where this job appeared) — descending
3. **Tertiary sort:** Average confidence score (High=3, Medium=2, Low=1) — descending

For each ranked JTBD item, record:
- Rank
- Canonical title (clearest articulation from any customer)
- Canonical when/want/so (clearest articulation)
- Customer count and list of customers
- Call count
- Average confidence
- Representative evidence quotes (best 2-3 across customers)
- Applicable personas/roles

#### 3b: Insight Ranking

Same ranking method as JTBD:
1. Customer count — descending
2. Call count — descending
3. Average confidence — descending

For each ranked insight, record:
- Rank
- Canonical title and one-sentence insight
- Theme category
- Customer count and list
- Call count
- Average confidence
- Representative evidence quotes (best 2-3)
- Product implication (synthesised across customers)

#### 3c: Theme Clustering

Group all JTBD items and insights into the 6 theme categories (plus Uncategorised):
- Finance & Invoicing
- Revenue & Pricing
- Operations
- Reporting & Self-serve
- Data Quality & Definitions
- Integrations & Data Sources

For each theme:
- Count of JTBD items and insights
- List of customers who mentioned items in this theme
- Top 3 items by customer count
- Brief narrative: what this theme tells us overall

#### 3d: Contradiction Detection

Scan for cases where customers express opposing needs or views. A contradiction is:
- Two or more customers with conflicting JTBD items (e.g. "I want full automation" vs "I want manual control")
- Or the same customer expressing conflicting views across calls

For each contradiction:
- Description of the tension
- Side A: customers, evidence quotes
- Side B: customers, evidence quotes
- Product implication: how to handle the tension

#### 3e: Evidence Gap Analysis

Identify areas that warrant more research:
- **High frequency, low confidence:** Themes or JTBD items mentioned by many customers but with mostly Medium/Low confidence — need deeper probing
- **Single-customer themes:** JTBD items or insights that only one customer mentioned but with High confidence — could be an outlier or an underexplored area
- **Missing perspectives:** Identify persona types or property types that are underrepresented in the interviews (e.g. if all interviewees are GMs but no Revenue Managers, flag this)
- **Themes with no JTBD:** If a theme has insights but no JTBD items, it may need more structured exploration

### Step 4: Write Synthesis

Save to: `07-Resources/Research/Interviews/JTBD_Synthesis.md`

Use this structure:

```markdown
# JTBD Synthesis — Cross-Customer Analysis

**Generated:** YYYY-MM-DD
**Interviews analysed:** [N] interviews across [M] customers
**Analysis files:** [[07-Resources/Research/Interviews/Interview_Analyses/]]

---

## Top Jobs To Be Done

| Rank | Job | Customers | Calls | Confidence | Key Personas |
|-----:|-----|----------:|------:|:----------:|--------------|
| 1 | [Title] | [N] | [N] | High/Med/Low | [Roles] |
| 2 | [Title] | [N] | [N] | High/Med/Low | [Roles] |
| ... | ... | ... | ... | ... | ... |

### JTBD-01: [Title]
- **When:** [canonical situation]
- **I want to:** [canonical motivation]
- **So I can:** [canonical outcome]
- **Customers ([N]):** [Customer 1 (Company)], [Customer 2 (Company)], ...
- **Confidence:** [Average]
- **Evidence:**
  - "[Quote 1]" — *[Person], [Company]*
  - "[Quote 2]" — *[Person], [Company]*

### JTBD-02: [Title]
[Same structure for each ranked JTBD item]

---

## Top Insights

| Rank | Insight | Theme | Customers | Calls | Confidence |
|-----:|---------|-------|----------:|------:|:----------:|
| 1 | [One-line] | [Theme] | [N] | [N] | High/Med/Low |
| 2 | [One-line] | [Theme] | [N] | [N] | High/Med/Low |
| ... | ... | ... | ... | ... | ... |

### INS-01: [Title]
- **Insight:** [One sentence]
- **Theme:** [Category]
- **Customers ([N]):** [List]
- **Confidence:** [Average]
- **Evidence:**
  - "[Quote 1]" — *[Person], [Company]*
  - "[Quote 2]" — *[Person], [Company]*
- **Product implication:** [Synthesised implication]

### INS-02: [Title]
[Same structure for each ranked insight]

---

## Macro Themes

### [Theme Name] ([N] JTBD, [N] insights, [N] customers)

[Brief narrative — what this theme tells us overall]

**Top items:**
- [JTBD/Insight title] — [N] customers
- [JTBD/Insight title] — [N] customers
- [JTBD/Insight title] — [N] customers

[Repeat for each theme with content]

---

## Contradictions

### [Contradiction Title]

**Tension:** [Description]

**Side A:** [Position]
- Customers: [List]
- Evidence: "[Quote]" — *[Person], [Company]*

**Side B:** [Position]
- Customers: [List]
- Evidence: "[Quote]" — *[Person], [Company]*

**Product implication:** [How to handle]

[Repeat for each contradiction]

---

## Evidence Gaps

### High Frequency, Low Confidence
- [Theme/item] — mentioned by [N] customers but average confidence is Low. Recommended: [specific follow-up approach]

### Single-Customer Items Worth Exploring
- [Item] — only mentioned by [Person] ([Company]) but with High confidence. May indicate [hypothesis].

### Missing Perspectives
- [Persona type or property type] underrepresented — [N] of [M] interviewees are [type]. Consider targeting [missing type] for future interviews.

### Themes Without JTBD
- [Theme] has [N] insights but no structured JTBD items. Consider dedicated exploration.

---

## Customer Coverage

| Customer | Company | Properties | Role | Interviews | Date(s) |
|----------|---------|:----------:|------|:----------:|---------|
| [Name] | [Company] | [N] | [Role] | [N] | [Dates] |
| ... | ... | ... | ... | ... | ... |

---

## Methodology

- **JTBD ranking:** Primary = customer count, secondary = call count, tertiary = avg confidence (High=3, Med=2, Low=1)
- **Insight ranking:** Same as JTBD
- **De-duplication:** Semantically similar items across customers merged; highest confidence retained; all evidence preserved
- **Themes:** 6 categories (Finance & Invoicing, Revenue & Pricing, Operations, Reporting & Self-serve, Data Quality & Definitions, Integrations & Data Sources) + Uncategorised
- **Contradictions:** Flagged when 2+ customers express opposing needs with direct evidence
- **Evidence gaps:** Identified by frequency-confidence mismatches and coverage analysis
```

**After writing the synthesis, check if the previous manual summary exists:**
- Look for `07-Resources/Research/Interviews/Customer_Interview_Analysis_-_Key_Themes_Summary.md`
- If it exists, add a note at the very top of that file:

```markdown
> **Note:** This manual summary has been superseded by the structured JTBD synthesis at [[07-Resources/Research/Interviews/JTBD_Synthesis]]. The synthesis covers all interviews with ranked, evidence-backed JTBD items and insights.

```

### Step 5: Summary to User

Output a conversational summary:

```
JTBD Synthesis complete — [N] interviews, [M] customers

**Top 5 Jobs To Be Done:**
1. [Title] — [N] customers
2. [Title] — [N] customers
3. [Title] — [N] customers
4. [Title] — [N] customers
5. [Title] — [N] customers

**Strongest themes:** [Theme 1] ([N] customers), [Theme 2] ([N] customers)

**Notable contradictions:** [Brief description of key contradiction(s)]

**Evidence gaps:** [Key gap(s) to address in future research]

**Comparison to previous synthesis:** [If a prior JTBD_Synthesis.md existed, note key changes — new top items, items that moved up/down, new contradictions. If no prior synthesis, note this is the first run.]

Saved to: 07-Resources/Research/Interviews/JTBD_Synthesis.md
```

---

## Key File Paths

| Purpose | Path |
|---------|------|
| Analysis files (input) | `07-Resources/Research/Interviews/Interview_Analyses/` |
| Synthesis output | `07-Resources/Research/Interviews/JTBD_Synthesis.md` |
| JTBD quick reference | `07-Resources/Research/Interviews/JTBD_REFERENCE.md` — compact 50-job table, update after synthesis |
| Interview index | `07-Resources/Research/Interviews/INTERVIEW_INDEX.md` — customer list, check before loading all analyses |
| Previous manual summary | `07-Resources/Research/Interviews/Customer_Interview_Analysis_-_Key_Themes_Summary.md` |
| Person pages | `06-Areas/People/External/` |

## Final Step — Update JTBD_REFERENCE.md

After writing `JTBD_Synthesis.md`, update `JTBD_REFERENCE.md` to reflect the new ranked job list:

- Update the header count (customers, interviews, date)
- Add/remove/reorder rows to match the new Top N ranked jobs from the synthesis
- Keep the same `J-XXX` format; assign new IDs for any new jobs added

This keeps the compact reference card in sync so future sessions can look up job IDs without loading the full 1,000-line synthesis.

---

## Edge Cases

- **Only 1 analysis file:** Still produce a synthesis, but note that cross-customer patterns cannot be established with a single interview. Skip contradictions and evidence gaps sections.
- **All items in one theme:** Flag the theme concentration and recommend broadening interview questions to cover other themes.
- **No JTBD items extracted across all analyses:** Flag this as a data quality issue — the transcripts may not contain enough product-relevant content, or the analysis prompts need adjustment.
- **Previous synthesis exists:** Overwrite it entirely (the synthesis is regenerated from scratch each time). Note changes in the summary to user.
