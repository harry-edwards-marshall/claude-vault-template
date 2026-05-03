# Setup Guide

Get Claude OS running in under 30 minutes.

---

## Prerequisites

- [Claude Code](https://claude.ai/code) installed (desktop app, CLI, or VS Code extension)
- Git (to clone and version your vault)
- Node.js 18+ (for hooks)
- Python 3.11+ (for internal MCP servers, optional)
- Atlassian account, optional (for Jira + Confluence integration)

---

## Step 1: Clone and Open

```bash
git clone <this-repo-url> my-vault
cd my-vault
```

Open the `my-vault` folder in Claude Code.

---

## Step 2: Fill in Your Identity

Edit `CLAUDE.md` and replace all `{{placeholder}}` values:

```
{{YOUR_NAME}}          → e.g. Jane Smith
{{YOUR_COMPANY}}       → e.g. Acme Corp
{{YOUR_ROLE}}          → e.g. Senior Product Manager
{{YOUR_TEAM}}          → e.g. Product
{{YOUR_MANAGER_NAME}}  → e.g. Alex Johnson
{{THEIR_ROLE}}         → e.g. VP of Product
```

---

## Step 3: Configure Your Profile

Edit `System/user-profile.yaml`:

```yaml
name: Jane Smith
role: Senior Product Manager
team: Product
career_level: senior        # junior / mid / senior / staff / principal
communication:
  directness: very_direct   # direct / balanced / diplomatic
  detail_level: balanced    # high / balanced / concise
  tone: strategic           # strategic / tactical / collaborative
```

---

## Step 4: Define Your Strategic Pillars

Edit `System/pillars.yaml` — these are the 3–5 themes your work maps to. Claude uses them in daily plans, project health checks, and weekly reviews.

```yaml
pillars:
  - id: ship_product
    name: "Ship the Product"
    description: "Get v1 to market on time"

  - id: customer_trust
    name: "Customer Trust"
    description: "Build quality, reliability, and strong support"
```

---

## Step 5: Set Your Quarterly Goals

Edit `01-Quarter_Goals/Quarter_Goals.md` — set 3–5 goals for the current quarter. Or run `/quarter-plan` and let Claude guide you through it.

---

## Step 6: Connect Your MCPs

Edit `.mcp.json` to connect external services. Below are example configurations for common services.

### Atlassian (Jira + Confluence)

```json
"atlassian": {
  "command": "npx",
  "args": ["-y", "@anthropic-ai/mcp-atlassian"],
  "env": {
    "ATLASSIAN_URL": "https://{{YOUR_DOMAIN}}.atlassian.net",
    "ATLASSIAN_EMAIL": "yourname@yourcompany.com",
    "ATLASSIAN_API_TOKEN": "YOUR_TOKEN_HERE"
  }
}
```

Get your API token at: `https://id.atlassian.com/manage-profile/security/api-tokens`

### Glean

```json
"glean": {
  "command": "npx",
  "args": ["-y", "@anthropic-ai/mcp-glean"],
  "env": {
    "GLEAN_API_TOKEN": "YOUR_TOKEN_HERE",
    "GLEAN_SUBDOMAIN": "{{YOUR_SUBDOMAIN}}"
  }
}
```

Get your Glean token from your Glean admin or `https://app.glean.com/admin/apikeys`.

### GitHub (for engineers)

```json
"github": {
  "command": "npx",
  "args": ["-y", "@anthropic-ai/mcp-github"],
  "env": {
    "GITHUB_TOKEN": "YOUR_TOKEN_HERE"
  }
}
```

### Slack (optional)

```json
"slack": {
  "command": "npx",
  "args": ["-y", "@anthropic-ai/mcp-slack"],
  "env": {
    "SLACK_BOT_TOKEN": "YOUR_TOKEN_HERE",
    "SLACK_TEAM_ID": "YOUR_TEAM_ID"
  }
}
```

---

## Step 7: Set Up Internal MCP Servers (Optional)

The `core/mcp/` directory contains lightweight Python servers for work tracking and Loom library access. These power the `/daily-plan`, `/week-plan`, and `/process-loom-backlog` workflows.

```bash
cd core/mcp
pip install -r requirements.txt
```

Then configure them in `.mcp.json`:

```json
"work-mcp": {
  "command": "python3",
  "args": ["core/mcp/work_server.py"],
  "env": {
    "VAULT_PATH": "."
  }
}
```

---

## Step 8: Generate Your Style Guide

Your writing style guide lives at `07-Areas/Style_Guide.md`. It has two parts:

1. **Org standards** — Jira/Confluence link formatting, doc structure, writing style
2. **Your personal voice** — generated from your own writing via Glean

To generate your personal voice section, run:

```
/generate-style-guide
```

This uses Glean to search your recent Confluence pages and Slack messages, analyses your writing patterns, and populates the voice/tone section of `07-Areas/Style_Guide.md`.

> You'll need the Glean MCP connected (Step 6) before running this.

---

## Step 9: Verify Everything Works

In Claude Code, run:

```
/health-check
```

This audits your MCPs, hooks, skills, and vault structure. Fix any red items before continuing.

---

## Step 10: Write Your First Plans

```
/quarter-plan   → Set your quarterly goals
/week-plan      → Set this week's priorities
/daily-plan     → Generate today's plan
```

---

## Customising Further

### Activate Role-Specific Skills

Role-specific skills live in `.claude/skills/_available/`. To activate one, move it into `.claude/skills/`:

```bash
# Example: activate the sales skills
mv .claude/skills/_available/sales/ .claude/skills/
```

Available role packs: `sales`, `engineering`, `design`, `finance`, `leadership`, `marketing`, `operations`, `product`, `customer-success`

### Create Custom Skills

Run `/create-skill` and Claude will walk you through building a new skill for your specific workflow.

### Add Person Pages

Person pages live in `07-Areas/People/Internal/` (colleagues) or `07-Areas/People/External/` (customers, partners). See `07-Areas/People/README.md` for the template and conventions.

---

## Troubleshooting

**MCP won't connect:** Check your API tokens in `.mcp.json`. Run `/health-check` for diagnostics.

**Glean not connecting:** Confirm your subdomain is correct and your API token has search scope.

**Hooks not firing:** Hooks only work in Claude Code desktop/CLI, not in Cursor or the web app.

**Skills not appearing:** Make sure the skill folder is directly in `.claude/skills/` (not in `_available/`), and that `SKILL.md` has the correct `name:` field in its frontmatter.
