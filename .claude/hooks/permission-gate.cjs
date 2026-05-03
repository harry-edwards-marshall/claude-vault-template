#!/usr/bin/env node
/**
 * PermissionRequest hook: Auto-approve known-safe operations.
 *
 * Handles both Bash tool requests and MCP tool calls. Three tiers:
 *
 *   ALLOW  — safe, auto-approve silently
 *   DENY   — hard block, never allow without user confirmation
 *   default — fall through to normal prompt (no output)
 *
 * Bash categories auto-approved:
 *   • Read-only git ops (status, log, diff, branch, show, stash list)
 *   • Safe vault git writes (add, commit, pull --rebase) — mirrors session-end pattern
 *   • node execution of vault hook scripts (.claude/hooks/*.cjs)
 *   • chmod +x on vault files
 *   • Shell read utilities (date, wc, head, tail, cat, sort, uniq, jq, tr, cut, echo, which, type)
 *
 * MCP categories auto-approved (all read operations):
 *   • Any tool whose function name starts with a read-only prefix:
 *     get_, search_, list_, read_, analyze_, check_, suggest_, fetch,
 *     loom_get, loom_list, getLoom, slack_search, outlook_email_search,
 *     utils_get, chat (Glean), atlassianUserInfo, loom_check_auth
 *
 * Hard-blocked:
 *   • git push --force / git reset --hard / git clean -f / git rebase -i
 */
const fs = require('fs');

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf-8'));
} catch (e) {
  process.exit(0);
}

const toolName = input.tool_name || '';

// ── MCP read operations ───────────────────────────────────────────────────────

if (toolName.startsWith('mcp__')) {
  // Extract the function name — everything after the last '__'
  const fnName = toolName.split('__').pop() || '';

  // Read-only function name prefixes and exact matches
  const MCP_READ = /^(get[_A-Z]|search[_A-Z]|list[_A-Z]|read[_A-Z]|analyze[_A-Z]|check[_A-Z]|suggest[_A-Z]|fetch[A-Z]|loom_get|loom_list|getLoom|slack_search|outlook_email_search|utils_get|chat$|atlassianUserInfo$|loom_check_auth$)/;

  if (MCP_READ.test(fnName)) {
    respond('allow', 'Read-only MCP operation');
    process.exit(0);
  }

  // All other MCP calls fall through to normal prompt
  process.exit(0);
}

// ── Bash operations ───────────────────────────────────────────────────────────

if (toolName !== 'Bash') process.exit(0);

const cmd = (input.tool_input?.command || '').trim();
if (!cmd) process.exit(0);

// ── deny list — checked first ─────────────────────────────────────────────────

const DENY_PATTERNS = [
  /git\s+push\s+.*--force/,
  /git\s+push\s+-f\b/,
  /git\s+reset\s+--hard/,
  /git\s+clean\s+.*-f/,
  /git\s+rebase\s+-i/,
];

for (const pattern of DENY_PATTERNS) {
  if (pattern.test(cmd)) {
    respond('deny', 'Destructive git operation — confirm with the user before proceeding.');
    process.exit(0);
  }
}

// ── allow list ────────────────────────────────────────────────────────────────

// Read-only git operations
const GIT_READ = /^git\s+(status|log|diff|branch|show|stash\s+list|remote\s+-v|rev-parse|describe|shortlog|ls-files|check-ignore)(\s|$)/;

// Safe vault git writes — matches the session-end.sh pattern
const GIT_SAFE_WRITE = /^git\s+(add|commit\s+-[mq]|pull\s+--rebase|fetch)(\s|$)/;

// node running a hook or core script within the vault
const NODE_HOOK = /^node\s+\.claude\/hooks\/[^\s;|&]+\.cjs(\s|$)/;
const NODE_CORE = /^node\s+core\/[^\s;|&]+(\s|$)/;

// chmod only +x, only on vault-relative files (no absolute paths, no parent traversal)
const CHMOD_X = /^chmod\s+\+x\s+(?!\/|\.\.)[^\s/][\S]*$/;

// Shell read utilities
const SHELL_READ = /^(date|wc|head|tail|cat|sort|uniq|jq|tr|cut|echo|which|type|stat|file|basename|dirname|realpath|pwd)(\s|$)/;

const ALLOW_RULES = [
  { pattern: GIT_READ,        reason: 'Read-only git operation' },
  { pattern: GIT_SAFE_WRITE,  reason: 'Safe vault git write' },
  { pattern: NODE_HOOK,       reason: 'Vault hook script execution' },
  { pattern: NODE_CORE,       reason: 'Vault core script execution' },
  { pattern: CHMOD_X,         reason: 'Making vault file executable' },
  { pattern: SHELL_READ,      reason: 'Read-only shell utility' },
];

for (const { pattern, reason } of ALLOW_RULES) {
  if (pattern.test(cmd)) {
    respond('allow', reason);
    process.exit(0);
  }
}

// Default: fall through — Claude Code shows its normal permission prompt
process.exit(0);

// ── helper ────────────────────────────────────────────────────────────────────

function respond(decision, reason) {
  const output = {
    hookSpecificOutput: {
      hookEventName: 'PermissionRequest',
      permissionDecision: decision,
      permissionDecisionReason: reason,
    },
  };
  console.log(JSON.stringify(output));
}
