#!/usr/bin/env node
/**
 * PostToolUse hook: Soft WIP cap + stale-task detection on Tasks.md / Week_Priorities.
 *
 * Triggered after Write or Edit to:
 *   05-Tasks/Tasks.md
 *   03-Week_Priorities/*.md
 *
 * Caps (warn + log, never block — co-pilot philosophy):
 *   P1 <= 3 active items
 *   P2 <= 7 active items
 *   No unchecked item flagged "overdue YYYY-MM-DD" more than 21 days past
 *
 * Breach behaviour:
 *   1. Append a dated entry to System/WIP_Breaches.md
 *   2. Emit a single visible warning to stdout (picked up by Claude Code)
 */
const fs = require('fs');
const path = require('path');

const P1_CAP = 3;
const P2_CAP = 7;
const STALE_DAYS = 21;

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf-8'));
} catch (e) {
  process.exit(0);
}

const filePath = input.tool_input?.file_path || input.tool_input?.path || '';
if (!filePath || !filePath.endsWith('.md')) process.exit(0);

const VAULT = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const rel = path.relative(VAULT, filePath).replace(/\\/g, '/');

const isTasksFile = rel === '05-Tasks/Tasks.md';
const isWeekPriorities = rel.startsWith('03-Week_Priorities/');
if (!isTasksFile && !isWeekPriorities) process.exit(0);

const tasksPath = path.join(VAULT, '05-Tasks', 'Tasks.md');
if (!fs.existsSync(tasksPath)) process.exit(0);

const content = fs.readFileSync(tasksPath, 'utf-8');
const lines = content.split('\n');

let currentPri = null;
const counts = { P0: 0, P1: 0, P2: 0, P3: 0 };
const staleItems = [];
const today = new Date();
const todayMs = today.getTime();
const DAY_MS = 1000 * 60 * 60 * 24;

for (const line of lines) {
  const priMatch = line.match(/^##\s+.*\b(P[0-3])\b/);
  if (priMatch) {
    currentPri = priMatch[1];
    continue;
  }
  if (line.startsWith('---')) currentPri = null;
  if (!currentPri) continue;

  if (!/^\s*-\s*\[\s\]/.test(line)) continue;

  counts[currentPri] += 1;

  const overdueMatch = line.match(/overdue\s+(\d{4})-(\d{2})-(\d{2})/i);
  if (overdueMatch) {
    const [, y, m, d] = overdueMatch;
    const yi = parseInt(y), mi = parseInt(m), di = parseInt(d);
    if (mi < 1 || mi > 12 || di < 1 || di > 31) continue;
    const overdueDate = new Date(yi, mi - 1, di);
    const daysSince = Math.floor((todayMs - overdueDate.getTime()) / DAY_MS);
    if (daysSince > STALE_DAYS) {
      const titleMatch = line.match(/^\s*-\s*\[\s\]\s*(.+?)(\s*—|\s*\[[A-Z]|$)/);
      const title = titleMatch ? titleMatch[1].trim() : line.replace(/^\s*-\s*\[\s\]\s*/, '').trim().slice(0, 120);
      staleItems.push({ title, daysSince, overdue: `${y}-${m}-${d}`, priority: currentPri });
    }
  }
}

const breaches = [];
if (counts.P1 > P1_CAP) breaches.push(`P1 cap exceeded (${counts.P1} active, cap ${P1_CAP})`);
if (counts.P2 > P2_CAP) breaches.push(`P2 cap exceeded (${counts.P2} active, cap ${P2_CAP})`);
if (staleItems.length > 0) breaches.push(`${staleItems.length} stale task(s) untouched >${STALE_DAYS}d`);

if (breaches.length === 0) process.exit(0);

const systemDir = path.join(VAULT, 'System');
const wipFile = path.join(systemDir, 'WIP_Breaches.md');
const todayStr = today.toISOString().slice(0, 10);

if (!fs.existsSync(systemDir)) fs.mkdirSync(systemDir, { recursive: true });
if (!fs.existsSync(wipFile)) {
  fs.writeFileSync(
    wipFile,
    [
      '# WIP Breach Log',
      '',
      'Automated log of focus-cap breaches. Written by `.claude/hooks/wip-guard.cjs`.',
      `Caps: P1 ≤ ${P1_CAP}, P2 ≤ ${P2_CAP}, no unchecked task overdue >${STALE_DAYS} days.`,
      '',
      'Use `/daily-plan` and `/week-plan` to review patterns. When a breach repeats, demote, archive, or renegotiate — do not ignore.',
      '',
      '---',
      '',
    ].join('\n'),
  );
}

const notes = `write to ${rel}`;
const tableRows = [];

if (counts.P1 > P1_CAP) {
  tableRows.push(`| ${todayStr} | P1 cap exceeded (${counts.P1} active, cap ${P1_CAP}) | P1 | cap | ${notes} |`);
}
if (counts.P2 > P2_CAP) {
  tableRows.push(`| ${todayStr} | P2 cap exceeded (${counts.P2} active, cap ${P2_CAP}) | P2 | cap | ${notes} |`);
}
for (const s of staleItems) {
  tableRows.push(`| ${todayStr} | ${s.title} | ${s.priority} | stale | ${notes} (overdue ${s.overdue}, ${s.daysSince}d) |`);
}

fs.appendFileSync(wipFile, tableRows.join('\n') + '\n');

const warning = [
  `⚠️  WIP cap breach after write to ${rel}:`,
  ...breaches.map((b) => `  • ${b}`),
  '  Logged to System/WIP_Breaches.md.',
  '  Suggestion: demote or archive before adding more.',
].join('\n');

process.stdout.write(warning + '\n');
process.exit(0);
