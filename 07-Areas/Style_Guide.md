# Style Guide

Claude reads this whenever it writes anything on your behalf — Slack messages, Confluence docs, Jira tickets, emails, PRDs.

This guide has two parts:
- **Part 1: Mews Writing Standards** — fixed rules that apply to everyone at Mews
- **Part 2: Your Personal Voice** — generated from your own writing; run `/generate-style-guide` to populate

---

## Part 1: Mews Writing Standards

### 1.1 Language

- **British English** throughout: `optimise`, `prioritise`, `behaviour`, `colour`, `recognise`
- Plain language over buzzwords — say what you mean
- Avoid ALL CAPS for emphasis; use bold/structure instead

### 1.2 Jira Links

Jira IDs follow `{PREFIX}-{NUMBER}` (e.g. `JRMS-123`, `FN-180`, `GEX-937`, `RMS-456`).

- Use the **Jira ID as the link text**: `[JRMS-123](https://mews.atlassian.net/browse/JRMS-123)`
- Do **not** use the full URL as link text for Jira
- Do **not** write the ticket summary after the link (it shows in previews)

| Do | Don't |
|----|-------|
| `[JRMS-123](https://mews.atlassian.net/browse/JRMS-123)` | `[https://mews.atlassian.net/browse/JRMS-123](...)` |
| `[JRMS-123](https://mews.atlassian.net/browse/JRMS-123)` | `JRMS-123` (unlinked) |

### 1.3 Confluence Links

- Use the **URL as the link text**, hyperlinked to itself
- Always use the **short link** format (`/wiki/x/...`) — not the long spaces URL
- Short links are permanent and survive space moves

| Do | Don't |
|----|-------|
| `[https://mews.atlassian.net/wiki/x/AIEJZQ](https://mews.atlassian.net/wiki/x/AIEJZQ)` | `[Page Title](https://mews.atlassian.net/wiki/x/AIEJZQ)` |
| Short: `/wiki/x/AIEJZQ` | Long: `/wiki/spaces/TEAM/pages/123456789/...` |

**How to tell Jira from Confluence apart:** Jira URLs contain `/browse/`. Confluence URLs contain `/wiki/`.

### 1.4 Document Structure

Use **numbered headings** starting from h1. Executive Summary is unnumbered.

```
# Executive Summary          ← no number
# 1. Section Title
## 1.1 Subsection
### 1.1.1 Sub-subsection
```

Do **not** start at 0. Always start from 1.

**Macro-structure for strategic/product docs:**

1. Executive Summary
2. Core Recommendation *(if applicable)*
3. New Information
4. Impact on Roadmap / Goals
5. Information Needed
6. Support Required
7. Long-term Plan / Principles

### 1.5 Formatting Rules

- **No walls of text** — break into short paragraphs, bullets, or numbered steps
- Use **tables** for multi-dimensional content: comparisons, status matrices, role mappings
- **Bold** sparingly — for the most important word or phrase in a section, not whole sentences
- Questions in document headings: use **sparingly**. Prefer declarative headings
  - Prefer: `## New Information` over `## What new information do we have?`
  - When questions are needed, flag explicitly: `Open Question:` or `Decision Needed:`
- Do **not** use em dashes (`—`) in the middle of sentences. Use commas, semicolons, brackets, or colons instead

### 1.6 Channel-Specific Tone

| Channel | Tone | Key rules |
|---------|------|-----------|
| **Slack DMs** | Warm, personal, informal | Multiple short messages over one long blob; open with a human check-in |
| **Slack channels** | Structured but accessible | Brief summary first, then bullets/options, end with a suggested next step |
| **Confluence** | Confident, declarative | Numbered headings, no self-deprecation, avoid questions, be concise |
| **Jira** | Clear and direct | Precise description, acceptance criteria, links to Confluence for detail |
| **External/semi-formal** | Professional, warm | No humour, no self-deprecation, questions rare |

---

## Part 2: Your Personal Voice

> **This section is empty until you run `/generate-style-guide`.**
>
> That skill uses Glean to search your recent Confluence pages, Slack messages, and Outlook emails, analyses your writing patterns, and generates a personalised voice/tone guide here.
>
> Run it once to populate — then review and edit the output to make sure it feels right.

<!-- Generated content will be inserted below this line -->

