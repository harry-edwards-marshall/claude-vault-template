---
name: email-triage
description: Surface and theme aging unread emails from Outlook M365 folders. Buckets by age (3-7d amber, 7-14d overdue, 14d+ critical), groups into themes, and writes a snapshot to System/Email_Age_Tracker.md for session-start surfacing. Run on-demand whenever inbox feels neglected.
---

Surface unread emails that have aged past processing thresholds, identify the themes and core issues, and update the vault tracker so sessions can surface a nudge.

## Invocation

`/email-triage` — full interactive report + tracker update
`/email-triage --refresh` — silent tracker update only (no interactive output)

## Step 0: MCP Discovery

Before querying at scale, probe `outlook_email_search` with a minimal test call to understand what it supports. Try these shapes in order until one succeeds:

1. `{ query: "isRead:false", limit: 5 }`
2. `{ query: "*", isRead: false, limit: 5 }`
3. `{ folder: "Inbox", limit: 5 }` — note if response includes `isRead` field

Record which shape worked and what fields are returned (especially: `subject`, `receivedDateTime`, `from`, `parentFolderName` or `folder`). If the call fails with an auth error, stop immediately and say:

> M365 auth expired or MCP unavailable. Run `/health-check` to diagnose. Tracker not updated.

Do not write a partial tracker on auth failure.

## Step 1: Pull Unread Email Across Folders

Using the confirmed parameter shape from Step 0, query for unread emails received in the last 30 days. If the MCP supports per-folder queries, run one call per folder:

- `Inbox` (catch-all)
- `Jira`
- `Confluence`
- `Slack`

Limit 50 per folder. If folder filtering isn't supported, use a single `isRead: false` query with limit 200 and filter results by sender domain post-retrieval:

- `@atlassian.net` or `@jira.com` → Jira
- `confluence@` or `wiki@` → Confluence
- `@slack.com` or `no-reply@slack.com` → Slack
- Everything else → Inbox / Direct

## Step 2: Calculate Age and Apply Thresholds

For each email, compute `age_days = today − receivedDateTime`. Then classify:

| Tier | Age | Action |
|------|-----|--------|
| (fresh) | < 3d | Discard — not yet stale |
| aging | 3–6d | Surface in report, amber |
| overdue | 7–13d | Surface prominently, orange |
| critical | ≥ 14d | Surface individually with subject + sender, red |

Discard any email with `age_days < 3`.

## Step 3: Theme and Group

Group the surviving emails into themes. Priority order:

1. **Folder-based** (Jira, Confluence, Slack are inherently themed)
2. **Within Inbox/Direct**: group by sender domain, then by subject keywords:
   - Sprint / Review / Decision / Action required → sprint/decision emails
   - Digest / Weekly / Summary → digest emails
   - Named individual from leadership/team → direct escalation
   - External (partner/hotel/vendor domain) → external partner comms

Assign each group a short human label (≤ 6 words). Calculate: count, oldest age, and one or two representative subjects.

## Step 4: Write System/Email_Age_Tracker.md

Overwrite the full file with the current snapshot (this is not a log — it's a current-state view):

```
# Email Age Tracker

Populated by `/email-triage`. Surfaced at session start when overdue/critical emails exist or the snapshot is stale (> 24h old).

**Thresholds:** Aging ≥3d · Overdue ≥7d · Critical ≥14d
**Folders monitored:** Jira, Confluence, Slack, Inbox (configurable in skill)
<!-- MCP params: [record the shape that worked, e.g. query="isRead:false"] -->

---

## Snapshot

Last updated: YYYY-MM-DD HH:MM
Total aging/overdue/critical: X aging · Y overdue · Z critical

## Active

| Folder | Subject | Sender | Received | Age (days) | Tier | Theme |
|--------|---------|--------|----------|------------|------|-------|
| Jira | PROJ-412 Sprint 3 feedback needed | jira@atlassian.net | 2026-04-10 | 16 | critical | Jira ticket needing response |

## Themes

| Theme | Count | Oldest (days) | Example subjects |
|-------|-------|---------------|-----------------|
| Jira tickets needing response | 3 | 22 | PROJ-412, PROJ-399 |
```

Sort the Active table by `Age (days)` descending (oldest first). Truncate subjects to 60 characters to keep the table readable. Ensure `Received` is `YYYY-MM-DD` format (session-start.sh parses this column).

If zero emails cleared the 3-day threshold: write the tracker with an empty Active table and note "No aging emails detected" in the Snapshot section. This is a valid clean-state snapshot and will suppress the session-start nudge.

## Step 5: Output Triage Report (unless --refresh)

```
📬 Email Age Report — YYYY-MM-DD

Summary: N unread emails | Y aging (3-6d) | O overdue (7-13d) | R critical (14d+)

🔴 Critical (14d+) — needs action
• [Subject] from [Sender] — X days (Folder)
• ...

🟠 Overdue (7-13d)
• Theme: Jira sprint decisions — N emails (oldest Xd)
• Theme: Confluence review requests — N emails (oldest Xd)

🟡 Needs Attention (3-6d)
• Theme: Slack digests — N emails
• Theme: External partner comms — N emails

Recommended Actions
1. [Most urgent item — call out specifically]
2. [Second priority]
3. [Batch suggestion for the amber items]

Tracker written → System/Email_Age_Tracker.md
```

Be specific in Recommended Actions: name the sender or Jira ticket number, not just the category.

## Step 6: Update usage_log.md (silent)

Append one line to `System/usage_log.md`:

```
YYYY-MM-DD | email-triage | X critical · Y overdue · Z aging across N folders
```

## MCP Failure Handling

| Situation | Action |
|-----------|--------|
| Auth error / 401 | Stop. Message user. Do NOT write tracker. |
| Connection timeout | Stop. Message user. Do NOT write tracker. |
| Empty response (genuinely no emails) | Write tracker with empty Active table. Valid state. |
| Partial folder failure | Write tracker with available folders. Note which folders failed in the Snapshot section. |
| `isRead` field missing from response | Use all returned emails (cannot filter); note in tracker that unread filtering was unavailable. |
