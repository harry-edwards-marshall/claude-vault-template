---
name: support-analysis
description: Analyse Jira support tickets for a calendar month to surface patterns, top pain points, and product insights. Defaults to previous month. Use when you want to understand what's driving support volume and what product changes would have the highest impact.
user-invocable: true
---

# Support Analysis

Pull support tickets from Jira, cluster by theme, and surface actionable product insights.

## Usage

```
/support-analysis
/support-analysis 2026-03
/support-analysis --project SUPPORT
```

- No argument: analyses previous calendar month
- With month: analyses that specific month (YYYY-MM)
- `--project`: override the default Jira project key

## Configuration

Before first use, set your Jira project key for support tickets. By default, this skill looks for tickets in a project with type "Support" or "Bug". Update the project key in this file if needed.

## Process

### Step 1: Fetch Tickets

```
acli jira workitem search --jql "project = <SUPPORT_PROJECT> AND created >= '2026-03-01' AND created <= '2026-03-31'" --fields "key,summary,status,priority,labels,components" --csv
```

Adjust the JQL for your project key and date range.

### Step 2: Cluster by Theme

Group tickets into 5–8 themes by reading summaries and labels. Common themes:
- Onboarding / setup
- Performance / reliability
- Missing features
- UI / usability confusion
- Billing / account
- Integration failures
- Documentation gaps

### Step 3: Score by Impact

For each theme, estimate:
- **Volume:** number of tickets
- **Severity:** % that are high or critical priority
- **Trend:** up, flat, or down vs. prior month (if prior month data available)

### Step 4: Generate Output

```markdown
## Support Analysis — [Month Year]

**Total tickets:** N
**vs. prior month:** +N% / -N%

### Top Themes

| Theme | Tickets | % of Total | Severity | Trend |
|-------|---------|------------|----------|-------|
| ...   | ...     | ...        | ...      | ...   |

### Top 5 Tickets by Impact
[Key, summary, status, link]

### Product Insights
- [Insight 1 — what pattern suggests, what could fix it]
- [Insight 2]
- ...

### Recommended Actions
1. ...
2. ...
```

### Step 5: Save Output

Save to `06-Areas/Support/YYYY_MM-Support_Analysis.md`.

## When to Use

- Monthly, as part of your regular product rhythm
- Before quarterly planning to inform prioritisation
- When support volume spikes and you need to diagnose quickly
