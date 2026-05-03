# CLI Guide

Use CLIs as an alternative or supplement to MCPs when more precise control or scripting is needed.

| CLI | When to use |
|-----|-------------|
| `acli` | **Primary tool for all Atlassian operations.** Full Jira support. Confluence read (page view by ID). Fall back to Atlassian MCP only for Confluence create, update, or CQL search. |
| `gh` | GitHub operations — PRs, issues, actions, repo management. |

## `acli` — Atlassian CLI

**Search:**
- `acli jira workitem search --jql "project = PROJ AND assignee = currentUser()"`
- `acli jira workitem search --jql "..." --fields "key,summary,assignee,status" --csv`
- `acli jira workitem search --jql "..." --paginate --json`

**View / Edit / Transition:**
- `acli jira workitem view --key "PROJ-123"`
- `acli jira workitem edit --key "PROJ-123" --summary "..."`
- `acli jira workitem transition --key "PROJ-123" --status "In Progress"`

**Create:**
- `acli jira workitem create --summary "..." --project "PROJ" --type "Story"`
- `acli jira workitem create --generate-json` (generate template for complex items first)

**Confluence — Read (acli supports this):**
- `acli confluence page view --id 123456789`
- `acli confluence page view --id 123456789 --json`
- `acli confluence space list`
- `acli confluence space view --key "SPACE"`

> **Confluence gap:** `acli` does not support page create, update, or CQL search. Use the Atlassian MCP for those operations only.

## `gh` — GitHub CLI

**PRs:**
- `gh pr list`, `gh pr view <number>`, `gh pr create --title "..." --body "..." --base main`
- `gh pr merge <number> --squash`, `gh pr review <number> --approve`

**Issues:**
- `gh issue list`, `gh issue view <number>`, `gh issue create --title "..." --body "..."`

**Actions / CI:**
- `gh run list`, `gh run view <run-id>`, `gh run watch`

**Scripting:**
- Use `--json` + `--jq` for filtering output, e.g:
  `gh pr list --json number,title,state --jq '.[] | select(.state=="OPEN")'`
