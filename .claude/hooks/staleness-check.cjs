#!/usr/bin/env node
/**
 * PostToolUse hook: Warn when a person or company page hasn't been updated in >30 days.
 *
 * Triggered on Read tool, after the read completes.
 * Only fires for files inside:
 *   07-Areas/People/
 *   07-Areas/Companies/
 *   07-Areas/Accounts/   (legacy)
 *
 * Outputs a single warning line to Claude's context — does not block.
 */
const fs = require('fs');
const path = require('path');

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf-8'));
} catch (e) {
  process.exit(0);
}

const filePath = input.tool_input?.file_path || input.tool_input?.path || '';
if (!filePath || !filePath.endsWith('.md')) process.exit(0);

const STALE_DAYS = 30;
const PERSON_DIRS  = ['07-Areas/People/'];
const COMPANY_DIRS = ['07-Areas/Companies/', '07-Areas/Accounts/'];
const ALL_DIRS     = [...PERSON_DIRS, ...COMPANY_DIRS];

const VAULT = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const rel   = path.relative(VAULT, filePath).replace(/\\/g, '/');

if (!ALL_DIRS.some(d => rel.startsWith(d))) process.exit(0);

// ── staleness check ───────────────────────────────────────────────────────────

let stats;
try {
  stats = fs.statSync(filePath);
} catch {
  process.exit(0);
}

const ageMs   = Date.now() - stats.mtimeMs;
const ageDays = Math.floor(ageMs / (1000 * 60 * 60 * 24));

if (ageDays < STALE_DAYS) process.exit(0);

// ── derive a friendly name from the filename ──────────────────────────────────

const basename = path.basename(filePath, '.md');
const name     = basename.replace(/_/g, ' ');
const isPerson = PERSON_DIRS.some(d => rel.startsWith(d));
const kind     = isPerson ? 'person' : 'company';

// ── emit warning ──────────────────────────────────────────────────────────────

const msg = `Note: ${name}'s ${kind} page is stale (last updated ${ageDays} days ago). Update it after your next interaction.`;
process.stdout.write(msg + '\n');

process.exit(0);
