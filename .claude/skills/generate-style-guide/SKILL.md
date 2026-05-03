---
name: generate-style-guide
description: Generate your personal voice and tone section of the style guide by analysing your own writing in Confluence, Slack, and Outlook via Glean. Populates Part 2 of 06-Areas/Style_Guide.md. Requires the Glean MCP.
user-invocable: true
---

# Generate Style Guide

Analyse your actual writing to build a personalised voice and tone guide. Uses Glean to search your Confluence pages, Slack messages, and Outlook emails, then generates Part 2 of `06-Areas/Style_Guide.md`.

## Usage

```
/generate-style-guide
```

## Prerequisites

- Glean MCP connected (see `SETUP.md`)
- At least a few months of writing in Confluence and/or Slack

## Process

### Step 1: Search Your Writing in Glean

Use the Glean MCP to run each of the following searches. Collect 10–20 examples per source.

**Confluence pages you authored:**
```
author:me type:page
```
Focus on pages you wrote in the last 12 months. Prioritise pages with substantial prose (not just tables or bullet lists).

**Slack messages you sent:**
```
from:me
```
Look across multiple channels — product, engineering, strategy, team channels. Aim for a mix of announcements, questions, and casual conversation.

**Outlook/email (if available in Glean):**
```
from:me type:email
```

### Step 2: Analyse Writing Patterns

Read through the collected examples and extract:

**Voice characteristics:**
- How formal/informal is the writing across contexts?
- What's the default sentence length?
- How are strong opinions expressed?
- How is uncertainty or WIP signalled?
- Is there a tendency towards directness or hedging?

**Tone markers:**
- Typical opening phrases in Slack DMs vs. channel posts
- How feedback or criticism is delivered
- Whether humour is used, and how
- How collaboration is invited (or not)

**Structural preferences:**
- Typical use of bullets vs. prose vs. tables
- Whether long documents use summaries upfront
- How questions are used in headings and body copy

**Characteristic phrases:**
- Recurring phrases and sentence starters
- Sign-offs and closing lines
- Any signature expressions or turns of phrase

**Emoji patterns:**
- Which emojis appear, and how often
- Whether emojis are used in formal channels

### Step 3: Generate the Voice Section

Based on the analysis, write the content for Part 2 of the style guide. Structure it as follows:

```markdown
## Part 2: Your Personal Voice

*Generated [DATE] from analysis of [N] Confluence pages, [N] Slack messages.*

### 2.1 Core Persona

[2–3 sentence description of the writing persona as it actually comes across]

### 2.2 Tone of Voice

**In Slack DMs:**
- [Observed pattern]
- [Characteristic phrase examples]

**In Confluence / Jira:**
- [Observed pattern]
- [Characteristic phrase examples]

**In cross-functional or external docs:**
- [Observed pattern]

### 2.3 Sentence Style

- [Typical length and structure]
- [Any notable patterns — e.g. "often opens with context before the ask"]

### 2.4 How Opinions Are Expressed

- [Direct? Hedged? With caveats?]
- [Example phrases]

### 2.5 How Collaboration Is Invited

- [Typical phrases for inviting input or feedback]

### 2.6 Humour and Warmth

- [Whether and how humour appears]
- [How warmth is expressed without being informal]

### 2.7 Characteristic Phrases

Phrases that recur and are distinctive to this writer:

- [Phrase 1]
- [Phrase 2]
- [Phrase 3]

### 2.8 LLM Prompt — Writing in This Style

When writing in [NAME]'s voice, ensure:

1. [Key instruction 1]
2. [Key instruction 2]
3. [Key instruction 3]
4. [Key instruction 4]
5. Channel-specific tone: Documents = [X]. Slack = [Y].
```

### Step 4: Insert into Style Guide

Insert the generated content into `06-Areas/Style_Guide.md`, replacing the placeholder below the `<!-- Generated content will be inserted below this line -->` comment.

### Step 5: Review with the User

Present the generated content and ask:
> "I've generated your style guide from [N] pieces of your writing. Does this feel accurate? Anything to adjust?"

Make any requested edits before saving.

## When to Re-run

- After a significant shift in role or responsibilities
- If Claude's writing starts feeling off-brand
- Every 6–12 months to capture how your style evolves
