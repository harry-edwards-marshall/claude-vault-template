#!/usr/bin/env node
/**
 * PreCompact Hook — Focus snapshot
 *
 * Fires before /compact (manual or auto). Writes a snapshot of current
 * working context to System/last-focus.md so Claude can re-orient quickly
 * after compaction without re-reading every file from scratch.
 *
 * Captures:
 * - Current week title
 * - Today's planned priorities (if daily plan exists)
 * - Active unchecked tasks (from Tasks.md)
 * - 6 most recently modified .md files
 */
const fs = require('fs');
const path = require('path');

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf-8'));
} catch (e) {
  process.exit(0);
}

const VAULT = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const SNAPSHOT = path.join(VAULT, 'System', 'last-focus.md');

const now = new Date();
const timestamp = now.toISOString().replace('T', ' ').slice(0, 16);
// YYYY_MM_DD to match vault filename convention
const today = [
  now.getFullYear(),
  String(now.getMonth() + 1).padStart(2, '0'),
  String(now.getDate()).padStart(2, '0'),
].join('_');

// ── helpers ──────────────────────────────────────────────────────────────────

function recentFiles(root, limit) {
  const results = [];
  const SKIP = new Set(['.git', '.claude', 'System', '09-Archives', 'core']);

  function walk(dir) {
    let entries;
    try { entries = fs.readdirSync(dir, { withFileTypes: true }); } catch { return; }
    for (const e of entries) {
      if (SKIP.has(e.name)) continue;
      const full = path.join(dir, e.name);
      if (e.isDirectory()) {
        walk(full);
      } else if (e.name.endsWith('.md')) {
        try {
          const { mtimeMs } = fs.statSync(full);
          results.push({ rel: path.relative(root, full), mtimeMs });
        } catch {}
      }
    }
  }

  walk(root);
  return results
    .sort((a, b) => b.mtimeMs - a.mtimeMs)
    .slice(0, limit)
    .map(f => f.rel);
}

function firstHeading(file) {
  try {
    for (const line of fs.readFileSync(file, 'utf-8').split('\n')) {
      if (/^# /.test(line)) return line.replace(/^# /, '').trim();
    }
  } catch {}
  return null;
}

function matchingLines(file, regex, limit) {
  try {
    return fs.readFileSync(file, 'utf-8')
      .split('\n')
      .filter(l => regex.test(l))
      .slice(0, limit)
      .map(l => l.replace(/^[-*\d.]\s*(\[ \]\s*)?/, '').replace(/\*\*/g, '').trim());
  } catch { return []; }
}

function latestWeekPrioritiesFile(dir) {
  const files = fs.readdirSync(dir).filter(f => f.endsWith('.md'));
  const dated = files
    .map(file => {
      const match = /^(\d{4})_W(\d{1,2})-Week_Priorities\.md$/.exec(file);
      if (!match) return null;
      return { file, year: Number(match[1]), week: Number(match[2]) };
    })
    .filter(Boolean)
    .sort((a, b) => a.year - b.year || a.week - b.week);
  if (dated.length > 0) return dated.at(-1).file;
  if (files.includes('Week_Priorities.md')) return 'Week_Priorities.md';
  return files.sort().at(-1) || null;
}

// ── gather context ────────────────────────────────────────────────────────────

// Current week title
let weekTitle = null;
try {
  const weekDir = path.join(VAULT, '03-Week_Priorities');
  const latest = latestWeekPrioritiesFile(weekDir);
  if (latest) weekTitle = firstHeading(path.join(weekDir, latest)) || latest;
} catch {}

// Today's planned priorities (numbered list items — the top 3 focus items)
const dailyFile = path.join(VAULT, '04-Daily_Priorities', `${today}-Daily_Priorities.md`);
const dailyItems = matchingLines(dailyFile, /^\d+\.\s/, 3);

// Active unchecked tasks
const tasksFile = path.join(VAULT, '05-Tasks', 'Tasks.md');
const activeTasks = matchingLines(tasksFile, /^- \[ \]/, 3);

// Recently touched files
const recent = recentFiles(VAULT, 6);

// ── write snapshot ────────────────────────────────────────────────────────────

const lines = [
  '---',
  `captured: ${timestamp}`,
  `trigger: ${input?.trigger || 'unknown'}`,
  '---',
  '',
  `# Focus Snapshot — ${timestamp}`,
  '',
  '## Current Week',
  weekTitle || '(no week priorities file found)',
  '',
];

if (dailyItems.length > 0) {
  lines.push("## Today's Priorities");
  dailyItems.forEach(i => lines.push(`- ${i}`));
  lines.push('');
}

if (activeTasks.length > 0) {
  lines.push('## Active Tasks');
  activeTasks.forEach(t => lines.push(`- ${t}`));
  lines.push('');
}

lines.push('## Recently Touched Files');
recent.forEach(f => lines.push(`- ${f}`));
lines.push('');
lines.push('---');
lines.push('_Captured by PreCompact hook. Read this after /compact to re-orient._');

try {
  fs.mkdirSync(path.dirname(SNAPSHOT), { recursive: true });
  fs.writeFileSync(SNAPSHOT, lines.join('\n') + '\n');
} catch {
  // Never block compaction if the snapshot fails
}

process.exit(0);
