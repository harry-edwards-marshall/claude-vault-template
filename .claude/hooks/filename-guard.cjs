#!/usr/bin/env node
/**
 * PreToolUse hook: Enforce CLAUDE.md filename conventions on Write.
 *
 * Guarded directories: 00-Inbox, 04-Daily_Priorities, 06-Projects, 07-Areas, 08-Resources
 *
 * Rules enforced:
 * 1. No spaces in filename          → deny + suggest fix
 * 2. Date formatted as YYYY-MM-DD   → deny + suggest YYYY_MM_DD
 *
 * Skips:
 * - Non-.md files
 * - Jira ticket files (e.g. PROJ-123-Summary.md)
 * - Files outside guarded directories
 * - System/, .claude/, core/, 09-Archives/
 */
const fs = require('fs');
const path = require('path');

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf-8'));
} catch (e) {
  process.exit(0);
}

const filePath = input.tool_input?.file_path || '';
if (!filePath || !filePath.endsWith('.md')) process.exit(0);

const VAULT = process.env.CLAUDE_PROJECT_DIR || process.cwd();

// ── scope check ───────────────────────────────────────────────────────────────

const GUARDED = ['00-Inbox', '04-Daily_Priorities', '06-Projects', '07-Areas', '08-Resources'];
const EXEMPT  = ['System', '.claude', 'core', '09-Archives'];

const rel = path.relative(VAULT, filePath);
const parts = rel.split(path.sep);

// Must be inside a guarded top-level directory
if (!GUARDED.some(d => parts[0] === d)) process.exit(0);

// Must not be inside an exempt directory anywhere in the path
if (EXEMPT.some(d => parts.includes(d))) process.exit(0);

// ── filename checks ───────────────────────────────────────────────────────────

const filename = path.basename(filePath);

// Skip Jira ticket files: PREFIX-NUMBER-... (e.g. PROJ-123-Summary.md, FEAT-456-Title.md)
if (/^[A-Z]{2,5}-\d+/.test(filename)) process.exit(0);

const violations = [];
let suggestion = filename;

// Rule 1: spaces
if (filename.includes(' ')) {
  const fixed = suggestion.replace(/ - /g, '-').replace(/ /g, '_');
  violations.push(`Spaces in filename. Suggested fix: \`${fixed}\``);
  suggestion = fixed;
}

// Rule 2: date with hyphens (YYYY-MM-DD) — should be underscores (YYYY_MM_DD)
// Match at start or after a segment separator
if (/(?:^|[-_])(\d{4})-(\d{2})-(\d{2})(?:[-_.]|$)/.test(suggestion)) {
  const fixed = suggestion.replace(
    /(^|[-_])(\d{4})-(\d{2})-(\d{2})([-_.]|$)/g,
    (_, pre, y, m, d, post) => `${pre}${y}_${m}_${d}${post}`
  );
  violations.push(`Date uses hyphens (\`YYYY-MM-DD\`). Vault convention is underscores: \`YYYY_MM_DD\`. Suggested fix: \`${fixed}\``);
  suggestion = fixed;
}

if (violations.length === 0) process.exit(0);

// ── deny with explanation ─────────────────────────────────────────────────────

const reason = [
  `Filename convention violation in \`${rel}\`:`,
  ...violations.map(v => `  • ${v}`),
  '',
  'See CLAUDE.md § File Conventions for the full naming rules.',
].join('\n');

const output = {
  hookSpecificOutput: {
    hookEventName: 'PreToolUse',
    permissionDecision: 'deny',
    permissionDecisionReason: reason,
  },
};

console.log(JSON.stringify(output));
process.exit(0);
