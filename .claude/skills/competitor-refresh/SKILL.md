---
name: competitor-refresh
description: Weekly competitor intelligence refresh. Researches your tracked competitors in parallel batches, updates competitor profiles, and surfaces key changes. Use when you want to keep your competitive landscape current.
user-invocable: true
---

# Competitor Refresh

Research your tracked competitors in parallel and update their profiles with the latest intelligence.

## Setup

Before first use, create your competitor list:

1. Create `06-Areas/Competitors/` directory
2. Create one file per competitor: `06-Areas/Competitors/Competitor_Name.md`
3. Use the template at the bottom of this file

## Usage

```
/competitor-refresh
/competitor-refresh --competitor <Name>
```

- No argument: refreshes all competitors in `06-Areas/Competitors/`
- With `--competitor`: refreshes a single competitor

## Process

### Step 1: Load Competitor List

Read all `.md` files in `06-Areas/Competitors/`. Extract:
- Company name
- Website URL
- Key focus areas to track

### Step 2: Research in Parallel

Spawn parallel research agents (max 3 at a time) to investigate each competitor:
- Recent product announcements (blog, changelog, press releases)
- Pricing changes
- New feature launches
- Job postings (signals investment areas)
- Customer review trends (G2, Capterra, Trustpilot)

### Step 3: Update Profiles

For each competitor, update their profile file with:
- `## Last Updated:` — today's date
- `## Recent Changes` — new section at top with this week's findings
- Archive old "Recent Changes" into `## History`

### Step 4: Generate Digest

Create `00-Inbox/YYYY_MM_DD-Competitor_Refresh.md`:

```markdown
# Competitor Refresh — [Date]

## Key Movements This Week

| Competitor | Change | Significance |
|------------|--------|-------------|
| ...        | ...    | ...         |

## Profiles Updated
- [Competitor 1](../06-Areas/Competitors/Competitor_1.md)

## Watch Items
- [Things to monitor next week]
```

## Competitor Profile Template

Create `06-Areas/Competitors/Competitor_Name.md`:

```markdown
# [Competitor Name]

**Website:** https://
**Category:** [Direct / Indirect / Emerging]
**Target market:** [Who they serve]
**Pricing model:** [e.g. per seat, usage-based, flat]

## Last Updated
[Date]

## Recent Changes
[This week's findings]

## Product Overview
[What they do, key differentiators]

## Strengths
- ...

## Weaknesses
- ...

## Key Watch Areas
- [Specific things to track, e.g. "pricing page changes", "new enterprise features"]

## History
[Archive of previous Recent Changes entries]
```

## When to Use

- Weekly, as part of your regular product rhythm
- Before a competitive demo or sales call
- When a prospect mentions a competitor
- Before quarterly planning
