---
name: domain-legal-review
description: Apply an antitrust and legal risk checklist to product PRDs, feature ideas, and pricing decisions. Use when building features that touch pricing, data sharing, competitor comparisons, or partner integrations.
user-invocable: true
---

# Domain Legal Review

Apply a legal and compliance checklist to product decisions before they ship. Focused on antitrust, data privacy, and IP risks that product teams commonly miss.

## Usage

```
/domain-legal-review
/domain-legal-review <Jira-ID or feature name>
```

- No argument: prompts for a PRD or Jira ID to review
- With argument: fetches the specified item from Jira or reads a local file

## Process

### Step 1: Gather the Content

- If a Jira ID is provided, fetch it with `acli jira workitem view --key <ID>`
- If a local file is provided, read it
- If neither, ask the user to paste the feature description

### Step 2: Apply the Checklist

Review against each category:

**Antitrust & Competition**
- [ ] Does this feature affect pricing in a way that could be seen as price-fixing or coordination?
- [ ] Does this compare competitors in a way that could be misleading or disparaging?
- [ ] Does this create lock-in or switching costs that could be characterised as anti-competitive?
- [ ] Does this involve data sharing with partners in ways that could raise collusion concerns?

**Data Privacy (GDPR / CCPA / local law)**
- [ ] Does this collect or process new personal data?
- [ ] Is there a lawful basis for any new data processing?
- [ ] Does this involve cross-border data transfer?
- [ ] Is data minimisation applied (collect only what's needed)?

**Intellectual Property**
- [ ] Does this reproduce third-party content, models, or code without a clear licence?
- [ ] Are any third-party dependencies properly licensed for commercial use?

**Contractual**
- [ ] Does this conflict with existing customer contracts or SLAs?
- [ ] Does this affect partner agreements or integrations?

### Step 3: Output Risk Summary

```markdown
## Legal Review: [Feature Name]

### Risk Level: 🟢 Low / 🟡 Medium / 🔴 High

### Findings

| Category | Risk | Notes |
|----------|------|-------|
| Antitrust | ... | ... |
| Data Privacy | ... | ... |
| IP | ... | ... |
| Contractual | ... | ... |

### Recommended Actions
- ...

### Items to Escalate to Legal
- ...
```

## When to Use

- Before writing a PRD for features involving pricing, data, or integrations
- Before presenting a roadmap item to leadership
- When a stakeholder raises a legal concern
- As a final gate before engineering starts

## Note

This skill provides a structured checklist, not legal advice. Always escalate high-risk findings to your legal team before proceeding.
